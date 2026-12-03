const router = require("express").Router();
const { body, param } = require("express-validator");
const validate = require("../middleware/validate");
const upload = require("../middleware/upload");
const { authenticate, requireRole } = require("../middleware/auth");
const c = require("../controllers/productController");

const idRule = param("id").isInt({ min: 1 }).withMessage("ID tidak valid");
const rules = [
  body("category_id").isInt({ min: 1 }).withMessage("Kategori wajib dipilih"),
  body("name").trim().notEmpty().withMessage("Nama produk wajib diisi").isLength({ max: 150 }).withMessage("Nama maksimal 150 karakter"),
  body("price").isFloat({ min: 0, max: 9999999999 }).withMessage("Harga harus berupa angka >= 0"),
];

router.get("/", c.list);
router.get("/:id", idRule, validate, c.detail);
router.post("/", authenticate, requireRole("admin"), upload.single("image"), rules, validate, c.create);
router.put("/:id", authenticate, requireRole("admin"), upload.single("image"), idRule, rules, validate, c.update);
router.delete("/:id", authenticate, requireRole("admin"), idRule, validate, c.remove);

module.exports = router;
