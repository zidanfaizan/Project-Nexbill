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
| **Phase 4** | Mobile UI Implementation & REST API Integration | **DONE** | 24 November 2026 |
| **Phase 5** | Local Notifications, Rescheduling, Polish, Android Review | **DONE** | 25 November 2026 |
| **Phase 6** | Railway Deployment, MySQL Production, Release APK, E2E | **DONE** | 30 November 2026 |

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
  1. Inisialisasi Git monorepo di `C:\TubesPL\Projects\NexBill` dengan konfigurasi `.gitignore` komprehensif.
  2. Inisialisasi proyek Backend Laravel 11 + Sanctum + SQLite dev setup.
  3. Inisialisasi proyek Frontend Flutter 3.50.1 / Dart 3.14.0 dengan arsitektur Feature-First Modular.
  4. Setup tema Material 3, GoRouter, dependensi utama.
* **Hasil Pengujian**: `flutter analyze`: No issues. `flutter test`: All passed.

---

### Phase 2: Backend Foundation (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Database Migration lengkap (`users`, `categories`, `subscriptions`, `transactions`, `reminders`).
  2. Eloquent Models & OOP relationships dengan Policy Authorization.
  3. Autentikasi Sanctum & Seeder 9 kategori default per pengguna baru.
  4. Manajemen Kategori & Transaksi CRUD dengan validasi kepemilikan.
  5. Automated feature tests: **25 tests passed**.

---

### Phase 3: Subscription Engine, Payment Execution, & Dashboard Analytics (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Subscription CRUD + normalisasi biaya bulanan (weekly/monthly/quarterly/yearly).
  2. Kalkulasi tanggal jatuh tempo aman terhadap akhir bulan & tahun kabisat (`addMonthNoOverflow()`).
  3. Eksekusi pembayaran atomik dengan idempotency constraint.
  4. Financial Dashboard API (saldo, pemasukan, pengeluaran, 6-month trends, distribusi kategori).
  5. Notification Center API (list reminders, mark as read).
* **Hasil Pengujian**: `php artisan test`: **38 tests, 145 assertions, 0 failures**.

---

### Phase 4: Mobile UI Implementation & REST API Integration (Selesai)
* **Pekerjaan yang Diselesaikan**:
  1. Core Infrastructure (`ApiClient` Dio singleton, `TokenStorage`, `CurrencyFormatter`, `DateFormatter`, `AppConfig`).
  2. Riverpod State Providers & GoRouter declarative navigation.
  3. Implementasi layar utama (`SplashScreen`, `LoginScreen`, `RegisterScreen`, `DashboardScreen`, `TransactionsScreen`, `SubscriptionsScreen`, `CategoriesScreen`, `NotificationsScreen`, `ProfileScreen`).
  4. Build & Gradle coreLibraryDesugaring setup untuk Java 8+ APIs.
* **Hasil Pengujian**: `flutter analyze`: No issues. `flutter test`: 2/2 passed. `php artisan test`: 38/38 passed.

---

### Phase 5: Local Notifications, Rescheduling, Polish, & Android Review (Selesai)

**Tanggal Selesai**: 25 November 2026

#### 1. Perbaikan Bug & UX Khusus
- **Fix Logika Status Langganan**:
  - *Sebelumnya*: Kartu langganan langsung menampilkan tombol hijau "Sudah Dibayar" sebelum pengguna mengeklik, sehingga membingungkan pengguna.
  - *Perbaikan*: Sebelum dibayar, kartu menampilkan badge amber `[⚠ Belum Dibayar]` dan action button `[💳 Bayar Tagihan]`. Setelah dikonfirmasi via modal dialog, status berubah menjadi `[✔ Sudah Dibayar]` (hijau `#DCFCE7`) dan tombol menjadi `[✓ Lunas]` (non-aktif).
- **Fix Kategori Dropdown pada Tambah Transaksi & Langganan**:
  - Mengubah pemanggilan `ref.read` menjadi reactive `ref.watch(categoriesProvider)` via `Consumer` pada sheet tambah transaksi dan langganan.
  - Memperbaiki pengiriman parameter `context` ke `ctx` dialog modal bottom sheet agar dialog pembuatan kategori baru tampil di layer terdepan.
  - Menambahkan auto-fetch `categoriesProvider.loadCategories()` saat `DashboardScreen` diinisialisasi dan saat sheet tambah transaksi/langganan dibuka.

#### 2. Layanan Notifikasi Lokal & Izin Android (`NotificationService`)
- Implementasi singleton `NotificationService` menggunakan `flutter_local_notifications: ^19.5.0` dan `timezone: ^0.10.1`.
- Inisialisasi timezone default `Asia/Jakarta` (`tz.getLocation('Asia/Jakarta')`).
- Saluran notifikasi Android: `nexbill_reminders` (`Importance.max`, `Priority.high`, vibration & sound).
- Dukungan izin sistem Android 13+ (API 33+) & Android 17 (API 37): `POST_NOTIFICATIONS` runtime prompt dan `SCHEDULE_EXACT_ALARM` / Alarms & Reminders permission.
- Receiver deklaratif pada `AndroidManifest.xml`: `ScheduledNotificationReceiver` dan `ScheduledNotificationBootReceiver` untuk penjadwalan alarm pasca-reboot.
- Sinkronisasi otomatis pengingat langganan (`syncSubscriptionsReminders`) pada setiap pembaruan daftar langganan dan pembatalan (`cancelAll`) saat logout.

#### 3. Backend API Tambahan Phase 5
- `PUT /v1/auth/profile`: Update profil pengguna (`name`, `currency`, `email_reminder_enabled`).
- `PATCH /v1/notifications/read-all`: Menandai seluruh notifikasi pengingat yang belum dibaca menjadi sudah dibaca secara massal.

