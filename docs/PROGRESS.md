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

**Tanggal Selesai**: 24 November 2026

#### Implementasi yang Diselesaikan

1. **Core Infrastructure**:
   - `ApiClient` (Dio singleton, auth Bearer interceptor, 401 auto-logout, error extractor).
   - `TokenStorage` (FlutterSecureStorage wrapper).
   - `CurrencyFormatter` & `DateFormatter` (locale `id_ID`).
   - `AppConfig.apiBaseUrl` diperbaiki ke `http://10.0.2.2:8000/api` (tanpa `/v1` prefix agar provider path `/v1/...` tidak menghasilkan `/api/v1/v1/...`).
   - `main.dart` diperbaiki: `await initializeDateFormatting('id_ID', null)` dijalankan sebelum `runApp()`.

2. **Data Models** (Dart):
   - `UserModel`, `CategoryModel`, `TransactionModel`, `SubscriptionModel`, `DashboardSummaryModel`, `ExpenseTrendModel`, `CategoryDistributionModel`, `NotificationModel`.

3. **Riverpod State Providers**:
   - `authProvider` (StateNotifier): `checkAuthStatus`, `login`, `register`, `logout`.
   - `categoriesProvider`: `loadCategories`, `addCategory`, `deleteCategory`.
   - `transactionsProvider`: `loadTransactions` (filter type/category/search), `addTransaction`, `deleteTransaction`.
   - `subscriptionsProvider`: `loadSubscriptions`, `addSubscription`, `markAsPaid`, `deleteSubscription`, `totalMonthlyEstimatedCost`.
   - `dashboardProvider`: `loadDashboard` (summary + 6-month trends + category distribution), `refresh()`.
   - `notificationsProvider`: `loadNotifications`, `markAsRead`.

4. **GoRouter Navigation**:
   - Deklaratif auth guard (`/splash`, `/login`, `/register`, `/dashboard`, `/transactions`, `/subscriptions`, `/profile`, `/categories`, `/notifications`).
   - `StatefulShellRoute.indexedStack` untuk tab Beranda/Transaksi/Langganan/Profil.

5. **Layar & UI (Flutter)**:
   - **SplashScreen**: Loading indicator saat `checkAuthStatus()`.
   - **LoginScreen**: Validasi form, loading spinner, snackbar error.
   - **RegisterScreen**: 4 field (nama, email, password, konfirmasi), validasi lengkap.
   - **DashboardScreen**: Kartu saldo bersih, FL Chart bar chart 6-bulan, banner komitmen langganan, upcoming subscriptions, recent transactions, notifikasi bell badge.
   - **TransactionsScreen**: Search bar, filter chips (Semua/Pengeluaran/Pemasukan), date-grouped list, bottom sheet tambah transaksi (toggle income/expense, Rupiah amount, kategori dropdown, date picker, payment method dropdown, notes), swipe/tap delete.
   - **SubscriptionsScreen**: Kartu total komitmen, jumlah aktif, list dengan badge sisa hari, tombol "Sudah Dibayar" + konfirmasi dialog, add bottom sheet.
   - **CategoriesScreen**: Tab Pemasukan/Pengeluaran, add bottom sheet (nama, warna, ikon), delete.
   - **NotificationsScreen**: List reminder, mark as read.
   - **ProfileScreen**: Info user, logout.

6. **Build & Gradle**:
   - `android/app/build.gradle.kts` ditambahkan `isCoreLibraryDesugaringEnabled = true` dan `coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")` untuk kompatibilitas `flutter_local_notifications`.

#### Perbaikan Bug Phase 4

