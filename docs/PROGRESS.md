# Project Progress & Status Tracker — NexBill

Dokumen ini diperbarui secara berkala sebagai catatan kemajuan nyata (*real progress*) dari implementasi fitur, hasil verifikasi, dan status setiap fase pengembangan.

---

## Status Fase

| Fase | Deskripsi | Status | Tanggal Penyelesaian |
| :--- | :--- | :--- | :--- |
| **Phase 0** | Analysis, Architecture, Schema Normalization, and Planning | **DONE** | 24 November 2026 |
| **Phase 1** | Project Foundation (Monorepo, Laravel Setup, Flutter Setup) | **DONE** | 24 November 2026 |
| **Phase 2** | Backend Foundation (Auth, Categories, Transactions, Policies) | PENDING | Menunggu instruksi user |
| **Phase 3** | Subscription Engine, Payment Execution, Dashboard API | PENDING | - |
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
* **Hasil Pengujian**:
  - **Backend (PHPUnit)**: 2/2 tests passed.
  - **Frontend (Flutter Test)**: 1/1 widget smoke test passed, 0 analysis warnings.
* **Tahapan Berikutnya**:
  - Menunggu instruksi pengguna untuk memulai **Phase 2: Backend Foundation** (Migrasi database lengkap `categories`, `transactions`, `subscriptions`, `reminders`, implementasi Form Requests, Policies, CRUD Kategori, dan CRUD Transaksi).
