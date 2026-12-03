const router = require("express").Router();
const { body } = require("express-validator");
const validate = require("../middleware/validate");
const { authenticate } = require("../middleware/auth");
const c = require("../controllers/authController");

router.post(
  "/register",
  [
    body("name").trim().notEmpty().withMessage("Nama wajib diisi").isLength({ max: 100 }).withMessage("Nama maksimal 100 karakter"),
    body("email").trim().isEmail().withMessage("Format email tidak valid").isLength({ max: 150 }).withMessage("Email maksimal 150 karakter"),
    body("password").isString().isLength({ min: 6, max: 72 }).withMessage("Password 6–72 karakter"),
  ],
  validate,
  c.register
);
router.post(
  "/login",
  [
    body("email").trim().isEmail().withMessage("Format email tidak valid"),
    body("password").isString().notEmpty().withMessage("Password wajib diisi"),
  ],
  validate,
  c.login
);
router.get("/me", authenticate, c.me);

module.exports = router;
