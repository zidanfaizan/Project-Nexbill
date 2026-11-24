# Project Progress & Status Tracker — NexBill

Dokumen ini diperbarui secara berkala sebagai catatan kemajuan nyata (*real progress*) dari implementasi fitur, hasil verifikasi, dan status setiap fase pengembangan.

---

## Status Fase

| Fase | Deskripsi | Status | Tanggal Penyelesaian |
| :--- | :--- | :--- | :--- |
| **Phase 0** | Analysis, Architecture, Schema Normalization, and Planning | **DONE** | 24 November 2026 |
| **Phase 1** | Project Foundation (Monorepo, Laravel Setup, Flutter Setup) | **DONE** | 24 November 2026 |
| **Phase 2** | Backend Foundation (Auth, Categories, Transactions, Policies) | **DONE** | 24 November 2026 |
| **Phase 3** | Subscription Engine, Payment Execution, Dashboard API | PENDING | Menunggu instruksi user |
| **Phase 4** | Mobile UI Implementation & REST API Integration | PENDING | - |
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
  1. **Database Migration Lengkap**:
     - `users`: penambahan kolom `currency` (default 'IDR') dan `email_reminder_enabled` (boolean).
     - `categories`: `id`, `user_id`, `name`, `type` (income/expense), `icon`, `color`, `softDeletes`, composite index `(user_id, type)`.
     - `subscriptions`: `id`, `user_id`, `category_id`, `name`, `cost` (DECIMAL 15,2), `billing_cycle`, `start_date`, `next_billing_date`, `reminder_days_before`, `auto_renew`, `status`, `notes`, `cancelled_at`, `softDeletes`.
     - `transactions`: `id`, `user_id`, `category_id`, `subscription_id` (nullable), `amount` (DECIMAL 15,2), `type`, `description`, `transaction_date`, `subscription_due_date` (nullable), `payment_method`, `notes`, `softDeletes`, unique composite index `(subscription_id, subscription_due_date)` untuk proteksi *idempotency*.
     - `reminders`: `id`, `subscription_id`, `remind_at`, `status`, `sent_at`, `read_at`.
  2. **Eloquent Models & Relationships**:
     - `User`, `Category`, `Subscription`, `Transaction`, `Reminder` dengan relasi OOP (`hasMany`, `belongsTo`), casting tipe data desimal dan tanggal, serta soft delete.
  3. **Sanctum Authentication API & Default Seeder**:
     - Form Requests: `RegisterRequest`, `LoginRequest`.
     - Service: `AuthService` (secara otomatis men-seed 9 kategori default esensial untuk akun baru dalam transaksi DB atomik).
     - Endpoints: `POST /api/v1/auth/register`, `POST /api/v1/auth/login`, `POST /api/v1/auth/logout`, `GET /api/v1/auth/me`.
  4. **Category Management CRUD & Authorization**:
     - Policy: `CategoryPolicy` (memastikan isolasi multi-tenant).
     - Form Requests: `StoreCategoryRequest`, `UpdateCategoryRequest`.
     - Service & Resource: `CategoryService`, `CategoryResource`.
     - Controller: `CategoryController` (`GET`, `POST`, `GET {id}`, `PUT {id}`, `DELETE {id}`).
  5. **Transaction Management CRUD & Multi-Tenant Guard**:
     - Policy: `TransactionPolicy`.
     - Form Requests: `StoreTransactionRequest` (memvalidasi kepemilikan `category_id` oleh user yang login), `UpdateTransactionRequest`.
     - Service & Resource: `TransactionService` (filter tanggal, kategori, jenis, search keyword, pagination), `TransactionResource`.
     - Controller: `TransactionController`.
  6. **Automated Feature Tests**:
     - `tests/Feature/AuthTest.php`: 8 test cases (register, default categories seeding, email duplikat, login berhasil/gagal, logout, me, unauthenticated 401).
     - `tests/Feature/CategoryTest.php`: 8 test cases (list user categories, filter type, create, update, soft delete, cross-user isolation 403).
     - `tests/Feature/TransactionTest.php`: 7 test cases (create income/expense, decimal accuracy, block other user category 422, filter multi-kriteria, search keyword, update, soft delete, cross-user manipulation 403).
* **Hasil Pengujian**:
  - `php artisan test`: **Passed! (25 tests, 89 assertions, 0 failures)**.
* **Tahapan Berikutnya**:
  - Menunggu instruksi pengguna untuk melangkah ke **Phase 3: Subscription and Analytics Backend** (Implementasi logika siklus langganan, service kalkulasi tanggal anti-anomali kabisat/akhir bulan, transaksi atomik "Mark as Paid", kalkulasi dashboard, dan analytics endpoint).
