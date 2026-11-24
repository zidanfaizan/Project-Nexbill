# Database Schema & ERD Architecture — NexBill

## 1. Analisis Kritis & Evaluasi Rancangan Awal ERD

Berdasarkan analisis dokumen referensi rancangan awal dan spesifikasi teknis NexBill, diidentifikasi beberapa kekurangan arsitektural pada skema awal:

### 1.1 Masalah Anomali pada Entitas Reminder
* **Permasalahan**: Pada rancangan awal/dokumen referensi, atribut tabel pengingat (*reminders*) bercampur dengan atribut transaksi atau hanya berupa string deskriptif tanpa korelasi status eksekusi yang jelas.
* **Risiko**: Sulit melacak status apakah reminder sudah dikirim, dibaca, atau dijadwalkan ulang saat langganan dimodifikasi.
* **Solusi**: Melakukan normalisasi tabel `reminders` menjadi entitas relasional yang bersih:
  - `id`: Primary key.
  - `subscription_id`: Foreign key ke tabel `subscriptions` (cascade on delete).
  - `remind_at`: Timestamp kapan pengingat harus dibunyikan.
  - `status`: Enum (`scheduled`, `sent`, `dismissed`).
  - `sent_at`: Timestamp riil pengiriman (nullable).
  - `read_at`: Timestamp pengguna membuka/membaca notifikasi (nullable).

### 1.2 Masalah Tipe Data Moneter (Penyimpanan Nilai Uang)
* **Permasalahan**: Penggunaan tipe data `FLOAT` atau `DOUBLE` sering terjadi pada proyek pemula.
* **Risiko**: Floating-point arithmetic error (contoh: $0.1 + 0.2 = 0.30000000000000004$) yang dapat menyebabkan selisih pembukuan saldo finansial.
* **Solusi**: Seluruh kolom nominal uang (`amount`, `cost`) wajib menggunakan `DECIMAL(15, 2)` pada MySQL / representasi numerik presisi tinggi pada SQLite.

### 1.3 Pencegahan Pencatatan Transaksi Ganda (*Idempotency*)
* **Permasalahan**: Jika pengguna menekan tombol "Tandai Sudah Dibayar" berulang kali atau terjadi *network retry*, transaksi pengeluaran langganan bisa tercatat ganda pada bulan yang sama.
* **Solusi**: Menambahkan kolom `subscription_due_date` pada tabel `transactions` dan membuat komposit indeks/constraint unik kondisional pada `(subscription_id, subscription_due_date)`. Hal ini menjamin bahwa satu siklus tagihan langganan hanya dapat dicatat satu kali.

### 1.4 Pemisahan Kategori Bawaan (*Default*) dan Kategori Pengguna (*Custom*)
* **Permasalahan**: Kategori yang di-hardcode di kode program menyulitkan kustomisasi, sedangkan kategori yang hanya dibuat per user tanpa seeding default membingungkan pengguna baru.
* **Solusi**: Tabel `categories` memiliki relasi `user_id`. Saat pengguna mendaftar, backend secara otomatis melakukan seeding kategori default milik user tersebut. Selain itu, diterapkan `soft delete` (`deleted_at`) pada kategori agar transaksi masa lalu tetap memiliki nama & riwayat kategori utuh meskipun kategori tersebut sudah tidak lagi digunakan.

### 1.5 Multi-Tenancy & Data Isolation
* **Permasalahan**: Potensi kebocoran data (*data leakage*) jika query backend mempercayai `user_id` dari payload input request frontend.
* **Solusi**: Setiap entitas (`categories`, `transactions`, `subscriptions`) terikat pada `user_id` yang diverifikasi secara eksklusif melalui token autentikasi (`$request->user()->id`).

---

## 2. Visual Entity Relationship Diagram (ERD)

```mermaid
erDiagram
    USERS ||--o{ CATEGORIES : "owns"
    USERS ||--o{ TRANSACTIONS : "owns"
    USERS ||--o{ SUBSCRIPTIONS : "owns"
    CATEGORIES ||--o{ TRANSACTIONS : "categorizes"
    CATEGORIES ||--o{ SUBSCRIPTIONS : "categorizes"
    SUBSCRIPTIONS ||--o{ TRANSACTIONS : "generates payment"
    SUBSCRIPTIONS ||--o{ REMINDERS : "has scheduled"

    USERS {
        bigint id PK
        string name
        string email UK
        timestamp email_verified_at
        string password
        string currency
        boolean email_reminder_enabled
        string remember_token
        timestamp created_at
        timestamp updated_at
    }

    CATEGORIES {
        bigint id PK
        bigint user_id FK
        string name
        string type "income | expense"
        string icon
        string color
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }

    SUBSCRIPTIONS {
        bigint id PK
        bigint user_id FK
        bigint category_id FK
        string name
        decimal cost "DECIMAL(15,2)"
        string billing_cycle "weekly | monthly | quarterly | yearly"
        date start_date
        date next_billing_date
        int reminder_days_before
        boolean auto_renew
        string status "active | paused | cancelled"
        text notes
        timestamp cancelled_at
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }

    TRANSACTIONS {
        bigint id PK
        bigint user_id FK
        bigint category_id FK
        bigint subscription_id FK "nullable"
        decimal amount "DECIMAL(15,2)"
        string type "income | expense"
        string description
        date transaction_date
        date subscription_due_date "nullable"
        string payment_method
        text notes
        timestamp created_at
        timestamp updated_at
        timestamp deleted_at
    }

    REMINDERS {
        bigint id PK
        bigint subscription_id FK
        timestamp remind_at
        string status "scheduled | sent | dismissed"
        timestamp sent_at "nullable"
        timestamp read_at "nullable"
        timestamp created_at
        timestamp updated_at
    }
```

