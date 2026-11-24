# NexBill — Aplikasi Pencatatan Keuangan dan Pengelolaan Langganan Digital

Aplikasi mobile Android personal finance management cerdas yang menggabungkan pencatatan arus kas harian (pemasukan & pengeluaran) dengan manajemen layanan langganan digital berulang (*digital subscriptions*) terintegrasi.

Dikembangkan sebagai pemenuhan tugas besar mata kuliah **Pemrograman Lanjut** (S1 Teknik Komputer).

---

## Fitur Utama

- **Financial Overview Dashboard**: Menampilkan total pemasukan, pengeluaran, saldo bersih, komitmen biaya langganan bulanan terproyeksi, dan grafik visual tren pengeluaran.
- **Manajemen Arus Kas (Transactions)**: Pencatatan pemasukan dan pengeluaran harian dengan kategori, nominal akurat (desimal), metode pembayaran, dan filter riwayat.
- **Kategori Finansial Kustom**: Kategori bawaan otomatis serta kebebasan membuat kategori personal dengan pilihan ikon dan warna.
- **Pengelolaan Langganan Digital**: Melacak tanggal jatuh tempo, siklus penagihan (mingguan, bulanan, kuartalan, tahunan), estimasi pengeluaran bulanan ternormalisasi, dan status langganan.
- **Tandai Sudah Dibayar (One-Click Payment)**: Memajukan tanggal jatuh tempo secara otomatis, mencatat pengeluaran riil tanpa risiko duplikasi (*idempotency*), dan memperbarui pengingat.
- **Sistem Pengingat Lokal (Local Notifications)**: Pengingat proaktif sebelum jatuh tempo tagihan menggunakan notifikasi native Android dengan zona waktu lokal.

---

## Arsitektur & Teknologi

### Mobile Client (Android)
- **Framework**: Flutter 3.50.1 / Dart 3.14.0
- **State Management**: Flutter Riverpod
- **Routing**: GoRouter
- **HTTP Client**: Dio (dengan Request Interceptor & Bearer Auth)
- **Local Storage**: Flutter Secure Storage (KeyStore terenkripsi)
- **Visualisasi Data**: FL Chart
- **Notifikasi**: Flutter Local Notifications & Timezone

### Backend API
- **Framework**: Laravel 11 / PHP 8.3.35
- **Autentikasi**: Laravel Sanctum (Token-based)
- **Arsitektur**: Controller -> Form Request -> Service Layer -> Eloquent ORM
- **Database**: SQLite (Local Development) & MySQL (Railway Production)

---

## Struktur Repositori

```
NexBill/
├── docs/                     # Dokumentasi arsitektur, PRD, dan spesifikasi API
│   ├── PRD.md
│   ├── TECH_STACK.md
│   ├── DATABASE_SCHEMA.md
│   ├── API_SPECIFICATION.md
│   ├── DESIGN_SYSTEM.md
│   ├── IMPLEMENTATION_PLAN.md
│   ├── TESTING_PLAN.md
│   ├── DEPLOYMENT_GUIDE.md
│   ├── PROGRESS.md
│   └── references/           # Folder referensi dokumen/PDF
├── backend/                  # Laravel REST API Project
├── frontend/                 # Flutter Android Project
├── AGENTS.md                 # Konvensi dan aturan arsitektur untuk pengembangan
└── README.md                 # Petunjuk instalasi dan instruksi operasional
```

---

## Petunjuk Menjalankan Project

### 1. Menjalankan Backend (Laravel)
```powershell
cd C:\TubesPL\Projects\NexBill\backend
composer install
copy .env.example .env
php artisan key:generate
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

### 2. Menjalankan Frontend (Flutter di Android Emulator)
Pastikan Android Emulator API 37 sudah berjalan:
```powershell
cd C:\TubesPL\Projects\NexBill\frontend
flutter pub get
flutter run
```

---

## Lisensi & Hak Cipta
Dikembangkan untuk kepentingan akademik Tugas Besar Pemrograman Lanjut. Seluruh hak cipta dilindungi.
