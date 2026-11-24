# Project Progress & Status Tracker — NexBill

Dokumen ini diperbarui secara berkala sebagai catatan kemajuan nyata (*real progress*) dari implementasi fitur, hasil verifikasi, dan status setiap fase pengembangan.

---

## Status Fase

| Fase | Deskripsi | Status | Tanggal Penyelesaian |
| :--- | :--- | :--- | :--- |
| **Phase 0** | Analysis, Architecture, Schema Normalization, and Planning | **DONE** | 24 November 2026 |
| **Phase 1** | Project Foundation (Monorepo, Laravel Setup, Flutter Setup) | **DONE** | 24 November 2026 |
| **Phase 2** | Backend Foundation (Auth, Categories, Transactions, Policies) | **DONE** | 24 November 2026 |
| **Phase 3** | Subscription Engine, Payment Execution, Dashboard API | **DONE** | 24 November 2026 |
| **Phase 4** | Mobile UI Implementation & REST API Integration | PENDING | Menunggu instruksi user |
| **Phase 5** | Local Notifications, Rescheduling, Polish, Android Review | PENDING | - |
| **Phase 6** | Railway Deployment, Release Build APK, Final Academic Report| PENDING | - |

---

## Catatan Detail Per Fase

### Phase 0: Analysis and Planning (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Inspeksi menyeluruh terhadap environment Windows 11, Flutter 3.50.1, Dart 3.14.0, PHP 8.3.35, Composer 2.10.3, Android SDK, dan emulator target.
  2. Menganalisis kebutuhan aplikasi NexBill dari proposal, skenario penggunaan, dan adaptasi antarmuka dari web ke mobile Android.
  3. Mengidentifikasi kekurangan pada ERD awal (anomali tabel reminder, presisi tipe data moneter, risiko double-counting pada pembayaran langganan, dan isolasi data per-user).
  4. Merancang skema database ternormalisasi lengkap dengan relasi, indeks, dan constraint idempotency.
  5. Menyusun dokumentasi teknis komprehensif: `PRD.md`, `TECH_STACK.md`, `DATABASE_SCHEMA.md`, `API_SPECIFICATION.md`, `DESIGN_SYSTEM.md`, `IMPLEMENTATION_PLAN.md`, `TESTING_PLAN.md`, `DEPLOYMENT_GUIDE.md`, `PROGRESS.md`, `AGENTS.md`, dan `README.md`.
* **File yang Dihasilkan**:
  - Seluruh dokumen di `docs/` dan root workspace.

---

