-- =====================================================
-- FLORE — Flower & Gift
-- Database : db_flore
-- Jalankan : mysql -u root -p < database/db_flore.sql
-- =====================================================

CREATE DATABASE IF NOT EXISTS db_flore
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE db_flore;

-- Hapus tabel lama (urutan dibalik karena ada Foreign Key) agar file ini bisa dijalankan ulang
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS order_details;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;
SET FOREIGN_KEY_CHECKS = 1;

-- -----------------------------------------------------
-- 1. users
-- -----------------------------------------------------
CREATE TABLE users (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name             VARCHAR(100)  NOT NULL,
  email            VARCHAR(150)  NOT NULL,
  password         VARCHAR(255)  NOT NULL,              -- hash bcrypt
  role             ENUM('admin','customer') NOT NULL DEFAULT 'customer',
  photo_url        VARCHAR(500)  NULL,                  -- URL foto profil (Cloudinary)
  photo_public_id  VARCHAR(255)  NULL,                  -- public_id Cloudinary
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- 2. categories
-- -----------------------------------------------------
CREATE TABLE categories (
  id           INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name         VARCHAR(100) NOT NULL,
  description  TEXT NULL,
  created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_categories_name (name)
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- 3. products  (1 kategori : N produk)
-- -----------------------------------------------------
CREATE TABLE products (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  category_id      INT UNSIGNED NOT NULL,
  name             VARCHAR(150)  NOT NULL,
  description      TEXT NULL,
  price            DECIMAL(12,2) NOT NULL,
  image_url        VARCHAR(500)  NULL,                  -- URL gambar (Cloudinary)
  image_public_id  VARCHAR(255)  NULL,                  -- public_id Cloudinary
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_products_category (category_id),
  CONSTRAINT chk_products_price CHECK (price >= 0),
  CONSTRAINT fk_products_category
    FOREIGN KEY (category_id) REFERENCES categories(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT   -- kategori yang masih punya produk tidak bisa dihapus
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- 4. orders  (1 user : N pesanan)
-- -----------------------------------------------------
CREATE TABLE orders (
  id               INT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_number     VARCHAR(30)  NOT NULL,               -- contoh: FLR-20261117-0001
  user_id          INT UNSIGNED NOT NULL,
  recipient_name   VARCHAR(100) NOT NULL,
  recipient_phone  VARCHAR(20)  NOT NULL,
  delivery_type    ENUM('delivery','pickup') NOT NULL DEFAULT 'delivery',
  address          TEXT NULL,                           -- wajib jika delivery_type = 'delivery'
  greeting_message TEXT NULL,                           -- catatan kartu ucapan
  payment_method   ENUM('transfer_bank','e_wallet','qris') NOT NULL,
  payment_status   ENUM('belum_dibayar','sudah_dibayar') NOT NULL DEFAULT 'belum_dibayar',
  total_price      DECIMAL(12,2) NOT NULL,
  status           ENUM('menunggu','diproses','dikirim','selesai','dibatalkan')
                   NOT NULL DEFAULT 'menunggu',         -- 'dikirim' = Dikirim / Siap Diambil
  created_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_orders_number (order_number),
  KEY idx_orders_user (user_id),
  KEY idx_orders_status (status),
  CONSTRAINT fk_orders_user
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT   -- user yang punya pesanan tidak bisa dihapus
) ENGINE=InnoDB;

-- -----------------------------------------------------
-- 5. order_details  (1 pesanan : N item, 1 produk : N item)
-- -----------------------------------------------------
CREATE TABLE order_details (
  id            INT UNSIGNED NOT NULL AUTO_INCREMENT,
  order_id      INT UNSIGNED NOT NULL,
  product_id    INT UNSIGNED NOT NULL,
  product_name  VARCHAR(150)  NOT NULL,                 -- snapshot nama saat dipesan
  price         DECIMAL(12,2) NOT NULL,                 -- snapshot harga saat dipesan
  quantity      INT UNSIGNED  NOT NULL,
  subtotal      DECIMAL(12,2) NOT NULL,
  PRIMARY KEY (id),
  KEY idx_od_order (order_id),
  KEY idx_od_product (product_id),
  CONSTRAINT chk_od_quantity CHECK (quantity > 0),
  CONSTRAINT fk_od_order
    FOREIGN KEY (order_id) REFERENCES orders(id)
    ON UPDATE CASCADE
    ON DELETE CASCADE,
  CONSTRAINT fk_od_product
    FOREIGN KEY (product_id) REFERENCES products(id)
    ON UPDATE CASCADE
    ON DELETE RESTRICT   -- produk yang sudah pernah dipesan tidak bisa dihapus
) ENGINE=InnoDB;

-- =====================================================
-- DATA CONTOH (untuk pengujian)
-- Akun admin TIDAK dibuat di sini -> gunakan: npm run seed:admin
-- Gambar produk dikosongkan; isi lewat upload Cloudinary dari halaman admin.
-- =====================================================

INSERT INTO categories (name, description) VALUES
  ('Fresh Flower Bouquet',       'Buket bunga segar yang dirangkai langsung oleh florist kami.'),
  ('Artificial & Dried Flower',  'Bunga artifisial dan kering yang awet, cocok untuk kenang-kenangan.'),
  ('Money Bouquet & Gift Box',   'Buket uang dan kotak hadiah untuk momen spesial.');

INSERT INTO products (category_id, name, description, price) VALUES
  (1, 'Rose Elegance Bouquet',
      'Buket mawar pink segar dengan wrapping krem yang anggun. Pilihan tepat untuk anniversary dan ulang tahun.',
      285000.00),
  (1, 'Sunset Tulip Arrangement',
      'Rangkaian tulip warna hangat dalam vas kaca, memberi kesan hangat dan ceria.',
      350000.00),
  (3, 'Premium Snack & Flower Box',
      'Gift box berisi aneka snack premium dan rangkaian bunga kecil dengan kartu ucapan.',
      325000.00),
  (2, 'Graduation Eternal Bloom',
      'Buket bunga kering dan artifisial dengan boneka wisuda, tahan lama sebagai kenangan kelulusan.',
      245000.00);
