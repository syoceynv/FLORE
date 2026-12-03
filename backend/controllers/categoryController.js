const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");

// GET /api/categories
exports.list = asyncHandler(async (req, res) => {
  const [rows] = await pool.query(
    `SELECT c.id, c.name, c.description, c.created_at, COUNT(p.id) AS product_count
       FROM categories c LEFT JOIN products p ON p.category_id = c.id
      GROUP BY c.id ORDER BY c.name`
  );
  res.json({ success: true, data: rows });
});

// POST /api/categories (admin)
exports.create = asyncHandler(async (req, res) => {
  const name = req.body.name.trim();
  const description = req.body.description ? req.body.description.trim() : null;
  try {
    const [r] = await pool.query("INSERT INTO categories (name, description) VALUES (?, ?)", [name, description]);
    res.status(201).json({ success: true, message: "Kategori dibuat", data: { id: r.insertId, name, description, product_count: 0 } });
  } catch (err) {
    if (err.code === "ER_DUP_ENTRY") throw new ApiError(409, "Nama kategori sudah dipakai");
    throw err;
  }
});

// PUT /api/categories/:id (admin)
exports.update = asyncHandler(async (req, res) => {
  const name = req.body.name.trim();
  const description = req.body.description ? req.body.description.trim() : null;
  try {
    const [r] = await pool.query("UPDATE categories SET name = ?, description = ? WHERE id = ?", [name, description, req.params.id]);
    if (r.affectedRows === 0) throw new ApiError(404, "Kategori tidak ditemukan");
  } catch (err) {
    if (err.code === "ER_DUP_ENTRY") throw new ApiError(409, "Nama kategori sudah dipakai");
    throw err;
  }
  res.json({ success: true, message: "Kategori diperbarui", data: { id: Number(req.params.id), name, description } });
});

// DELETE /api/categories/:id (admin)
exports.remove = asyncHandler(async (req, res) => {
  try {
    const [r] = await pool.query("DELETE FROM categories WHERE id = ?", [req.params.id]);
    if (r.affectedRows === 0) throw new ApiError(404, "Kategori tidak ditemukan");
  } catch (err) {
    if (err.code === "ER_ROW_IS_REFERENCED_2") throw new ApiError(409, "Kategori masih memiliki produk");
    throw err;
  }
  res.json({ success: true, message: "Kategori dihapus" });
});