### Phase 1: Project Foundation (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Inisialisasi Git monorepo di `C:\TubesPL\Projects\NexBill` dengan konfigurasi `.gitignore` komprehensif (memproteksi file `.env`, storage, database lokal, dan cache build).
  2. Inisialisasi proyek Backend Laravel 11 (`C:\TubesPL\Projects\NexBill\backend`):
     - Konfigurasi database development SQLite (`database/database.sqlite`).
     - Instalasi Laravel Sanctum (`composer require laravel/sanctum` via `php artisan install:api`).
     - Migrasi awal database (`users`, `cache`, `jobs`, `personal_access_tokens`).
     - Pemasangan trait `HasApiTokens` pada model `User`.
     - Eksekusi testing bawaan PHPUnit (`2 passed, 2 assertions`).
  3. Inisialisasi proyek Frontend Flutter 3.50.1 / Dart 3.14.0 (`C:\TubesPL\Projects\NexBill\frontend`):
     - Pemasangan dependensi resmi: `flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `fl_chart`, `intl`, `flutter_local_notifications`, `timezone`.
     - Penerapan arsitektur *Feature-First Modular* (`core/` dan `features/`).
     - Setup tema Material 3 (`AppTheme` & `AppColors`) sesuai `DESIGN_SYSTEM.md`.
     - Setup routing deklaratif `GoRouter` dengan `StatefulShellRoute` (Beranda, Transaksi, Langganan, Profil, serta Auth screen).
     - Pengujian statis (`flutter analyze`: No issues found).
     - Pengujian smoke widget test (`flutter test`: All tests passed).

---

### Phase 2: Backend Foundation (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Database Migration lengkap (`users`, `categories`, `subscriptions`, `transactions`, `reminders`).
  2. Eloquent Models & OOP relationships (`User`, `Category`, `Subscription`, `Transaction`, `Reminder`).
  3. Autentikasi Sanctum & Seeder 9 kategori default per pengguna baru.
  4. Manajemen Kategori CRUD & Policy Authorization.
  5. Manajemen Transaksi CRUD dengan pertahanan validasi kepemilikan kategori.
  6. Automated feature tests (25 tests passed).

---

### Phase 3: Subscription Engine, Payment Execution, & Dashboard Analytics (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. **Subscription Management CRUD & Policy**:
     - `SubscriptionPolicy`: Menjamin isolasi data langganan per akun pengguna (403 Forbidden pada akses akun lain).
     - Form Requests: `StoreSubscriptionRequest`, `UpdateSubscriptionRequest`, `PaySubscriptionRequest`.
     - `SubscriptionService`: Penanganan siklus tagihan (`weekly`, `monthly`, `quarterly`, `yearly`).
     - `SubscriptionResource`: Mengembalikan `normalized_monthly_cost` dan `days_remaining` menuju jatuh tempo.
     - Controller: `SubscriptionController` (`GET`, `POST`, `GET {id}`, `PUT {id}`, `DELETE {id}`, `GET {id}/payments`).
  2. **Logika Normalisasi Biaya & Kalkulasi Tanggal Aman**:
     - Formula normalisasi bulanan:
       - Weekly: `round(cost * 52 / 12, 2)`
       - Monthly: `cost`
       - Quarterly: `round(cost / 3, 2)`
       - Yearly: `round(cost / 12, 2)`
     - Algoritma pemajuan tanggal jatuh tempo (`calculateNextBillingDate`) yang aman terhadap akhir bulan (31 Jan $\rightarrow$ 28 Feb) dan tahun kabisat (31 Jan 2028 $\rightarrow$ 29 Feb 2028) menggunakan `addMonthNoOverflow()`.
  3. **Eksekusi Pembayaran ("Mark as Paid") dengan Idempotency**:
     - Endpoint `POST /api/v1/subscriptions/{id}/pay`.
     - Transaksi database atomik: mencatat pengeluaran riil baru di tabel `transactions`, memajukan tanggal jatuh tempo `next_billing_date`, dan menyinkronkan jadwal `reminders`.
     - **Pencegahan Duplicate Payment**: Dilindungi oleh pengecekan logika aplikasi dan unique constraint database pada `(subscription_id, subscription_due_date)`. Percobaan membayar siklus yang sama dua kali menghasilkan error 422 Unprocessable Entity.
  4. **Financial Dashboard & Zero Double-Counting**:
     - Endpoint `GET /api/v1/dashboard`: Mengembalikan saldo bersih, total pemasukan, total pengeluaran, jumlah langganan aktif, estimasi biaya komitmen bulanan, langganan terdekat, dan 5 transaksi terakhir.
     - **Prinsip Zero Double-Counting**: Proyeksi biaya langganan hanya ditampilkan sebagai komitmen keuangan, tidak mengurangi saldo kas riil sebelum benar-benar ditandai sudah dibayar.
     - Endpoint `GET /api/v1/analytics/expenses`: Tren pemasukan vs pengeluaran selama 6 bulan terakhir.
     - Endpoint `GET /api/v1/analytics/categories`: Distribusi pengeluaran per kategori lengkap dengan persentase proporsional.
  5. **Notification Center API**:
     - Endpoint `GET /api/v1/notifications`: Mengambil jadwal pengingat tagihan langganan.
     - Endpoint `PATCH /api/v1/notifications/{id}/read`: Menandai notifikasi telah dibaca (`read_at`).
  6. **Automated Feature Tests**:
     - `tests/Feature/SubscriptionTest.php`: 10 skenario (CRUD, isolasi tenant, normalisasi biaya, kalkulasi tanggal akhir bulan/kabisat, eksekusi pembayaran atomik, dan pencegahan duplikasi pembayaran).
     - `tests/Feature/DashboardTest.php`: 3 skenario (kalkulasi ringkasan, zero double-counting, tren 6 bulan, dan distribusi persentase kategori).
     - `tests/Feature/NotificationTest.php`: 3 skenario (daftar pengingat, mark as read, dan otorisasi cross-user).
* **Hasil Pengujian**:
  - `php artisan test`: **Passed! (38 tests, 145 assertions, 0 failures)**.
  - `flutter test`: **Passed! (1 test, 0 failures)**.
* **Tahapan Berikutnya**:
  - Menunggu instruksi pengguna untuk memulai **Phase 4: Mobile UI and Integration** (Implementasi Dio client dengan auth interceptor, Riverpod providers, UI autentikasi, Dashboard interaktif dengan FL Chart, UI transaksi, UI manajemen kategori, dan UI langganan digital).
