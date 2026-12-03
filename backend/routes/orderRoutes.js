const router = require("express").Router();
const { body, param, query } = require("express-validator");
const validate = require("../middleware/validate");
const { authenticate, requireRole } = require("../middleware/auth");
const c = require("../controllers/orderController");

const idRule = param("id").isInt({ min: 1 }).withMessage("ID tidak valid");
const STATUSES = ["menunggu", "diproses", "dikirim", "selesai", "dibatalkan"];

router.use(authenticate);

router.post(
  "/",
  requireRole("customer"),
  [
    body("recipient_name").trim().notEmpty().withMessage("Nama penerima wajib diisi").isLength({ max: 100 }).withMessage("Nama penerima maksimal 100 karakter"),
    body("recipient_phone").trim().matches(/^[0-9+\-\s]{8,20}$/).withMessage("Nomor telepon tidak valid"),
    body("delivery_type").isIn(["delivery", "pickup"]).withMessage("Tipe pengiriman tidak valid"),
    body("payment_method").isIn(["transfer_bank", "e_wallet", "qris"]).withMessage("Metode pembayaran tidak valid"),
    body("items").isArray({ min: 1 }).withMessage("Pesanan minimal berisi 1 produk"),
    body("items.*.product_id").isInt({ min: 1 }).withMessage("product_id tidak valid"),
    body("items.*.quantity").isInt({ min: 1, max: 99 }).withMessage("Jumlah harus 1–99"),
  ],
  validate,
  c.create
);
router.get("/my", requireRole("customer"), c.myOrders);
router.get("/stats", requireRole("admin"), c.stats);
router.get(
  "/",
  requireRole("admin"),
  query("status").optional().isIn(STATUSES).withMessage("Status tidak valid"),
  validate,
  c.listAll
);
router.get("/:id", idRule, validate, c.detail);
router.patch(
  "/:id/status",
  requireRole("admin"),
  idRule,
  body("status").isIn(STATUSES).withMessage("Status tidak valid"),
  validate,
  c.updateStatus
);
router.patch(
  "/:id/payment",
  requireRole("admin"),
  idRule,
  body("payment_status").isIn(["belum_dibayar", "sudah_dibayar"]).withMessage("Status pembayaran tidak valid"),
  validate,
  c.updatePayment
);
router.patch("/:id/cancel", requireRole("customer"), idRule, validate, c.cancel);

module.exports = router;
