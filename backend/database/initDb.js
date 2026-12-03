// Membuat tabel + data contoh di database yang ada di .env (DB_NAME).
// Cocok untuk MySQL cloud (Aiven) yang tidak mengizinkan CREATE DATABASE / USE.
//
//   npm run init:db            -> aman: berhenti jika tabel sudah ada
//   npm run init:db -- --force -> hapus & buat ulang semua tabel (DATA HILANG)
require("dotenv").config({ path: require("path").join(__dirname, "..", ".env") });

const fs = require("fs");
const path = require("path");
const pool = require("../config/db");

(async () => {
  const force = process.argv.includes("--force");
  try {
    const [[db]] = await pool.query("SELECT DATABASE() AS db");
    console.log("Terhubung ke database:", db.db);

    const [existing] = await pool.query(
      "SELECT table_name AS t FROM information_schema.tables WHERE table_schema = DATABASE() AND table_name IN ('users','categories','products','orders','order_details')"
    );
    if (existing.length > 0 && !force) {
      console.log(
        "Tabel sudah ada (" + existing.map((r) => r.t).join(", ") + "). Dilewati.\n" +
          "Gunakan 'npm run init:db -- --force' untuk membuat ulang (data akan hilang)."
      );
      return;
    }

    const raw = fs.readFileSync(path.join(__dirname, "db_flore.sql"), "utf8");
    const statements = raw
      .split(/\r?\n/)
      .filter((line) => !line.trim().startsWith("--"))
      .join("\n")
      .split(/;\s*(?:\r?\n|$)/)
      .map((s) => s.trim())
      .filter((s) => s && !/^(CREATE DATABASE|USE)\b/i.test(s));

    // satu koneksi yang sama, supaya SET FOREIGN_KEY_CHECKS berlaku untuk semua perintah
    const conn = await pool.getConnection();
    try {
      for (const sql of statements) await conn.query(sql);
    } finally {
      conn.release();
    }
    console.log(`BERHASIL: ${statements.length} perintah SQL dijalankan.`);
    console.log("Langkah berikutnya: npm run seed:admin");
  } catch (err) {
    console.error("GAGAL inisialisasi database");
    console.error("code   :", err.code);
    console.error("message:", err.message);
    process.exitCode = 1;
  } finally {
    await pool.end();
  }
})();
