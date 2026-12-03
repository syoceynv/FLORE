const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");
const { generateOrderNumber } = require("../utils/orderNumber");

const ORDER_COLS = `o.id, o.order_number, o.user_id, u.name AS customer_name, o.recipient_name,
  o.recipient_phone, o.delivery_type, o.address, o.greeting_message, o.payment_method,
  o.payment_status, o.total_price, o.status, o.created_at, o.updated_at`;
const ORDER_FROM = "FROM orders o JOIN users u ON u.id = o.user_id";

// Alur status yang diizinkan
const TRANSITIONS = {
  menunggu: ["diproses", "dibatalkan"],
  diproses: ["dikirim", "dibatalkan"],
  dikirim: ["selesai"],
  selesai: [],
  dibatalkan: [],
};

async function attachItems(orders) {
  if (orders.length === 0) return orders;
  const ids = orders.map((o) => o.id);
  const [items] = await pool.query(
    `SELECT od.id, od.order_id, od.product_id, od.product_name, od.price, od.quantity, od.subtotal,
            p.image_url
       FROM order_details od LEFT JOIN products p ON p.id = od.product_id
      WHERE od.order_id IN (?) ORDER BY od.id`,
    [ids]
  );
  const byOrder = {};
  items.forEach((i) => (byOrder[i.order_id] = byOrder[i.order_id] || []).push(i));
  return orders.map((o) => ({ ...o, items: byOrder[o.id] || [] }));
}

