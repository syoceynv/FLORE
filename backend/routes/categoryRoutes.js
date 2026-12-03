const router = require("express").Router();
const { body, param } = require("express-validator");
const validate = require("../middleware/validate");
const { authenticate, requireRole } = require("../middleware/auth");
const c = require("../controllers/categoryController");

const rules = [
  body("name").trim().notEmpty().withMessage("Nama kategori wajib diisi").isLength({ max: 100 }).withMessage("Nama maksimal 100 karakter"),
];
const idRule = param("id").isInt({ min: 1 }).withMessage("ID tidak valid");

router.get("/", c.list);
router.post("/", authenticate, requireRole("admin"), rules, validate, c.create);
router.put("/:id", authenticate, requireRole("admin"), idRule, rules, validate, c.update);
router.delete("/:id", authenticate, requireRole("admin"), idRule, validate, c.remove);

module.exports = router;
