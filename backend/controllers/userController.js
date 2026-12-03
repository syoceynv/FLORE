const bcrypt = require("bcryptjs");
const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");
const { uploadBuffer, destroyImage } = require("../utils/cloudinary");
const { publicUser } = require("./authController");

async function fetchUser(id) {
  const [rows] = await pool.query(
    "SELECT id, name, email, role, photo_url FROM users WHERE id = ?",
    [id],
  );
  return rows[0];
}

// PUT /api/users/me  { name?, current_password?, new_password? }
exports.updateMe = asyncHandler(async (req, res) => {
  const { name, current_password, new_password } = req.body;
  const fields = [];
  const values = [];

  if (name !== undefined) {
    fields.push("name = ?");
    values.push(name.trim());
  }
  if (new_password) {
    const [[row]] = await pool.query(
      "SELECT password FROM users WHERE id = ?",
      [req.user.id],
    );
    const ok =
      current_password &&
      (await bcrypt.compare(current_password, row.password));
    if (!ok) throw new ApiError(400, "Password saat ini salah");
    fields.push("password = ?");
    values.push(await bcrypt.hash(new_password, 10));
  }
  if (fields.length === 0)
    throw new ApiError(400, "Tidak ada data yang diubah");

  await pool.query(`UPDATE users SET ${fields.join(", ")} WHERE id = ?`, [
    ...values,
    req.user.id,
  ]);
  res.json({
    success: true,
    message: "Profil diperbarui",
    data: publicUser(await fetchUser(req.user.id)),
  });
});

// PUT /api/users/me/photo  (multipart field: photo)
exports.uploadPhoto = asyncHandler(async (req, res) => {
  if (!req.file)
    throw new ApiError(400, "File foto wajib diunggah (field: photo)");
  const [[old]] = await pool.query(
    "SELECT photo_public_id FROM users WHERE id = ?",
    [req.user.id],
  );
  const { url, publicId } = await uploadBuffer(req.file.buffer, "flore/users");
  await pool.query(
    "UPDATE users SET photo_url = ?, photo_public_id = ? WHERE id = ?",
    [url, publicId, req.user.id],
  );
  await destroyImage(old && old.photo_public_id);
  res.json({
    success: true,
    message: "Foto profil diperbarui",
    data: publicUser(await fetchUser(req.user.id)),
  });
});

// DELETE /api/users/me/photo
exports.deletePhoto = asyncHandler(async (req, res) => {
  const [[old]] = await pool.query(
    "SELECT photo_public_id FROM users WHERE id = ?",
    [req.user.id],
  );
  await pool.query(
    "UPDATE users SET photo_url = NULL, photo_public_id = NULL WHERE id = ?",
    [req.user.id],
  );
  await destroyImage(old && old.photo_public_id);
  res.json({
    success: true,
    message: "Foto profil dihapus",
    data: publicUser(await fetchUser(req.user.id)),
  });
});

// GET /api/users  (admin) — daftar customer
exports.listCustomers = asyncHandler(async (req, res) => {
  const [rows] = await pool.query(
    `SELECT u.id, u.name, u.email, u.photo_url, u.created_at,
            COUNT(o.id) AS total_orders
       FROM users u LEFT JOIN orders o ON o.user_id = u.id
      WHERE u.role = 'customer'
      GROUP BY u.id ORDER BY u.created_at DESC`,
  );
  res.json({ success: true, data: rows });
});
