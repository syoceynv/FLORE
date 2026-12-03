const router = require("express").Router();
const { body } = require("express-validator");
const validate = require("../middleware/validate");
const upload = require("../middleware/upload");
const { authenticate, requireRole } = require("../middleware/auth");
const c = require("../controllers/userController");

router.use(authenticate);

router.put(
  "/me",
  [
    body("name").optional().trim().notEmpty().withMessage("Nama tidak boleh kosong").isLength({ max: 100 }).withMessage("Nama maksimal 100 karakter"),
    body("new_password").optional({ values: "falsy" }).isString().isLength({ min: 6, max: 72 }).withMessage("Password baru 6–72 karakter"),
  ],
  validate,
  c.updateMe
);
router.put("/me/photo", upload.single("photo"), c.uploadPhoto);
router.delete("/me/photo", c.deletePhoto);
router.get("/", requireRole("admin"), c.listCustomers);

module.exports = router;
