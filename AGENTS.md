# Agent Rules & Architectural Guidelines — NexBill

Dokumen ini merupakan pedoman baku (*Standard Operating Procedures*) yang mengikat seluruh agen AI dan pengembang dalam memelihara dan memperluas codebase NexBill.

---

## 1. Core Principles & Philosophy
1. **End-to-End Functionality**: Dilarang membuat mockup UI statis dengan data palsu (*hardcoded dummy*). Setiap widget dan form harus terhubung secara nyata ke backend API dan database.
2. **Academic Software Engineering Standards**: Setiap kode harus mencerminkan prinsip Pemrograman Lanjut: *Object-Oriented Programming (OOP)*, *Encapsulation*, *Separation of Concerns (SoC)*, *Single Responsibility Principle (SRP)*, dan *Defensive Programming*.
3. **No Slop Design**: Patuhi aturan desain anti-slop pada `docs/DESIGN_SYSTEM.md`. Tidak menggunakan gradien warna-warni, tidak menggunakan rounded-corner raksasa pada semua komponen, dan tidak menggunakan emoji sebagai ikon UI utama.

---

## 2. Coding Conventions & Stack Boundaries

### 2.1 Backend (Laravel & PHP)
- **Framework & Language**: PHP 8.3 + Laravel 11.
- **Controller Purity**: Controller hanya bertugas menerima request, memanggil validasi FormRequest, memanggil Service Layer, dan mengembalikan JSON API Resource.
- **Service Layer**: Logika kalkulasi keuangan, normalisasi siklus langganan, dan transaksi pembayaran wajib berada di folder `app/Services/`.
- **Tenant Isolation**: Setiap query wajib menyertakan filter `$user->id`. Dilarang mengandalkan `user_id` dari payload input request frontend.
- **Monetary Types**: Nilai uang selalu disimpan dengan tipe `DECIMAL(15, 2)` pada database dan di-cast sebagai string numerik / float berpresisi tinggi di level aplikasi.

### 2.2 Mobile Frontend (Flutter & Dart)
- **Framework & Language**: Flutter 3.50.1 + Dart 3.14.0.
- **State Management**: Gunakan Flutter Riverpod exclusively. Dilarang mencampur dengan Bloc, GetX, atau Provider lama.
- **Routing**: Gunakan GoRouter dengan konfigurasi declarative guard untuk autentikasi.
- **Network Layer**: Gunakan Dio dengan instance singleton yang telah dipasangi Request/Response Interceptor untuk Bearer Token dan 401 Unauthorized handling.
- **Secure Storage**: Token autentikasi wajib disimpan di `flutter_secure_storage`. Dilarang menyimpan token di SharedPreferences biasa.
- **Structure**: Terapkan arsitektur *Feature-First Modular*:
  ```
  lib/
  ├── core/
  │   ├── config/
  │   ├── network/
  │   ├── theme/
  │   ├── utils/
  │   └── widgets/
  └── features/
      ├── auth/
      ├── dashboard/
      ├── transactions/
      ├── categories/
      ├── subscriptions/
      ├── notifications/
      └── profile/
  ```

---

## 3. Security Guidelines
- Jangan pernah menyimpan password dalam bentuk plaintext. Selalu gunakan Bcrypt via `Hash::make()`.
- Jangan pernah memasukkan file `.env`, API secret, token, atau kredensial database ke dalam Git.
- Jangan mengembalikan informasi sistem sensitif (*stack trace*) pada response API mode production.

---

## 4. Workflow & Checkpoints
- Lakukan eksekusi secara berurutan sesuai fase (`Phase 1` s.d. `Phase 6`).
- Jalankan test setelah setiap modifikasi modul backend (`php artisan test`) dan frontend (`flutter test`).
- Setiap kali menyelesaikan sebuah fase, catat di `docs/PROGRESS.md` dan berhenti pada checkpoint untuk meminta konfirmasi pengguna sebelum melanjutkan.
