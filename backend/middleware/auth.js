const jwt = require("jsonwebtoken");
const pool = require("../config/db");
const ApiError = require("../utils/ApiError");
const asyncHandler = require("../utils/asyncHandler");

const authenticate = asyncHandler(async (req, res, next) => {
  const header = req.headers.authorization || "";
  const [scheme, token] = header.split(" ");
  if (scheme !== "Bearer" || !token) {
    throw new ApiError(401, "Token tidak ditemukan, silakan login");
  }
  let payload;
  try {
    payload = jwt.verify(token, process.env.JWT_SECRET);
  } catch (e) {
    throw new ApiError(401, "Token tidak valid atau sudah kedaluwarsa");
  }
  const [rows] = await pool.query(
    "SELECT id, name, email, role, photo_url FROM users WHERE id = ?",
    [payload.id]
  );
  if (rows.length === 0) throw new ApiError(401, "Akun tidak ditemukan");
  req.user = rows[0];
  next();
});

const requireRole =
  (...roles) =>
  (req, res, next) => {
    if (!req.user || !roles.includes(req.user.role)) {
      return next(new ApiError(403, "Anda tidak memiliki akses ke fitur ini"));
    }
    next();
  };

module.exports = { authenticate, requireRole };
