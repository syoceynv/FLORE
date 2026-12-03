require("dotenv").config({
  path: require("path").join(__dirname, "..", ".env"),
});

const bcrypt = require("bcrypt");
const pool = require("../config/db");

(async () => {
  const { ADMIN_NAME, ADMIN_PASSWORD } = process.env;
  const ADMIN_EMAIL = (process.env.ADMIN_EMAIL || "").trim().toLowerCase(); // login mencocokkan email huruf kecil

  console.log("--- Diagnostik ---");
  console.log("DB_HOST :", process.env.DB_HOST);
  console.log("DB_PORT :", process.env.DB_PORT);
  console.log("DB_USER :", process.env.DB_USER);
  console.log("DB_NAME :", process.env.DB_NAME);
  console.log("ADMIN_EMAIL diisi? :", !!ADMIN_EMAIL);
  console.log("ADMIN_PASSWORD diisi? :", !!ADMIN_PASSWORD);

  if (!ADMIN_EMAIL || !ADMIN_PASSWORD) {
    console.error("GAGAL: ADMIN_EMAIL / ADMIN_PASSWORD kosong di .env");
    process.exit(1);
  }

  try {
    const [[db]] = await pool.query("SELECT DATABASE() AS db");
    console.log("Terhubung ke database:", db.db);

    const [tables] = await pool.query("SHOW TABLES");
    console.log(
      "Tabel yang ada:",
      tables.map((t) => Object.values(t)[0]),
    );

    const [rows] = await pool.query("SELECT id FROM users WHERE email = ?", [
      ADMIN_EMAIL,
    ]);
    if (rows.length > 0) {
      console.log(`Akun ${ADMIN_EMAIL} sudah ada, seed dilewati.`);
      return;
    }

    const hash = await bcrypt.hash(ADMIN_PASSWORD, 10);
    await pool.query(
      "INSERT INTO users (name, email, password, role) VALUES (?, ?, ?, 'admin')",
      [ADMIN_NAME || "Admin FLORE", ADMIN_EMAIL, hash],
    );
    console.log(`BERHASIL: admin dibuat -> ${ADMIN_EMAIL}`);
  } catch (err) {
    console.error("GAGAL membuat admin");
    console.error("code   :", err.code);
    console.error("errno  :", err.errno);
    console.error("message:", err.message);
    if (err.errors)
      err.errors.forEach((e) => console.error(" -", e.code, e.address, e.port));
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
