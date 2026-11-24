# Implementation Plan & Roadmap — NexBill

Rencana implementasi ini dirancang secara bertahap (*incremental*) sesuai panduan master prompt, menjamin setiap tahapan diverifikasi melalui pengujian sebelum melangkah ke tahapan berikutnya.

---

## Phase 0 — Analysis and Planning (Current Phase)
- [x] Inspeksi mendalam lingkungan kerja (*Flutter 3.50.1, PHP 8.3, Composer 2.10, Android API 37*).
- [x] Analisis kebutuhan fungsional dan non-fungsional dari proposal & referensi.
- [x] Evaluasi dan normalisasi ERD (perbaikan tabel reminder, pencegahan double payment, presisi moneter).
- [x] Penyusunan dokumentasi arsitektur lengkap (PRD, Tech Stack, Schema, API Spec, Design System).
- [x] Checkpoint laporan Phase 0 dan menunggu persetujuan pengguna untuk Phase 1.

---

## Phase 1 — Project Foundation
- [ ] Inisialisasi struktur project monorepo di `C:\TubesPL\Projects\NexBill`:
  - `backend/`: Laravel 11 Project.
  - `frontend/`: Flutter Android Project.
- [ ] Konfigurasi Git monorepo dan `.gitignore` komprehensif (memastikan tidak ada secret atau build cache yang ter-commit).
- [ ] Setup Laravel Sanctum dan koneksi SQLite untuk development lokal (`database/database.sqlite`).
- [ ] Setup dependensi Flutter dasar:
  - `flutter_riverpod`, `go_router`, `dio`, `flutter_secure_storage`, `fl_chart`, `intl`, `flutter_local_notifications`, `timezone`.
- [ ] Setup tema Material 3 dan routing shell (Bottom Navigation Bar) pada Flutter.
- [ ] Verifikasi eksekusi dasar kedua project (`php artisan --version` dan `flutter test`).

---

## Phase 2 — Backend Foundation
- [ ] Pembuatan Migration Database:
  - `users`, `categories`, `subscriptions`, `transactions`, `reminders`, `personal_access_tokens`.
- [ ] Pembuatan Eloquent Models dengan relasi lengkap:
  - `User`, `Category`, `Subscription`, `Transaction`, `Reminder`.
- [ ] Implementasi Autentikasi Sanctum:
  - `AuthController` (register, login, logout, me) dengan Form Request Validation.
- [ ] Implementasi Seeder Kategori Bawaan saat pengguna mendaftar.
- [ ] Implementasi CRUD Kategori dengan Policy Authorization.
- [ ] Implementasi CRUD Transaksi dengan filter (tanggal, kategori, jenis) dan soft delete.
- [ ] Pembuatan Automated Feature Tests untuk Autentikasi, Kategori, dan Transaksi.

---

## Phase 3 — Subscription and Analytics Backend
- [ ] Implementasi CRUD Langganan Digital (`SubscriptionController`).
- [ ] Implementasi Service Bisnis: `SubscriptionService`:
  - Normalisasi kalkulasi biaya bulanan (mingguan, bulanan, kuartalan, tahunan).
  - Algoritma pemajuan tanggal jatuh tempo berikutnya (`calculateNextBillingDate`) yang tahan anomali akhir bulan dan tahun kabisat.
  - Mekanisme pembayaran atomik *"Mark as Paid"* (`paySubscription`) dengan proteksi idempotency.
- [ ] Implementasi Dashboard & Analytics Endpoints:
  - Kalkulasi total pemasukan, pengeluaran, saldo bersih, proyeksi komitmen langganan, dan tagihan mendekati tempo.
  - Agregasi data tren bulanan dan distribusi pengeluaran per kategori.
- [ ] Implementasi endpoint notifikasi/reminder.
- [ ] Pembuatan Automated Tests untuk kalkulasi tanggal, normalisasi biaya, dan pencegahan transaksi ganda.

---

## Phase 4 — Mobile UI and Integration
- [ ] Implementasi Core Layer pada Flutter:
  - Network Client (`DioClient`) dengan Request/Response Interceptor untuk Bearer Token.
  - Secure Storage Service untuk penyimpanan token.
  - App Theme, Typography, dan Spacing Tokens.
- [ ] Implementasi Autentikasi UI:
  - Splash Screen, Login Screen, Register Screen dengan GoRouter Auth Guard.
- [ ] Implementasi Dashboard UI:
  - Kartu Ringkasan Keuangan, Grafik Tren (FL Chart), Widget Tagihan Mendekati Tempo, List Transaksi Terbaru.
- [ ] Implementasi Transaction Management UI:
  - Layar Riwayat Transaksi (pengelompokan tanggal, search, filter chips).
  - Form Tambah/Ubah Transaksi (Amount input dengan format Rupiah, Date picker, Category dropdown).
- [ ] Implementasi Subscription Management UI:
  - Daftar Langganan Aktif dengan ringkasan estimasi bulanan.
  - Halaman Rincian Langganan dan Tombol *"Tandai Sudah Dibayar"*.
  - Form Pendaftaran Langganan Baru.
- [ ] Implementasi Category Management UI:
  - Daftar Kategori, Pemilihan Ikon & Warna.

---

## Phase 5 — Notifications and Polish
- [ ] Integrasi `flutter_local_notifications` dan `timezone`:
  - Inisialisasi Android Notification Channel dengan tingkat kepentingan tinggi (*High Importance*).
  - Penanganan runtime permission di Android 13+ (API 33+ / API 37).
  - Penjadwalan reminder otomatis berdasarkan H-berapa yang dipilih user.
  - Rescheduling saat data langganan diubah atau dibayar.
  - Pembatalan notifikasi saat user logout.
- [ ] Implementasi Layar Notification Center dalam aplikasi.
- [ ] Implementasi Layar Profil & Pengaturan.
- [ ] UI Polish: Loading shimmer, Error state dengan tombol coba lagi, Empty state interaktif.
- [ ] Responsive audit pada Android Emulator (Logical Resolution: 412 × 915 dp) untuk mencegah keyboard overflow.

---

## Phase 6 — Deployment and Finalization
- [ ] Konfigurasi Dockerfile / Nixpacks dan `railway.json` untuk deployment backend Laravel ke Railway.
- [ ] Konfigurasi Railway MySQL dan verifikasi migration database cloud.
- [ ] Konfigurasi environment Flutter (Dart Define untuk API URL development vs production).
- [ ] End-to-End Verification: Pengujian alur lengkap pada Android Emulator yang terhubung ke Backend.
- [ ] Build Release APK Android (`flutter build apk --release`).
- [ ] Pembuatan dokumentasi akhir, panduan demonstrasi presentasi akademik, dan update `PROGRESS.md`.