// POST /api/orders (customer)
exports.create = asyncHandler(async (req, res) => {
  const {
    recipient_name, recipient_phone, delivery_type, address,
    greeting_message, payment_method, items,
  } = req.body;

  if (delivery_type === "delivery" && (!address || !address.trim())) {
    throw new ApiError(422, "Alamat pengiriman wajib diisi untuk pesanan delivery");
  }

  // Gabungkan item dengan product_id yang sama
  const qtyById = new Map();
  for (const it of items) {
    const pid = Number(it.product_id);
    qtyById.set(pid, (qtyById.get(pid) || 0) + Number(it.quantity));
  }

  const conn = await pool.getConnection();
  try {
    await conn.beginTransaction();

    const ids = [...qtyById.keys()];
    const [products] = await conn.query("SELECT id, name, price FROM products WHERE id IN (?)", [ids]);
    if (products.length !== ids.length) throw new ApiError(400, "Ada produk yang tidak ditemukan");

    let total = 0;
    const lines = products.map((p) => {
      const qty = qtyById.get(p.id);
      const subtotal = Number(p.price) * qty;
      total += subtotal;
      return { product: p, qty, subtotal };
    });

    let orderId = null;
    let orderNumber = null;
    for (let attempt = 0; attempt < 5 && orderId === null; attempt++) {
      orderNumber = await generateOrderNumber(conn);
      try {
        const [r] = await conn.query(
          `INSERT INTO orders (order_number, user_id, recipient_name, recipient_phone, delivery_type,
             address, greeting_message, payment_method, total_price)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
          [
            orderNumber, req.user.id, recipient_name.trim(), recipient_phone.trim(), delivery_type,
            delivery_type === "delivery" ? address.trim() : null,
            greeting_message ? greeting_message.trim() : null,
            payment_method, total,
          ]
        );
        orderId = r.insertId;
      } catch (err) {
        if (err.code !== "ER_DUP_ENTRY") throw err; // nomor bentrok -> coba lagi
      }
    }
    if (orderId === null) throw new ApiError(500, "Gagal membuat nomor pesanan, coba lagi");

    for (const l of lines) {
      await conn.query(
        "INSERT INTO order_details (order_id, product_id, product_name, price, quantity, subtotal) VALUES (?, ?, ?, ?, ?, ?)",
        [orderId, l.product.id, l.product.name, l.product.price, l.qty, l.subtotal]
      );
    }
    await conn.commit();

    const [rows] = await pool.query(`SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.id = ?`, [orderId]);
    const [order] = await attachItems(rows);
    res.status(201).json({ success: true, message: "Pesanan berhasil dibuat", data: order });
  } catch (err) {
    await conn.rollback();
    throw err;
  } finally {
    conn.release();
  }
});

// GET /api/orders/my (customer)
exports.myOrders = asyncHandler(async (req, res) => {
  const [rows] = await pool.query(
    `SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.user_id = ? ORDER BY o.created_at DESC, o.id DESC`,
    [req.user.id]
  );
  res.json({ success: true, data: await attachItems(rows) });
});

// GET /api/orders?status=  (admin)
exports.listAll = asyncHandler(async (req, res) => {
  const params = [];
  let where = "";
  if (req.query.status) {
    where = "WHERE o.status = ?";
    params.push(req.query.status);
  }
  const [rows] = await pool.query(
    `SELECT ${ORDER_COLS} ${ORDER_FROM} ${where} ORDER BY o.created_at DESC, o.id DESC`,
    params
  );
  res.json({ success: true, data: await attachItems(rows) });
});

// GET /api/orders/:id (pemilik atau admin)
exports.detail = asyncHandler(async (req, res) => {
  const [rows] = await pool.query(`SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.id = ?`, [req.params.id]);
  const order = rows[0];
  if (!order || (req.user.role !== "admin" && order.user_id !== req.user.id)) {
    throw new ApiError(404, "Pesanan tidak ditemukan");
  }
  const [full] = await attachItems([order]);
  res.json({ success: true, data: full });
});

// PATCH /api/orders/:id/status (admin)
exports.updateStatus = asyncHandler(async (req, res) => {
  const [[order]] = await pool.query("SELECT id, status FROM orders WHERE id = ?", [req.params.id]);
  if (!order) throw new ApiError(404, "Pesanan tidak ditemukan");
  const next = req.body.status;
  if (!TRANSITIONS[order.status].includes(next)) {
    throw new ApiError(400, `Status tidak bisa diubah dari "${order.status}" ke "${next}"`);
  }
  await pool.query("UPDATE orders SET status = ? WHERE id = ?", [next, order.id]);
  const [rows] = await pool.query(`SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.id = ?`, [order.id]);
  const [full] = await attachItems(rows);
  res.json({ success: true, message: "Status pesanan diperbarui", data: full });
});

// PATCH /api/orders/:id/payment (admin)
exports.updatePayment = asyncHandler(async (req, res) => {
  const [r] = await pool.query("UPDATE orders SET payment_status = ? WHERE id = ?", [
    req.body.payment_status,
    req.params.id,
  ]);
  if (r.affectedRows === 0) throw new ApiError(404, "Pesanan tidak ditemukan");
  const [rows] = await pool.query(`SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.id = ?`, [req.params.id]);
  const [full] = await attachItems(rows);
  res.json({ success: true, message: "Status pembayaran diperbarui", data: full });
});

// PATCH /api/orders/:id/cancel (customer, hanya saat "menunggu")
exports.cancel = asyncHandler(async (req, res) => {
  const [[order]] = await pool.query("SELECT id, user_id, status FROM orders WHERE id = ?", [req.params.id]);
  if (!order || order.user_id !== req.user.id) throw new ApiError(404, "Pesanan tidak ditemukan");
  if (order.status !== "menunggu") {
    throw new ApiError(400, "Pesanan hanya bisa dibatalkan saat berstatus menunggu");
  }
  await pool.query("UPDATE orders SET status = 'dibatalkan' WHERE id = ?", [order.id]);
  const [rows] = await pool.query(`SELECT ${ORDER_COLS} ${ORDER_FROM} WHERE o.id = ?`, [order.id]);
  const [full] = await attachItems(rows);
  res.json({ success: true, message: "Pesanan dibatalkan", data: full });
});

// GET /api/orders/stats (admin)
exports.stats = asyncHandler(async (req, res) => {
  const [[o]] = await pool.query(
    `SELECT COUNT(*) AS total_orders,
            COALESCE(SUM(status = 'menunggu'), 0) AS pending_orders,
            COALESCE(SUM(status = 'diproses'), 0) AS processing_orders,
            COALESCE(SUM(CASE WHEN payment_status = 'sudah_dibayar' AND status <> 'dibatalkan'
                              THEN total_price ELSE 0 END), 0) AS revenue
       FROM orders`
  );
  const [[p]] = await pool.query("SELECT COUNT(*) AS total_products FROM products");
  const [[c]] = await pool.query("SELECT COUNT(*) AS total_customers FROM users WHERE role = 'customer'");
  res.json({
    success: true,
    data: {
      total_orders: Number(o.total_orders),
      pending_orders: Number(o.pending_orders),
      processing_orders: Number(o.processing_orders),
      revenue: Number(o.revenue),
      total_products: Number(p.total_products),
      total_customers: Number(c.total_customers),
    },
  });
});