---

## 3. Detailed Data Dictionary

### 3.1 Table: `users`
Menyimpan identitas pengguna dan kredensial terenkripsi.

| Column | Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Primary Key |
| `name` | VARCHAR(255) | No | - | Nama lengkap pengguna |
| `email` | VARCHAR(255) | No | - | Alamat email (Unique Index) |
| `email_verified_at` | TIMESTAMP | Yes | NULL | Timestamp verifikasi email |
| `password` | VARCHAR(255) | No | - | Password ter-hash (Bcrypt) |
| `currency` | VARCHAR(10) | No | 'IDR' | Simbol/kode mata uang pengguna |
| `email_reminder_enabled`| BOOLEAN | No | FALSE | Preferensi reminder via email |
| `remember_token` | VARCHAR(100) | Yes | NULL | Token autentikasi remember me |
| `created_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pendaftaran |
| `updated_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembaruan profil |

### 3.2 Table: `categories`
Menyimpan kategori pengeluaran dan pemasukan pengguna.

| Column | Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Primary Key |
| `user_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `users(id)` ON DELETE CASCADE |
| `name` | VARCHAR(100) | No | - | Nama kategori (misal: "Makanan") |
| `type` | ENUM('income', 'expense') | No | 'expense' | Tipe peruntukan kategori |
| `icon` | VARCHAR(50) | No | 'folder' | Identifier ikon (Material Icons) |
| `color` | VARCHAR(20) | No | '#2563EB' | Kode hex warna kategori |
| `created_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembuatan |
| `updated_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembaruan |
| `deleted_at` | TIMESTAMP | Yes | NULL | Soft delete timestamp |

*Indexes*: `INDEX(user_id, type)`.

### 3.3 Table: `subscriptions`
Menyimpan daftar layanan langganan digital berulang milik pengguna.

| Column | Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Primary Key |
| `user_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `users(id)` ON DELETE CASCADE |
| `category_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `categories(id)` ON DELETE RESTRICT |
| `name` | VARCHAR(150) | No | - | Nama layanan (misal: "Spotify Premium") |
| `cost` | DECIMAL(15, 2) | No | 0.00 | Biaya langganan per siklus |
| `billing_cycle` | ENUM('weekly', 'monthly', 'quarterly', 'yearly') | No | 'monthly' | Siklus penagihan |
| `start_date` | DATE | No | - | Tanggal pertama berlangganan |
| `next_billing_date` | DATE | No | - | Tanggal jatuh tempo penagihan berikutnya |
| `reminder_days_before` | INT | No | 3 | Notifikasi H- berapa sebelum jatuh tempo |
| `auto_renew` | BOOLEAN | No | TRUE | Penanda apakah layanan auto-perpanjang |
| `status` | ENUM('active', 'paused', 'cancelled') | No | 'active' | Status keaktifan langganan |
| `notes` | TEXT | Yes | NULL | Catatan tambahan |
| `cancelled_at` | TIMESTAMP | Yes | NULL | Waktu pembatalan langganan |
| `created_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembuatan entri |
| `updated_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembaruan |
| `deleted_at` | TIMESTAMP | Yes | NULL | Soft delete timestamp |

*Indexes*: `INDEX(user_id, status)`, `INDEX(next_billing_date)`.

### 3.4 Table: `transactions`
Menyimpan catatan kas masuk dan keluar riil.

| Column | Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Primary Key |
| `user_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `users(id)` ON DELETE CASCADE |
| `category_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `categories(id)` ON DELETE RESTRICT |
| `subscription_id` | BIGINT UNSIGNED | Yes | NULL | Foreign Key -> `subscriptions(id)` ON DELETE SET NULL |
| `amount` | DECIMAL(15, 2) | No | 0.00 | Nilai nominal transaksi |
| `type` | ENUM('income', 'expense') | No | 'expense' | Jenis transaksi |
| `description` | VARCHAR(255) | No | - | Deskripsi transaksi |
| `transaction_date` | DATE | No | - | Tanggal transaksi dilakukan |
| `subscription_due_date`| DATE | Yes | NULL | Tanggal siklus tagihan jika dari langganan |
| `payment_method` | VARCHAR(50) | No | 'Cash' | Metode bayar ('Cash', 'BCA', 'GoPay', dll) |
| `notes` | TEXT | Yes | NULL | Catatan tambahan |
| `created_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembuatan |
| `updated_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembaruan |
| `deleted_at` | TIMESTAMP | Yes | NULL | Soft delete timestamp |

*Indexes*: `INDEX(user_id, transaction_date)`, `INDEX(user_id, type)`, `UNIQUE KEY uniq_sub_cycle(subscription_id, subscription_due_date)`.

### 3.5 Table: `reminders`
Menyimpan jadwal dan riwayat pengingat jatuh tempo langganan.

| Column | Type | Nullable | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `id` | BIGINT UNSIGNED | No | AUTO_INCREMENT | Primary Key |
| `subscription_id` | BIGINT UNSIGNED | No | - | Foreign Key -> `subscriptions(id)` ON DELETE CASCADE |
| `remind_at` | TIMESTAMP | No | - | Waktu reminder dijadwalkan berbunyi |
| `status` | ENUM('scheduled', 'sent', 'dismissed') | No | 'scheduled' | Status reminder |
| `sent_at` | TIMESTAMP | Yes | NULL | Waktu aktual terkirim |
| `read_at` | TIMESTAMP | Yes | NULL | Waktu dibuka oleh user di Notification Center |
| `created_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu dibuat |
| `updated_at` | TIMESTAMP | Yes | CURRENT_TIMESTAMP | Waktu pembaruan |

*Indexes*: `INDEX(subscription_id, remind_at)`, `INDEX(status)`.