| # | Bug | Root Cause | Fix |
|---|-----|-----------|-----|
| 1 | `profile_screen.dart` import error | Relative path `../../auth/...` tidak valid | Ganti ke `package:nexbill/features/auth/...` |
| 2 | `use_build_context_synchronously` warning | `context` dipakai setelah `await` tanpa `mounted` guard | Simpan `ScaffoldMessenger` sebelum `await`, tambah `mounted` check |
| 3 | Unused imports `dashboard_screen.dart` | `subscription_model` & `transaction_model` import tidak terpakai | Hapus 2 baris import |
| 4 | `LocaleDataException` di widget test | `initializeDateFormatting` belum dipanggil | Tambah `await initializeDateFormatting('id_ID')` di `main()` dan `setUpAll` test |
| 5 | `gradle build` gagal | `flutter_local_notifications` butuh Java desugaring | Aktifkan `isCoreLibraryDesugaringEnabled` + tambah `desugar_jdk_libs` dependency |
| 6 | API error `api/v1/v1/auth/login` | `apiBaseUrl` sudah mengandung `/v1` dan providers juga menambahkan `/v1/` | Perbaiki `apiBaseUrl` dari `.../api/v1` ke `.../api` |

#### Hasil Verifikasi Emulator (Android 17 API 37, `Medium_Phone_API_37.0`)

| Screen | Status | Keterangan |
|--------|--------|-----------|
| Login Screen | ✅ | UI render sempurna, validasi form berjalan |
| Register Screen | ✅ | 4 field muncul, validasi error tampil merah |
| Dashboard Screen | ✅ | Sukses login, dashboard dengan data live (Saldo Rp 0, 0 Aktif, 6-bulan chart) |
| Transactions Screen | ✅ | Empty state "Belum ada transaksi ditemukan", filter chips, search bar |
| Navigation Bar | ✅ | Beranda/Transaksi/Langganan/Profil tab berfungsi |

#### Hasil Testing

| Pengujian | Hasil |
|-----------|-------|
| `flutter analyze` | **No issues found** |
| `flutter test` (widget tests) | **2/2 passed** |
| `php artisan test` (backend) | **38/38 passed, 145 assertions** |
| `flutter build apk --debug` | **Sukses** (`app-debug.apk`) |
| Emulator install & launch | **Sukses** (login flow end-to-end berhasil) |

#### File Utama yang Dimodifikasi/Dibuat

```
frontend/
├── lib/main.dart                              (async + initializeDateFormatting)
├── lib/core/config/app_config.dart            (apiBaseUrl fix: /api bukan /api/v1)
├── lib/core/network/api_client.dart
├── lib/core/storage/token_storage.dart
├── lib/core/utils/currency_formatter.dart
├── lib/core/utils/date_formatter.dart
├── lib/core/routing/app_router.dart
├── lib/features/auth/presentation/providers/auth_provider.dart
├── lib/features/auth/presentation/screens/{splash,login,register}_screen.dart
├── lib/features/dashboard/data/models/dashboard_models.dart
├── lib/features/dashboard/presentation/providers/dashboard_provider.dart
├── lib/features/dashboard/presentation/screens/dashboard_screen.dart
├── lib/features/transactions/data/models/transaction_model.dart
├── lib/features/transactions/presentation/providers/transactions_provider.dart
├── lib/features/transactions/presentation/screens/transactions_screen.dart
├── lib/features/subscriptions/data/models/subscription_model.dart
├── lib/features/subscriptions/presentation/providers/subscriptions_provider.dart
├── lib/features/subscriptions/presentation/screens/subscriptions_screen.dart
├── lib/features/categories/data/models/category_model.dart
├── lib/features/categories/presentation/providers/categories_provider.dart
├── lib/features/categories/presentation/screens/categories_screen.dart
├── lib/features/notifications/data/models/notification_model.dart
├── lib/features/notifications/presentation/providers/notifications_provider.dart
├── lib/features/notifications/presentation/screens/notifications_screen.dart
├── lib/features/profile/presentation/screens/profile_screen.dart
├── android/app/build.gradle.kts              (coreLibraryDesugaring fix)
└── test/widget_test.dart                      (FakeAuthNotifier + FakeDashboardNotifier)
```

---

## Tahapan Berikutnya: Phase 5

### Phase 5: Local Notifications & Polish
- Implementasi scheduling notifikasi lokal Flutter (`flutter_local_notifications` + `timezone`) untuk pengingat jatuh tempo langganan.
- Background refresh periodic subscriptions.
- Polish UI: loading shimmer, pull-to-refresh, error retry.
- Testing notifikasi pada emulator.
- Git commit Phase 5.

> **CHECKPOINT**: Phase 4 selesai. Menunggu konfirmasi pengguna untuk memulai Phase 5.
