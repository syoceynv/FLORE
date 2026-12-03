const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");
const { uploadBuffer, destroyImage } = require("../utils/cloudinary");

const SELECT = `SELECT p.id, p.category_id, c.name AS category_name, p.name, p.description,
                       p.price, p.image_url, p.created_at, p.updated_at
                  FROM products p JOIN categories c ON c.id = p.category_id`;

// GET /api/products?category_id=&search=
exports.list = asyncHandler(async (req, res) => {
  const where = [];
  const params = [];
  if (req.query.category_id) {
    where.push("p.category_id = ?");
    params.push(Number(req.query.category_id));
  }
  if (req.query.search) {
    where.push("(p.name LIKE ? OR p.description LIKE ?)");
    const like = `%${req.query.search}%`;
    params.push(like, like);
  }
  const sql = `${SELECT} ${where.length ? "WHERE " + where.join(" AND ") : ""} ORDER BY p.created_at DESC, p.id DESC`;
  const [rows] = await pool.query(sql, params);
  res.json({ success: true, data: rows });
});

// GET /api/products/:id
exports.detail = asyncHandler(async (req, res) => {
  const [rows] = await pool.query(`${SELECT} WHERE p.id = ?`, [req.params.id]);
  if (rows.length === 0) throw new ApiError(404, "Produk tidak ditemukan");
  res.json({ success: true, data: rows[0] });
});

async function assertCategory(id) {
  const [rows] = await pool.query("SELECT id FROM categories WHERE id = ?", [id]);
  if (rows.length === 0) throw new ApiError(400, "Kategori tidak ditemukan");
}

// POST /api/products (admin, multipart: image opsional)
exports.create = asyncHandler(async (req, res) => {
  const { category_id, name, description, price } = req.body;
  await assertCategory(category_id);
  let image = { url: null, publicId: null };
  if (req.file) image = await uploadBuffer(req.file.buffer, "flore/products");
  try {
    const [r] = await pool.query(
      "INSERT INTO products (category_id, name, description, price, image_url, image_public_id) VALUES (?, ?, ?, ?, ?, ?)",
      [category_id, name.trim(), description ? description.trim() : null, price, image.url, image.publicId]
    );
    const [rows] = await pool.query(`${SELECT} WHERE p.id = ?`, [r.insertId]);
    res.status(201).json({ success: true, message: "Produk dibuat", data: rows[0] });
  } catch (err) {
    await destroyImage(image.publicId);
    throw err;
  }
});

// PUT /api/products/:id (admin, multipart: image opsional)
exports.update = asyncHandler(async (req, res) => {
  const [[old]] = await pool.query("SELECT id, image_public_id FROM products WHERE id = ?", [req.params.id]);
  if (!old) throw new ApiError(404, "Produk tidak ditemukan");
  const { category_id, name, description, price } = req.body;
  await assertCategory(category_id);

  let image = null;
  if (req.file) image = await uploadBuffer(req.file.buffer, "flore/products");
  try {
    if (image) {
      await pool.query(
        "UPDATE products SET category_id=?, name=?, description=?, price=?, image_url=?, image_public_id=? WHERE id=?",
        [category_id, name.trim(), description ? description.trim() : null, price, image.url, image.publicId, req.params.id]
      );
    } else {
      await pool.query(
        "UPDATE products SET category_id=?, name=?, description=?, price=? WHERE id=?",
        [category_id, name.trim(), description ? description.trim() : null, price, req.params.id]
      );
    }
  } catch (err) {
    if (image) await destroyImage(image.publicId);
    throw err;
  }
  if (image) await destroyImage(old.image_public_id);
  const [rows] = await pool.query(`${SELECT} WHERE p.id = ?`, [req.params.id]);
  res.json({ success: true, message: "Produk diperbarui", data: rows[0] });
});

// DELETE /api/products/:id (admin)
exports.remove = asyncHandler(async (req, res) => {
  const [[old]] = await pool.query("SELECT id, image_public_id FROM products WHERE id = ?", [req.params.id]);
  if (!old) throw new ApiError(404, "Produk tidak ditemukan");
  try {
    await pool.query("DELETE FROM products WHERE id = ?", [req.params.id]);
  } catch (err) {
    if (err.code === "ER_ROW_IS_REFERENCED_2") {
      throw new ApiError(409, "Produk sudah pernah dipesan dan tidak bisa dihapus");
    }
    throw err;
  }
  await destroyImage(old.image_public_id);
  res.json({ success: true, message: "Produk dihapus" });
});
