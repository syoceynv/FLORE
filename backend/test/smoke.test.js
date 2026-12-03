// Smoke test: database & bcrypt di-mock, jadi bisa jalan tanpa MySQL.
// Menguji routing, validasi, JWT/role, dan alur pesanan.
const { test, before, after } = require("node:test");
const assert = require("node:assert");
const path = require("path");
const crypto = require("crypto");
const Module = require("module");

process.env.JWT_SECRET = "test-secret";
process.env.NODE_ENV = "test";

// ---- mock bcrypt (binary native tidak dibutuhkan saat test) ----
const bcryptPath = (() => { try { return require.resolve("bcrypt"); } catch (e) { return null; } })();
const fakeBcrypt = {
  hash: async (pw) => "h:" + crypto.createHash("sha256").update(pw).digest("hex"),
  compare: async (pw, h) => h === "h:" + crypto.createHash("sha256").update(pw).digest("hex"),
};
const origLoad = Module._load;
Module._load = function (request, ...rest) {
  if (request === "bcrypt") return fakeBcrypt;
  return origLoad.call(this, request, ...rest);
};

// ---- mock pool MySQL ----
const db = { users: [], categories: [{ id: 1, name: "Fresh", description: null, created_at: new Date() }], products: [], orders: [], details: [] };
let seq = { users: 0, products: 0, orders: 0, details: 0 };
const has = (sql, s) => sql.replace(/\s+/g, " ").includes(s);

async function query(sql, p = []) {
  if (has(sql, "SELECT id FROM users WHERE email")) return [db.users.filter((u) => u.email === p[0]).map((u) => ({ id: u.id }))];
  if (has(sql, "INSERT INTO users")) {
    const u = { id: ++seq.users, name: p[0], email: p[1], password: p[2], role: p[3] || "customer", photo_url: null };
    db.users.push(u);
    return [{ insertId: u.id }];
  }
  if (has(sql, "SELECT * FROM users WHERE email")) return [db.users.filter((u) => u.email === p[0])];
  if (has(sql, "SELECT id, name, email, role, photo_url FROM users WHERE id")) return [db.users.filter((u) => u.id === Number(p[0]))];
  if (has(sql, "FROM categories c")) return [db.categories.map((c) => ({ ...c, product_count: 0 }))];
  if (has(sql, "SELECT id FROM categories WHERE id")) return [db.categories.filter((c) => c.id === Number(p[0])).map((c) => ({ id: c.id }))];
  if (has(sql, "INSERT INTO categories")) {
    const c = { id: db.categories.length + 1, name: p[0], description: p[1] };
    db.categories.push(c);
    return [{ insertId: c.id }];
  }
  if (has(sql, "INSERT INTO products")) {
    const pr = { id: ++seq.products, category_id: Number(p[0]), name: p[1], description: p[2], price: Number(p[3]), image_url: p[4], image_public_id: p[5] };
    db.products.push(pr);
    return [{ insertId: pr.id }];
  }
  if (has(sql, "FROM products p JOIN categories c") && has(sql, "WHERE p.id")) {
    return [db.products.filter((x) => x.id === Number(p[0])).map((x) => ({ ...x, category_name: "Fresh" }))];
  }
  if (has(sql, "FROM products p JOIN categories c")) return [db.products.map((x) => ({ ...x, category_name: "Fresh" }))];
  if (has(sql, "SELECT id, name, price FROM products WHERE id IN")) return [db.products.filter((x) => p[0].includes(x.id))];
  if (has(sql, "COALESCE(MAX(CAST")) return [[{ last: db.orders.length }]];
  if (has(sql, "INSERT INTO orders ")) {
    const o = { id: ++seq.orders, order_number: p[0], user_id: p[1], recipient_name: p[2], recipient_phone: p[3], delivery_type: p[4], address: p[5], greeting_message: p[6], payment_method: p[7], payment_status: "belum_dibayar", total_price: p[8], status: "menunggu" };
    db.orders.push(o);
    return [{ insertId: o.id }];
  }
  if (has(sql, "INSERT INTO order_details")) {
    db.details.push({ id: ++seq.details, order_id: p[0], product_id: p[1], product_name: p[2], price: p[3], quantity: p[4], subtotal: p[5] });
    return [{ insertId: seq.details }];
  }
  if (has(sql, "FROM order_details od")) return [db.details.filter((d) => p[0].includes(d.order_id))];
  if (has(sql, "FROM orders o JOIN users u") && has(sql, "WHERE o.id")) return [db.orders.filter((o) => o.id === Number(p[0])).map((o) => ({ ...o, customer_name: "x" }))];
  if (has(sql, "FROM orders o JOIN users u") && has(sql, "WHERE o.user_id")) return [db.orders.filter((o) => o.user_id === Number(p[0]))];
  if (has(sql, "SELECT id, status FROM orders WHERE id")) return [db.orders.filter((o) => o.id === Number(p[0]))];
  if (has(sql, "SELECT id, user_id, status FROM orders WHERE id")) return [db.orders.filter((o) => o.id === Number(p[0]))];
  if (has(sql, "UPDATE orders SET status = 'dibatalkan'")) {
    db.orders.find((x) => x.id === Number(p[0])).status = "dibatalkan";
    return [{ affectedRows: 1 }];
  }
  if (has(sql, "UPDATE orders SET status = ?")) {
    db.orders.find((x) => x.id === Number(p[1])).status = p[0];
    return [{ affectedRows: 1 }];
  }
  throw new Error("Query belum di-mock: " + sql);
}
const fakePool = {
  query,
  getConnection: async () => ({ query, beginTransaction: async () => {}, commit: async () => {}, rollback: async () => {}, release: () => {} }),
};
require.cache[require.resolve("../config/db")] = { id: "db", filename: "db", loaded: true, exports: fakePool };

