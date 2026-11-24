# Testing & Quality Assurance Plan — NexBill

## 1. Testing Philosophy
Kualitas perangkat lunak NexBill divalidasi melalui strategi pengujian berlapis (*testing pyramid*):
1. **Unit Testing**: Menguji algoritma kalkulasi moneter, normalisasi biaya, dan fungsi utilitas secara terisolasi.
2. **Integration / Feature Testing**: Menguji endpoint REST API Laravel, otorisasi per-user, validasi request, dan integritas transaksi database.
3. **Flutter Widget & Flow Testing**: Memvalidasi rendering antarmuka, state management Riverpod, input form, dan routing guard.
4. **End-to-End System Testing**: Menjalankan aplikasi mobile secara langsung di Android Emulator dan memverifikasi komunikasi jaringan riil dengan backend.

---

## 2. Backend Automated Test Suite (Laravel / PHPUnit)

### 2.1 Authentication & Security Tests (`tests/Feature/AuthTest.php`)
- `test_user_can_register_with_valid_data`: Pengguna berhasil mendaftar, menerima token Sanctum, dan mendapatkan kategori default otomatis.
- `test_user_cannot_register_with_duplicate_email`: Menolak pendaftaran dengan email yang telah terdaftar (HTTP 422).
- `test_user_can_login_with_correct_credentials`: Login berhasil dan mengembalikan token yang valid.
- `test_user_cannot_login_with_incorrect_password`: Login gagal jika password salah (HTTP 401).
- `test_unauthenticated_user_cannot_access_protected_routes`: Endpoint privat menolak request tanpa Bearer Token.

### 2.2 Category & Tenant Isolation Tests (`tests/Feature/CategoryTest.php`)
- `test_user_can_list_only_own_categories`: Pengguna A hanya dapat melihat kategori miliknya sendiri.
- `test_user_cannot_modify_or_delete_other_user_category`: Percobaan manipulasi kategori milik pengguna lain menghasilkan HTTP 403 Forbidden.
- `test_soft_deleted_category_does_not_break_existing_transactions`: Transaksi masa lalu tetap valid setelah kategori di-soft-delete.

### 2.3 Transaction Management Tests (`tests/Feature/TransactionTest.php`)
- `test_user_can_create_income_and_expense_transactions`: Transaksi tersimpan dengan presisi desimal tepat.
- `test_transaction_filtering_by_date_and_category`: Query filter menghasilkan data yang sesuai dengan kriteria.

### 2.4 Subscription & Payment Logic Tests (`tests/Feature/SubscriptionTest.php`)
- `test_subscription_monthly_cost_normalization`: Menguji kebenaran rumus normalisasi siklus mingguan, bulanan, kuartalan, dan tahunan.
- `test_mark_as_paid_creates_transaction_and_advances_due_date`: Fitur bayar menghasilkan pengeluaran baru dan memajukan jatuh tempo.
- `test_mark_as_paid_prevents_duplicate_payment`: Percobaan membayar siklus yang sama dua kali ditolak oleh constraint database.
- `test_billing_date_calculation_for_month_end_and_leap_year`: Pengujian tanggal transisi 31 Januari ke 28/29 Februari dan 29 Februari ke 1 Maret.

---

## 3. Frontend Automated Test Suite (Flutter Test)

### 3.1 Unit & Formatting Tests (`test/unit/formatters_test.dart`)
- Validasi format mata uang Rupiah: angka 1500000 diformat menjadi `"Rp 1.500.000"`.
- Validasi parser tanggal dan penanganan zona waktu lokal.

### 3.2 State Management & Provider Tests (`test/unit/auth_provider_test.dart`)
- Simulasi alur login dan pembaruan state autentikasi dari *unauthenticated* ke *authenticated*.
- Pengujian penyimpanan dan penghapusan token pada Secure Storage mock.

### 3.3 Widget & Navigation Tests (`test/widget/dashboard_screen_test.dart`)
- Memvalidasi tampilan saldo, ringkasan pengeluaran, dan penanganan empty state saat data kosong.
- Memvalidasi bahwa tombol navigasi tab berpindah ke layar yang tepat tanpa error.

---

## 4. Manual Verification & Android Emulator Checklist

- **Perangkat Target**: Medium Phone, Android 17 API 37 (x86_64), Resolusi: 412 × 915 dp.
- **Konektivitas**: URL `http://10.0.2.2:8000/api/v1` dapat diakses dari dalam emulator.
- **UI Responsiveness**: Tidak terjadi overflow kuning-hitam saat virtual keyboard Android muncul pada layar form input.
- **Notifikasi**: Banner notifikasi pengingat muncul di status bar emulator saat waktu pengingat terpicu.