#### 4. Pembaruan Layanan & Tampilan
- **ProfileScreen**:
  - Kartu Profil Pengguna dengan inisial avatar dinamis, email, mata uang, dan modal interaktif "Ubah Profil & Mata Uang".
  - Kartu "Pengaturan Notifikasi & Pengingat": SwitchListTile Pengingat Email, tombol "Cek Izin" Sistem, tombol "Tes Sekarang" Notifikasi Lokal, dan tombol "Sinkronkan" Jadwal Pengingat.
  - Kartu "Fitur & Manajemen": Akses langsung ke Manajemen Kategori dan Pusat Notifikasi.
  - Informasi Aplikasi dan tombol Logout dengan dialog konfirmasi.
- **NotificationsScreen (Pusat Notifikasi)**:
  - Filter chips "Semua" dan "Belum Dibaca" dengan badge counter dinamis.
  - Kartu notifikasi tagihan jatuh tempo dengan indikator belum dibaca (blue dot) dan tombol tandai dibaca.
  - Tombol aksi massal "Tandai Semua Dibaca" dan pemicu uji notifikasi status bar.
- **Pull-to-Refresh & Konsistensi UI**:
  - `RefreshIndicator` aktif di seluruh layar: Dashboard (dashboard data + categories), Transaksi (termasuk saat empty state), Langganan, dan Manajemen Kategori.
  - Desain mematuhi aturan anti-slop pada `docs/DESIGN_SYSTEM.md`: radius kartu 12dp, warna primer `#2563EB`, background `#F8FAFC`, surface `#FFFFFF`.

#### 5. Hasil Pengujian & Verifikasi

| Pengujian | Status | Rincian |
| :--- | :---: | :--- |
| `flutter analyze` | ✅ **PASS** | 0 issues found |
| `flutter test` | ✅ **PASS** | 2/2 tests passed (widget tests) |
| `php artisan test` | ✅ **PASS** | 38/38 tests passed, 145 assertions, 0 failures |
| Android Runtime Permissions | ✅ **PASS** | Pop-up izin "Allow NexBill to send notifications?" dan "Alarms & Reminders" berhasil |
| Local Notification Test | ✅ **PASS** | Heads-up banner status bar `🔔 Uji Notifikasi NexBill` tampil real-time |
| Subscription Payment UX | ✅ **PASS** | Status `Belum Dibayar` berubah menjadi `Sudah Dibayar` / `Lunas` setelah klik |
| Category Dropdown & Quick Add | ✅ **PASS** | Kategori termuat otomatis dan dapat ditambah dinamis |

---

### Phase 6: Railway Deployment, MySQL Production, & Release APK (Selesai)

**Tanggal Selesai**: 30 November 2026

#### 1. Kesiapan Production & Hardening
- **Reverse Proxy & HTTPS**: `trustProxies(at: '*')` (`bootstrap/app.php`), `URL::forceScheme('https')` saat `APP_ENV=production` (`AppServiceProvider`), rate limiter `throttle:30,1` pada auth, dan `config/cors.php`.
- **Container & Railway Config**: `backend/Dockerfile` (`php:8.3-apache`), `backend/docker/start.sh` (port dinamis `$PORT`, rebuild config/route/view cache, safety guard `RUN_MIGRATIONS`), `backend/railway.json`, `backend/.dockerignore`, serta `HealthController` (`GET /api/v1/health`).
- **Kompatibilitas MySQL**: Penangkapan `Duplicate entry` (SQLSTATE `23000`) pada `SubscriptionService`, validasi `route:cache` tanpa Closure route, dan 8 tabel migration MySQL 8.x terverifikasi.
- **Flutter Production & Android Manifest**: `AppConfig.normalizedApiBaseUrl`, `usesCleartextTraffic="false"` di `main/AndroidManifest.xml` (cleartext hanya di `debug/AndroidManifest.xml`), dan `proguard-rules.pro` untuk menjaga `flutter_local_notifications` + `Gson` saat R8 minification aktif.

#### 2. Deployment Cloud & End-to-End Verification
- **GitHub Repository**: `https://github.com/zidanfaizan/Project-Nexbill.git` (branch `master`).
- **Railway Production URL**: `https://project-nexbill-production.up.railway.app`
- **Base API URL Flutter**: `https://project-nexbill-production.up.railway.app/api`
- **Database Production**: Railway Managed MySQL (8 tabel ter-migrasi dan aktif).

| Pengujian Production | Status | Rincian |
| :--- | :---: | :--- |
| `GET /up` & `GET /api/v1/health` | ✅ **PASS** | HTTP 200, `environment: production`, `database: connected` |
| Error Masking (`404` & `422`) | ✅ **PASS** | Respons JSON bersih tanpa stack trace (`APP_DEBUG=false`) |
| E2E API Flow (Railway MySQL) | ✅ **PASS** | Register + 9 kategori default, CRUD kategori & transaksi, langganan + pay cycle (`next_billing_date` maju), dashboard analytics zero double-counting, notifikasi, update profil, logout + token revocation (`401`) |
| `flutter build apk --release` | ✅ **PASS** | `frontend/build/app/outputs/flutter-apk/app-release.apk` (54.3 MB) dengan `--dart-define=API_BASE_URL=https://project-nexbill-production.up.railway.app/api` |
| Verifikasi Release APK di Emulator | ✅ **PASS** | Registrasi akun `Demo User` (`demo@nexbill.test`) sukses via HTTPS, Dashboard & daftar kategori dari Railway MySQL tampil tanpa crash R8 |

> **STATUS AKHIR**: Seluruh Phase 0 s.d. Phase 6 selesai dan terverifikasi secara end-to-end di lingkungan production Railway + Android Release APK.