const app = require("../server");
let server, base;
before(() => new Promise((r) => { server = app.listen(0, () => { base = "http://127.0.0.1:" + server.address().port; r(); }); }));
after(() => server.close());

const call = async (method, url, body, token) => {
  const res = await fetch(base + url, {
    method,
    headers: { "Content-Type": "application/json", ...(token ? { Authorization: "Bearer " + token } : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  return { status: res.status, json: await res.json() };
};

let customerToken, adminToken;

test("register customer & validasi", async () => {
  let r = await call("POST", "/api/auth/register", { name: "A", email: "bukan-email", password: "123456" });
  assert.equal(r.status, 422);
  r = await call("POST", "/api/auth/register", { name: "Ani", email: "ani@mail.com", password: "123456" });
  assert.equal(r.status, 201);
  assert.equal(r.json.data.user.role, "customer"); // tanpa role => customer
  customerToken = r.json.data.token;
  r = await call("POST", "/api/auth/register", { name: "Ani", email: "ani@mail.com", password: "123456" });
  assert.equal(r.status, 409);
});

test("register selalu menjadi customer (role dari client diabaikan)", async () => {
  const base = { name: "Rina", password: "123456" };
  let r = await call("POST", "/api/auth/register", { ...base, email: "r1@mail.com", role: "superuser" });
  assert.equal(r.status, 201);
  assert.equal(r.json.data.user.role, "customer");
  r = await call("POST", "/api/auth/register", { ...base, email: "r2@mail.com", role: "admin" });
  assert.equal(r.status, 201);
  assert.equal(r.json.data.user.role, "customer"); // tidak bisa jadi admin
});

test("login & me", async () => {
  let r = await call("POST", "/api/auth/login", { email: "ani@mail.com", password: "salah" });
  assert.equal(r.status, 401);
  r = await call("POST", "/api/auth/login", { email: "ANI@mail.com", password: "123456" });
  assert.equal(r.status, 200);
  r = await call("GET", "/api/auth/me", null, customerToken);
  assert.equal(r.json.data.email, "ani@mail.com");
  r = await call("GET", "/api/auth/me");
  assert.equal(r.status, 401);
});

test("hak akses admin", async () => {
  db.users.push({ id: ++seq.users, name: "Admin", email: "admin@flore.com", password: await fakeBcrypt.hash("adminpass"), role: "admin", photo_url: null });
  const r = await call("POST", "/api/auth/login", { email: "admin@flore.com", password: "adminpass" });
  adminToken = r.json.data.token;
  let x = await call("POST", "/api/categories", { name: "Baru" }, customerToken);
  assert.equal(x.status, 403);
  x = await call("POST", "/api/categories", { name: "Baru" }, adminToken);
  assert.equal(x.status, 201);
  x = await call("GET", "/api/categories");
  assert.equal(x.status, 200);
  assert.ok(x.json.data.length >= 2);
});

test("produk: validasi & pembuatan (admin, multipart tanpa gambar)", async () => {
  const fd = new FormData();
  fd.append("category_id", "1");
  fd.append("name", "Rose");
  fd.append("price", "-5");
  let res = await fetch(base + "/api/products", { method: "POST", headers: { Authorization: "Bearer " + adminToken }, body: fd });
  assert.equal(res.status, 422);
  const fd2 = new FormData();
  fd2.append("category_id", "1");
  fd2.append("name", "Rose");
  fd2.append("price", "285000");
  res = await fetch(base + "/api/products", { method: "POST", headers: { Authorization: "Bearer " + adminToken }, body: fd2 });
  assert.equal(res.status, 201);
  const list = await call("GET", "/api/products");
  assert.equal(list.json.data.length, 1);
});

test("pesanan: buat, validasi alamat, lihat, batalkan", async () => {
  const base_body = { recipient_name: "Budi", recipient_phone: "08123456789", payment_method: "qris", items: [{ product_id: 1, quantity: 2 }, { product_id: 1, quantity: 1 }] };
  let r = await call("POST", "/api/orders", { ...base_body, delivery_type: "delivery" }, customerToken);
  assert.equal(r.status, 422); // alamat wajib
  r = await call("POST", "/api/orders", { ...base_body, delivery_type: "delivery", address: "Jl. Mawar 1" }, adminToken);
  assert.equal(r.status, 403); // admin tidak boleh memesan
  r = await call("POST", "/api/orders", { ...base_body, delivery_type: "delivery", address: "Jl. Mawar 1" }, customerToken);
  assert.equal(r.status, 201);
  assert.equal(r.json.data.total_price, 285000 * 3); // harga dari DB, item digabung
  assert.match(r.json.data.order_number, /^FLR-\d{8}-0001$/);
  const id = r.json.data.id;
  r = await call("GET", "/api/orders/my", null, customerToken);
  assert.equal(r.json.data.length, 1);
  r = await call("PATCH", `/api/orders/${id}/cancel`, null, customerToken);
  assert.equal(r.status, 200);
  assert.equal(r.json.data.status, "dibatalkan");
  r = await call("PATCH", `/api/orders/${id}/status`, { status: "diproses" }, adminToken);
  assert.equal(r.status, 400); // transisi tidak valid dari dibatalkan
  r = await call("POST", "/api/orders", { ...base_body, items: [{ product_id: 99, quantity: 1 }], delivery_type: "pickup" }, customerToken);
  assert.equal(r.status, 400); // produk tidak ada
});

test("404 & JSON rusak", async () => {
  let r = await call("GET", "/api/tidak-ada");
  assert.equal(r.status, 404);
  const res = await fetch(base + "/api/auth/login", { method: "POST", headers: { "Content-Type": "application/json" }, body: "{rusak" });
  assert.equal(res.status, 400);
});
