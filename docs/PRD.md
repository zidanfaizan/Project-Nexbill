# Product Requirement Document (PRD) — NexBill

## 1. Executive Summary

**NexBill** adalah aplikasi personal finance management berbasis mobile (Android) yang dirancang khusus untuk memecahkan dilema pengelolaan keuangan modern: mencatat transaksi harian (pemasukan & pengeluaran) sekaligus mengontrol pengeluaran berulang dari langganan digital (digital subscription services).

Banyak individu, terutama mahasiswa dan pekerja muda, tidak menyadari akumulasi biaya langganan digital rutin (seperti AI tools, streaming video/audio, cloud storage, workspace tools) yang sering kali terabaikan dalam pencatatan pengeluaran harian konvensional. NexBill hadir sebagai solusi terpadu (*single pane of glass*) untuk mencatat transaksi harian, memantau siklus tagihan, menghitung proyeksi komitmen langganan bulanan, dan memberikan pengingat proaktif sebelum masa perpanjangan tiba.

---

## 2. Product Objectives & Target Audience

### 2.1 Objectives
1. **Financial Visibility**: Memberikan visibilitas menyeluruh atas arus kas riil dan proyeksi beban langganan digital dalam satu dashboard interaktif.
2. **Prevent Double-Counting**: Memisahkan secara ketat proyeksi komitmen langganan bulanan dari transaksi riil yang telah dibayarkan, memastikan akurasi pencatatan keuangan.
3. **Bill Discipline**: Mencegah kelalaian pembayaran atau auto-renewal yang tidak disengaja melalui sistem pengingat lokal terintegrasi (*local notifications*).
4. **Academic Excellence**: Mengimplementasikan standar rekayasa perangkat lunak tingkat lanjut (*Clean Architecture*, OOP, Riverpod, Eloquent, Automated Testing) yang teruji secara akademis untuk mata kuliah Pemrograman Lanjut.

### 2.2 Target Users
- **Mahasiswa & Pelajar**: Mengelola uang saku, biaya kuliah, dan langganan hiburan/studi (Spotify Student, YouTube Premium, ChatGPT Plus).
- **Early-Career Professionals & Freelancers**: Mengelola pengeluaran harian dan tool produktivitas (GitHub Copilot, Midjourney, Google One, Notion).
- **Pengguna Aktif Layanan Digital**: Siapapun yang memiliki $\ge 2$ langganan digital aktif dan ingin menghindari tagihan siluman (*unnoticed recurring charges*).

---

## 3. Scope & Boundaries

### 3.1 In-Scope (MVP)
- **Autentikasi**: Registrasi, Login, Persistent Session (Sanctum + Flutter Secure Storage), Logout, Profil Pengguna.
- **Manajemen Kategori**: Kategori Pemasukan & Pengeluaran, kustomisasi ikon & warna, perlindungan data historis saat kategori diarsipkan/dihapus.
- **Pencatatan Transaksi Harian**: CRUD transaksi, tipe income/expense, nominal akurat (DECIMAL), tanggal, metode pembayaran, catatan, filter & pencarian multi-kriteria.
- **Pengelolaan Langganan Digital**: CRUD langganan, siklus mingguan/bulanan/kuartalan/tahunan, normalisasi biaya ke estimasi bulanan, pelacakan tanggal tagihan berikutnya.
- **Eksekusi Pembayaran Langganan ("Mark as Paid")**: Transaksi database atomik yang mengonversi tagihan menjadi riwayat pengeluaran riil, memajukan siklus tagihan berikutnya secara otomatis (menangani kasus akhir bulan & tahun kabisat), dan mencegah pencatatan ganda (*idempotency*).
- **Financial Dashboard & Visual Analytics**: Ringkasan saldo, pemasukan, pengeluaran, proyeksi langganan aktif, tren visual (FL Chart), dan transaksi terbaru.
- **Sistem Pengingat (Local Notifications)**: Pengingat jatuh tempo H-0, H-1, H-3, H-7, atau kustom menggunakan timezone lokal (Asia/Jakarta).

### 3.2 Out-of-Scope (Non-Goals for Current Academic Scope)
- OCR struk/bukti transfer berbasis kamera.
- Integrasi Open Banking API atau agregator bank/fintech pihak ketiga.
- Eksekusi pembayaran otomatis / direct debit ke penyedia layanan pihak ketiga.
- Pelacakan investasi, saham, reksadana, atau crypto.
- Fitur kolaborasi akun sosial / multi-user shared wallet.
- Admin portal web terpisah.
- Sinkronisasi offline peer-to-peer yang kompleks.

---

## 4. User Personas & Core User Journeys

### 4.1 Persona: Danang (Mahasiswa Teknik Komputer, 21 Tahun)
- **Kondisi**: Mendapat uang bulanan dari orang tua dan penghasilan sampingan dari proyek freelance. Berlangganan Spotify, GitHub Copilot, dan ChatGPT Plus.
- **Pain Point**: Sering lupa membatalkan free-trial atau terkejut saldo rekening tiba-tiba terpotong langganan tahunan. Sering mencatat pengeluaran di catatan HP namun tidak terstruktur.
- **Goal**: Ingin tahu berapa sisa uang amannya setelah dipotong komitmen langganan tetap bulan ini.

