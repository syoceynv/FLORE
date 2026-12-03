const bcrypt = require("bcryptjs");
const jwt = require("jsonwebtoken");
const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");

const signToken = (user) =>
  jwt.sign({ id: user.id, role: user.role }, process.env.JWT_SECRET, {
    expiresIn: process.env.JWT_EXPIRES_IN || "7d",
  });

const publicUser = (u) => ({
  id: u.id,
  name: u.name,
  email: u.email,
  role: u.role,
  photo_url: u.photo_url || null,
});

// POST /api/auth/register  { name, email, password }
// Registrasi publik SELALU membuat akun customer. Field "role" dari client diabaikan,
// sehingga admin tidak bisa dibuat lewat register.
exports.register = asyncHandler(async (req, res) => {
  const name = req.body.name.trim();
  const email = req.body.email.trim().toLowerCase();
  const role = "customer";

  const [exists] = await pool.query("SELECT id FROM users WHERE email = ?", [
    email,
  ]);
  if (exists.length > 0) throw new ApiError(409, "Email sudah terdaftar");

  const hash = await bcrypt.hash(req.body.password, 10);
  const [result] = await pool.query(
    "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, ?)",
    [name, email, hash, role],
  );
  const user = { id: result.insertId, name, email, role, photo_url: null };
  res.status(201).json({
    success: true,
    message: "Registrasi berhasil",
    data: { token: signToken(user), user: publicUser(user) },
  });
});

// POST /api/auth/login
exports.login = asyncHandler(async (req, res) => {
  const email = req.body.email.trim().toLowerCase();
  const [rows] = await pool.query("SELECT * FROM users WHERE email = ?", [
    email,
  ]);
  const user = rows[0];
  const ok = user && (await bcrypt.compare(req.body.password, user.password));
  if (!ok) throw new ApiError(401, "Email atau password salah");
  res.json({
    success: true,
    message: "Login berhasil",
    data: { token: signToken(user), user: publicUser(user) },
  });
});

// GET /api/auth/me
exports.me = asyncHandler(async (req, res) => {
  res.json({ success: true, data: publicUser(req.user) });
});

exports.publicUser = publicUser;
