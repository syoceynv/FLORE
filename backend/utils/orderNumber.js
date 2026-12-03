// Format: FLR-YYYYMMDD-0001 (urut per hari). Dipanggil di dalam transaksi.
async function generateOrderNumber(conn) {
  const d = new Date();
  const ymd =
    d.getFullYear().toString() +
    String(d.getMonth() + 1).padStart(2, "0") +
    String(d.getDate()).padStart(2, "0");
  const prefix = `FLR-${ymd}-`;
  const [[row]] = await conn.query(
    "SELECT COALESCE(MAX(CAST(SUBSTRING(order_number, ?) AS UNSIGNED)), 0) AS last FROM orders WHERE order_number LIKE ?",
    [prefix.length + 1, prefix + "%"]
  );
  return prefix + String(Number(row.last) + 1).padStart(4, "0");
}
module.exports = { generateOrderNumber };