### 4.2 Core User Journey
1. **Onboarding & Auth**: Pengguna mengunduh aplikasi, mendaftar akun baru, dan langsung mendapatkan satu set kategori default finansial.
2. **Setup Langganan**: Pengguna mendaftarkan langganan aktifnya (misal: ChatGPT Plus Rp 330.000/bulan jatuh tempo tiap tanggal 15).
3. **Routine Logging**: Pengguna mencatat pengeluaran makan siang Rp 25.000 dan pemasukan freelance Rp 750.000.
4. **Proactive Reminder**: Pada tanggal 12 (H-3), NexBill membunyikan notifikasi lokal: *"NexBill — Langganan ChatGPT Plus Anda akan jatuh tempo dalam 3 hari."*
5. **Execution & Advancement**: Pada tanggal 15, pengguna membayar langganan, membuka NexBill, dan mengetuk *"Tandai Sudah Dibayar"*. Sistem secara instan mencatat transaksi pengeluaran Rp 330.000 dan memperbarui tanggal jatuh tempo berikutnya ke 15 bulan depan tanpa input manual ulang.

---

## 5. Feature Requirements & Acceptance Criteria

### 5.1 Authentication & Authorization
- **FR-AUTH-01**: Password wajib di-hash menggunakan algoritma Bcrypt (Laravel default).
- **FR-AUTH-02**: Token autentikasi berbasis Sanctum disimpan dalam Flutter Secure Storage (enkripsi Keystore di Android).
- **FR-AUTH-03**: Backend menolak akses tanpa token valid (HTTP 401 Unauthorized).
- **FR-AUTH-04**: Tenant Isolation: Seluruh query database diwajibkan menyaring `user_id = auth()->id()`. Pengguna dilarang keras mengakses atau memodifikasi data milik pengguna lain (HTTP 403 Forbidden).

### 5.2 Category Management
- **FR-CAT-01**: Akun baru secara otomatis memiliki kategori default terpopuler (*Makanan & Minuman, Transportasi, Belanja, Pendidikan, Hiburan, Langganan Digital, Gaji, dll.*).
- **FR-CAT-02**: Pengguna dapat membuat kategori khusus dengan memilih ikon dan kode warna hex.
- **FR-CAT-03**: Soft delete diterapkan pada kategori. Transaksi masa lalu yang terikat pada kategori yang dihapus tetap utuh dan dapat diakses.

### 5.3 Transaction Management
- **FR-TX-01**: Mendukung pencatatan nominal dengan tipe `DECIMAL(15, 2)` guna mencegah kehilangan presisi desimal matematika.
- **FR-TX-02**: Setiap transaksi wajib memiliki relasi kategori, jenis (`income` atau `expense`), nominal, dan tanggal transaksi.
- **FR-TX-03**: Fitur filter transaksi mendukung pencarian kata kunci, rentang tanggal, jenis transaksi, dan filter per kategori.

### 5.4 Subscription Management & Normalization
- **FR-SUB-01**: Siklus tagihan mendukung: `weekly`, `monthly`, `quarterly`, dan `yearly`.
- **FR-SUB-02**: Perhitungan estimasi biaya langganan bulanan (*Normalized Monthly Cost*) dilakukan dengan rumus:
  $$\text{Cost}_{\text{weekly}} \times \frac{52}{12} \quad | \quad \text{Cost}_{\text{monthly}} \times 1 \quad | \quad \frac{\text{Cost}_{\text{quarterly}}}{3} \quad | \quad \frac{\text{Cost}_{\text{yearly}}}{12}$$
- **FR-SUB-03**: Fitur *"Tandai Sudah Dibayar"* mengeksekusi operasi transaksi atomik:
  1. Validasi kepemilikan langganan oleh pengguna login.
  2. Pengecekan idempotency untuk mencegah pencatatan pengeluaran ganda pada siklus jatuh tempo yang sama.
  3. Pembuatan transaksi pengeluaran baru bertaut `subscription_id` dan `subscription_due_date`.
  4. Perhitungan tanggal jatuh tempo berikutnya dengan algoritma penanganan akhir bulan (`Carbon::addMonthNoOverflow()` / penanganan hari kabisat).
  5. Penjadwalan ulang pengingat lokal di perangkat.

### 5.5 Notification System
- **FR-NOTIF-01**: Notifikasi dijadwalkan secara lokal di perangkat Android melalui `flutter_local_notifications` dengan zona waktu `Asia/Jakarta`.
- **FR-NOTIF-02**: Notifikasi otomatis dibatalkan/dijadwalkan ulang saat langganan diubah, dihentikan (*paused/cancelled*), atau saat pengguna logout.

---

## 6. Success Metrics & Academic Evaluation Criteria
1. **Correctness**: Zero double-counting, zero missing balances, 100% data isolation antar pengguna.
2. **Code Maintainability**: Arsitektur modular berorientasi objek (*Separation of Concerns*), pemenuhan prinsip SOLID, zero code bloat di UI widgets.
3. **Reliability**: Test suite coverage komprehensif pada business logic kritis (kalkulasi tanggal, idempotency pembayaran, normalisasi biaya).
