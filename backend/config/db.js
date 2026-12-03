const mysql = require("mysql2/promise");

// Aiven (dan kebanyakan MySQL cloud) mewajibkan SSL.
// Aktif otomatis untuk host *.aivencloud.com, atau set DB_SSL=true di .env.
const host = process.env.DB_HOST || "";
const useSsl =
  process.env.DB_SSL === "true" ||
  (process.env.DB_SSL !== "false" && host.includes("aivencloud.com"));

const pool = mysql.createPool({
  host,
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER,
  password: process.env.DB_PASSWORD ?? "",
  database: process.env.DB_NAME,
  waitForConnections: true,
  connectionLimit: 10,
  charset: "utf8mb4",
  decimalNumbers: true, // DECIMAL dikembalikan sebagai angka, bukan string
  ssl: useSsl ? { rejectUnauthorized: false } : undefined,
});

module.exports = pool;
