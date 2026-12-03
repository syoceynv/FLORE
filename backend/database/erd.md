# ERD — db_flore (FLORE — Flower & Gift)

## Diagram (Mermaid)

Render di GitHub / VS Code (ekstensi Markdown Preview Mermaid) atau https://mermaid.live

```mermaid
erDiagram
    USERS {
        INT id PK "AUTO_INCREMENT"
        VARCHAR_100 name
        VARCHAR_150 email UK
        VARCHAR_255 password "hash bcrypt"
        ENUM role "admin | customer"
        VARCHAR_500 photo_url
        VARCHAR_255 photo_public_id
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
    CATEGORIES {
        INT id PK "AUTO_INCREMENT"
        VARCHAR_100 name UK
        TEXT description
        TIMESTAMP created_at
    }
    PRODUCTS {
        INT id PK "AUTO_INCREMENT"
        INT category_id FK
        VARCHAR_150 name
        TEXT description
        DECIMAL_12_2 price
        VARCHAR_500 image_url
        VARCHAR_255 image_public_id
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
    ORDERS {
        INT id PK "AUTO_INCREMENT"
        VARCHAR_30 order_number UK
        INT user_id FK
        VARCHAR_100 recipient_name
        VARCHAR_20 recipient_phone
        ENUM delivery_type "delivery | pickup"
        TEXT address
        TEXT greeting_message
        ENUM payment_method "transfer_bank | e_wallet | qris"
        ENUM payment_status "belum_dibayar | sudah_dibayar"
        DECIMAL_12_2 total_price
        ENUM status "menunggu | diproses | dikirim | selesai | dibatalkan"
        TIMESTAMP created_at
        TIMESTAMP updated_at
    }
    ORDER_DETAILS {
        INT id PK "AUTO_INCREMENT"
        INT order_id FK
        INT product_id FK
        VARCHAR_150 product_name
        DECIMAL_12_2 price
        INT quantity
        DECIMAL_12_2 subtotal
    }

    CATEGORIES ||--o{ PRODUCTS : "memiliki"
    USERS ||--o{ ORDERS : "membuat"
    ORDERS ||--|{ ORDER_DETAILS : "berisi"
    PRODUCTS ||--o{ ORDER_DETAILS : "dipesan di"
```

## Relasi dan Foreign Key

| Relasi | Kardinalitas | Foreign Key | ON DELETE |
|---|---|---|---|
| categories → products | 1 : N | `products.category_id` → `categories.id` | RESTRICT |
| users → orders | 1 : N | `orders.user_id` → `users.id` | RESTRICT |
| orders → order_details | 1 : N | `order_details.order_id` → `orders.id` | CASCADE |
| products → order_details | 1 : N | `order_details.product_id` → `products.id` | RESTRICT |

Semua FK memakai `ON UPDATE CASCADE`.

## Catatan desain

- **RESTRICT** pada kategori, user, dan produk menjaga riwayat pesanan tetap utuh. Backend akan menerjemahkan error ini menjadi pesan yang jelas (misalnya "Kategori masih memiliki produk").
- **order_details.product_name & price** adalah *snapshot*. Riwayat pesanan tetap benar walaupun harga atau nama produk diubah admin kemudian.
- **status `dikirim`** ditampilkan di aplikasi sebagai "Dikirim" (delivery) atau "Siap Diambil" (pickup), berdasarkan `orders.delivery_type`.
- **payment_status** hanya pencatatan manual. Tidak ada integrasi payment gateway.
- **photo_url / image_url** dan **public_id** menyimpan hasil upload Cloudinary; `public_id` dipakai untuk menghapus gambar lama.
- **Role admin** tidak bisa dipilih saat register; akun admin dibuat dengan `npm run seed:admin`.
