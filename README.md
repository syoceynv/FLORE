# FLORE — Flower & Gift

Beauty in Every Petal, Happiness in Every Gift.

- `backend/`  : Express.js + MySQL + Cloudinary (REST API)
- `frontend/` : Flutter (Provider + Dio), satu aplikasi dengan dua peran: **customer** dan **admin**

ERD: `backend/database/erd.md` — Skema: `backend/database/db_flore.sql`

## Fitur

**Registrasi** memiliki pilihan peran **Customer** atau **Admin**. Admin dapat mendaftar langsung dari layar Daftar tanpa kode admin.

**Customer**: registrasi & login, lihat/cari produk per kategori, keranjang, checkout
(diantar / ambil di toko, kartu ucapan, metode bayar), riwayat & detail pesanan, batalkan pesanan
(saat "menunggu"), ubah nama/password/foto profil.

**Admin**: dashboard ringkasan, CRUD produk (upload gambar ke Cloudinary), CRUD kategori,
kelola pesanan (filter status, ubah status sesuai alur, tandai pembayaran), profil.

Alur status pesanan: `menunggu → diproses → dikirim (Dikirim / Siap Diambil) → selesai`;
`dibatalkan` hanya dari `menunggu` / `diproses`. Harga selalu dihitung ulang di server dari database.

## Menjalankan backend

```bash
cd backend
cp .env.example .env        # lalu isi nilai asli (DB, JWT_SECRET, Cloudinary, akun admin)
npm install
npm run init:db             # membuat tabel + data contoh di database pada .env
npm run seed:admin          # membuat akun admin dari ADMIN_* di .env
npm run dev                 # atau: npm start   -> http://localhost:3000/api/health
npm test                    # smoke test (database & bcrypt di-mock)
```

- `init:db` aman dijalankan ulang (berhenti jika tabel sudah ada). `npm run init:db -- --force` menghapus & membuat ulang tabel.
- MySQL lokal: bisa juga `mysql -u root -p < database/db_flore.sql`, lalu set `DB_NAME=db_flore`, `DB_SSL=false`.
- SSL otomatis aktif untuk host `*.aivencloud.com`.

### Endpoint

| Method | Path | Akses |
|---|---|---|
| POST | `/api/auth/register` (`role`), `/api/auth/login` | publik |
| GET | `/api/auth/me` | login |
| PUT | `/api/users/me` (nama / ganti password) | login |
| PUT/DELETE | `/api/users/me/photo` (multipart `photo`) | login |
| GET | `/api/users` (daftar customer) | admin |
| GET | `/api/categories`, `/api/products`, `/api/products/:id` | publik |
| POST/PUT/DELETE | `/api/categories`, `/api/products` (multipart `image`) | admin |
| POST | `/api/orders` | customer |
| GET | `/api/orders/my` | customer |
| PATCH | `/api/orders/:id/cancel` | customer |
| GET | `/api/orders`, `/api/orders/stats` | admin |
| PATCH | `/api/orders/:id/status`, `/api/orders/:id/payment` | admin |
| GET | `/api/orders/:id` | pemilik / admin |

## Menjalankan aplikasi Flutter

```bash
cd frontend
flutter pub get
flutter run                                   # emulator Android otomatis memakai http://10.0.2.2:3000
flutter run -d chrome                         # web memakai http://localhost:3000
flutter run --dart-define=API_URL=http://192.168.1.10:3000   # HP fisik (IP laptop, satu Wi-Fi)
flutter test
```

Login admin memakai `ADMIN_EMAIL` / `ADMIN_PASSWORD` dari `.env` backend. Akun customer dibuat lewat layar Daftar.

## Keamanan

`.env` tidak boleh di-commit. Jika kredensial (DB, JWT_SECRET, Cloudinary) pernah terkirim/terbagikan,
**ganti semuanya** (reset password DB, buat JWT_SECRET baru, regenerate API secret Cloudinary).
