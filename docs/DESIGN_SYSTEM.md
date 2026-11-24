# Mobile UI/UX Design System — NexBill

## 1. Visual Philosophy & Principles

NexBill dirancang dengan filosofi **"Clarity, Efficiency, and Modern Restraint"**. Mengacu pada aplikasi fintech terkemuka seperti *Money Lover* dan *Wallet by BudgetBakers*, antarmuka NexBill mengutamakan keterbacaan data numerik, hierarki visual yang intuitif, serta kemudahan navigasi satu tangan (*thumb zone accessibility*).

### Anti AI-Slop Rules (Prinsip Ketat)
1. **Tidak Ada Gradien Berlebihan**: Menghindari latar belakang gradien warna-warni yang mengaburkan teks.
2. **Bukan Card-in-Card**: Menghindari tumpukan card berlebih yang membuang ruang layar.
3. **Typography yang Terukur**: Menggunakan ukuran font proporsional, tidak menggunakan ukuran raksasa yang menyebabkan teks terpotong (*text truncation*).
4. **Ikonografi Konsisten**: Menggunakan Material 3 Icons resmi, bukan emoji acak sebagai elemen antarmuka.
5. **No Glassmorphism Abuse**: Menggunakan latar *clean solid surface* dengan kontras tinggi demi kenyamanan mata pengguna.

---

## 2. Color Palette & Semantics

Sistem warna dibangun di atas palet netral modern dengan penekanan warna semantik finansial yang tegas:

| Semantic Token | Hex Code | Tinjauan Penggunaan |
| :--- | :--- | :--- |
| **Primary** | `#2563EB` | Warna brand utama, tombol aksi primer (*CTA*), active tab icon. |
| **Primary Dark** | `#1D4ED8` | State hover/pressed pada tombol primer, header accents. |
| **Background** | `#F8FAFC` | Latar belakang canvas aplikasi (Slate 50), nyaman di mata. |
| **Surface** | `#FFFFFF` | Latar kartu informasi, modal bottom sheet, form inputs. |
| **Primary Text** | `#0F172A` | Teks judul, label utama, angka nominal (Slate 900). |
| **Secondary Text** | `#64748B` | Teks keterangan pendukung, tanggal, subtitle (Slate 500). |
| **Border / Divider**| `#E2E8F0` | Garis batas komponen tipis yang rapi (Slate 200). |
| **Income (Green)** | `#16A34A` | Penanda transaksi kas masuk, grafik profit, badge aktif. |
| **Expense (Red)** | `#DC2626` | Penanda transaksi kas keluar, pengeluaran, badge dibatalkan. |
| **Warning (Amber)** | `#D97706` | Penanda langganan mendekati jatuh tempo (H-3 atau H-1). |

---

## 3. Typography System

Menggunakan font keluarga Sans-Serif bersih (*Plus Jakarta Sans* / *Inter* dengan fallback sistem):

- **Display**: 28sp / Bold (Total Saldo Utama di Dashboard).
- **Heading 1**: 22sp / Semi-Bold (Header Layar & Modal Sheet).
- **Heading 2**: 18sp / Semi-Bold (Sub-judul Seksi / Kategori).
- **Body Large**: 16sp / Medium (Label Transaksi & Nominal List Tile).
- **Body Medium**: 14sp / Regular (Input field text, catatan, deskripsi).
- **Caption**: 12sp / Regular (Timestamp, metadata, status chip).

---

## 4. Spacing, Elevation, & Border Radius

### 4.1 Spacing Scale
- `xs`: 4dp
- `sm`: 8dp
- `md`: 16dp (Default horizontal screen margin)
- `lg`: 24dp
- `xl`: 32dp

### 4.2 Border Radius
- `Button & Input`: 10dp (Modern, tidak terlalu melengkung/stadium).
- `Card & Container`: 14dp.
- `Bottom Sheet`: 20dp (Hanya pada sudut atas).

### 4.3 Elevation
- `Level 0`: Latar belakang datar.
- `Level 1`: Elevation halus (1-2dp dengan ambient shadow lembut) pada card informasi.
- `Level 2`: Modal bottom sheet dan floating action button (4dp).

---

## 5. Navigation Structure & Core Screen Flow

### 5.1 Bottom Navigation Bar
Menyediakan 4 tab utama dengan Floating Action Button tengah:
1. **Beranda**: Ringkasan finansial, grafik tren, tagihan terdekat, transaksi terbaru.
2. **Transaksi**: Riwayat lengkap arus kas dengan tab filter (Semua, Masuk, Keluar) dan pencarian.
3. **[+] Floating Button**: Akses cepat pencatatan transaksi masuk atau keluar.
4. **Langganan**: Manajemen layanan aktif, estimasi bulanan, tombol "Tandai Sudah Dibayar".
5. **Profil**: Pengaturan akun, manajemen kategori, preferensi pengingat, dan logout.

### 5.2 Screen Matrix
- **Splash Screen**: Pemeriksaan persistent token dan sinkronisasi session.
- **Login & Register Screen**: Input kredensial dengan validasi visual instan.
- **Dashboard Screen**: Status keuangan real-time.
- **Add/Edit Transaction Screen**: Bottom sheet atau form halaman penuh dengan date picker & category picker.
- **Category Management Screen**: List kategori dengan opsi tambah kustom (color & icon picker).
- **Subscription List & Detail Screen**: Rincian tagihan, kalkulator siklus, riwayat pembayaran per layanan.
- **Notification Center Screen**: Daftar pengingat tagihan aktif dan historis.
