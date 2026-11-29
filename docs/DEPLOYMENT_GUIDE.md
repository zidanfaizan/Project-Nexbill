# Panduan Deployment Production — NexBill (Railway Cloud, MySQL & Android APK)

Dokumen ini adalah panduan operasional **langkah demi langkah** untuk men-deploy backend Laravel **NexBill** beserta database **MySQL** ke **Railway**, memverifikasi HTTPS dan endpoint API production, serta melakukan kompilasi **Android Release APK**.

> [!CAUTION]
> **Kebijakan Keamanan & Biaya**:
> - Jangan pernah menyimpan file `.env`, `APP_KEY`, password database, atau keystore (`*.jks` / `key.properties`) ke dalam Git.
> - Periksa kuota/paket Railway Anda sebelum membuat layanan baru agar tidak menimbulkan biaya tidak terduga.
> - Jangan menjalankan `migrate:fresh` atau perintah destruktif pada database production.

---

## 1. Arsitektur Production

```
[Android Release APK (usesCleartextTraffic=false)]
          │
          │ HTTPS Only (TLS 1.3 via Railway Edge Proxy)
          │ Base URL: https://<domain-anda>.up.railway.app/api
          ▼
[Railway Service: nexbill-backend]
  - Builder    : Dockerfile (php:8.3-apache + OPcache + mod_rewrite)
  - Healthcheck: GET /up (HTTP 200) & GET /api/v1/health (JSON + DB check)
  - Proxy      : trustProxies('*') + URL::forceScheme('https')
          │
          │ Railway Private Network (MYSQLHOST / internal)
          ▼
[Railway Service: MySQL 8.x Managed Database]
  - Charset    : utf8mb4 / utf8mb4_unicode_ci (strict mode)
  - Idempotency: UNIQUE(subscription_id, subscription_due_date)
```

---

## 2. Checklist Kesiapan Production (Hasil Audit)

Seluruh item di bawah telah diaudit dan disiapkan secara lokal di codebase:

| Komponen | Status | Detail Implementasi |
| :--- | :---: | :--- |
| **Reverse Proxy & HTTPS** | ✅ Siap | `bootstrap/app.php` mengaktifkan `$middleware->trustProxies(at: '*')`; `AppServiceProvider` memaksa `URL::forceScheme('https')` saat `APP_ENV=production`. |
| **Route & Config Caching** | ✅ Siap | Tidak ada Closure route (`HealthController` dipakai untuk `/api/v1/health`, `Route::view` untuk `/`). Aman untuk `php artisan route:cache`. |
| **MySQL 8.x Compatibility** | ✅ Siap | Seluruh 8 migrasi memakai tipe standar (`DECIMAL(15,2)`, `utf8mb4`, `InnoDB`, composite unique `uniq_sub_cycle`). Zero fungsi SQLite-only; `GROUP BY` lolos `ONLY_FULL_GROUP_BY`. |
| **Container & Runtime** | ✅ Siap | `backend/Dockerfile` (`php:8.3-apache`), `backend/docker/start.sh`, `backend/.dockerignore`, dan `backend/railway.json` tersedia. |
| **Migration Safety Guard** | ✅ Siap | `RUN_MIGRATIONS` default `false` pada `docker/start.sh` agar migrasi production tidak berjalan otomatis tanpa persetujuan. |
| **Auth Rate Limiting** | ✅ Siap | `POST /api/v1/auth/login` & `/register` dilindungi `throttle:30,1`. |
| **CORS & Error Masking** | ✅ Siap | `config/cors.php` membaca `CORS_ALLOWED_ORIGINS`; API selalu mengembalikan JSON tanpa stack trace saat `APP_DEBUG=false`. |
| **Android HTTPS Enforcement** | ✅ Siap | `main/AndroidManifest.xml` menetapkan `android:usesCleartextTraffic="false"`; HTTP cleartext hanya diizinkan pada `debug/AndroidManifest.xml`. |
| **Flutter R8 / ProGuard** | ✅ Siap | `android/app/proguard-rules.pro` menjaga kelas `flutter_local_notifications` & `Gson` agar alarm notifikasi tidak crash pada release APK. |
| **API URL Normalization** | ✅ Siap | `AppConfig.normalizedApiBaseUrl` membuang trailing `/` dan mencegah duplikasi `/v1/v1`. |

---

## 3. Langkah Persiapan Sebelum Deployment

### Langkah 3.1 — Generate `APP_KEY` Production Baru
Jangan gunakan `APP_KEY` dari `.env` lokal. Buat kunci baru yang unik di terminal lokal:

```powershell
cd C:\TubesPL\Projects\NexBill\backend
php artisan key:generate --show
```
Salin hasilnya (format `base64:...`) untuk dimasukkan ke **Railway Variables** (JANGAN tulis ke file yang dilacak Git).

### Langkah 3.2 — Pilih Metode Deployment ke Railway
Anda memiliki 2 opsi:
- **Opsi A — Integrasi GitHub (Direkomendasikan)**: Push repositori `C:\TubesPL\Projects\NexBill` ke repositori GitHub (privat/publik), lalu hubungkan ke Railway dengan **Root Directory = `backend`**.
- **Opsi B — Railway CLI (Tanpa GitHub)**: Instal Railway CLI (`npm i -g @railway/cli`), login (`railway login`), lalu deploy langsung dari folder `backend/`.

---

## 4. Langkah Deployment Backend & MySQL di Railway

### Langkah 4.1 — Buat Project & Database MySQL di Railway
1. Login ke [https://railway.com](https://railway.com) dan klik **New Project**.
2. Pilih **Add Database → MySQL** (atau **Deploy MySQL**).
3. Tunggu hingga service **MySQL** berstatus **Online**.
4. Catat nama service MySQL (secara default bernama `MySQL`) — variabel referensi Railway akan otomatis tersedia:
   - `${{MySQL.MYSQLHOST}}`
   - `${{MySQL.MYSQLPORT}}`
   - `${{MySQL.MYSQLDATABASE}}`
   - `${{MySQL.MYSQLUSER}}`
   - `${{MySQL.MYSQLPASSWORD}}`

### Langkah 4.2 — Tambahkan Service Backend Laravel
- **Jika Opsi A (GitHub)**:
  1. Di project yang sama, klik **+ New → GitHub Repo → pilih repositori NexBill**.
  2. Buka **Settings → Source → Root Directory**, isi: `backend`.
  3. Railway akan otomatis membaca `backend/railway.json` dan membangun image dari `backend/Dockerfile`.
- **Jika Opsi B (Railway CLI)**:
  1. Jalankan di PowerShell:
     ```powershell
     cd C:\TubesPL\Projects\NexBill\backend
     railway link
     ```
  2. Hubungkan ke project & service backend yang dibuat di dashboard Railway.

### Langkah 4.3 — Generate Public Domain (HTTPS Otomatis)
1. Buka service **Backend → Settings → Networking → Public Networking**.
2. Klik **Generate Domain** untuk mendapatkan domain HTTPS gratis dari Railway, misalnya:
   `nexbill-api-production.up.railway.app`
3. Railway menyediakan sertifikat **TLS/HTTPS otomatis** (HTTP otomatis diarahkan ke HTTPS).

### Langkah 4.4 — Konfigurasi Environment Variables di Railway
Buka **Backend Service → Variables → Raw Editor** (atau tambahkan satu per satu), lalu masukkan variabel berikut:

```env
APP_NAME=NexBill
APP_ENV=production
APP_KEY=base64:<TEMPEL_APP_KEY_DARI_LANGKAH_3_1>
APP_DEBUG=false
APP_URL=https://${{RAILWAY_PUBLIC_DOMAIN}}
APP_LOCALE=id
APP_FALLBACK_LOCALE=en

LOG_CHANNEL=stderr
LOG_LEVEL=warning

DB_CONNECTION=mysql
DB_HOST=${{MySQL.MYSQLHOST}}
DB_PORT=${{MySQL.MYSQLPORT}}
DB_DATABASE=${{MySQL.MYSQLDATABASE}}
DB_USERNAME=${{MySQL.MYSQLUSER}}
DB_PASSWORD=${{MySQL.MYSQLPASSWORD}}

SESSION_DRIVER=database
CACHE_STORE=database
QUEUE_CONNECTION=sync
CORS_ALLOWED_ORIGINS=*

# Biarkan false pada deploy awal; jalankan migration secara eksplisit pada Langkah 4.5
RUN_MIGRATIONS=false
```

> [!NOTE]
> Jika nama service database Anda di Railway bukan `MySQL` (misalnya `mysql`), sesuaikan prefiks `${{MySQL.*}}` dengan nama service Anda, atau gunakan fitur autocomplete `${{` di UI Variables Railway.

### Langkah 4.5 — Menjalankan Migration MySQL Production (Setelah Persetujuan)
Setelah service backend selesai build dan berjalan (healthcheck `/up` hijau):

- **Cara 1 — Via Railway CLI (Paling Aman & Terkontrol)**:
  ```powershell
  cd C:\TubesPL\Projects\NexBill\backend
  railway run php artisan migrate --force
  railway run php artisan migrate:status
  ```
- **Cara 2 — Via Variabel Sementara `RUN_MIGRATIONS`**:
  1. Ubah variabel `RUN_MIGRATIONS=true` di Railway → Redeploy.
  2. Periksa **Deploy Logs** untuk memastikan seluruh 8 migrasi (`users`, `cache`, `jobs`, `personal_access_tokens`, `categories`, `subscriptions`, `transactions`, `reminders`) berstatus `DONE`.
  3. Kembalikan `RUN_MIGRATIONS=false` (atau biarkan `migrate --force` yang bersifat idempoten untuk tabel yang sudah ada).

> [!TIP]
> Pengguna baru yang mendaftar melalui `POST /api/v1/auth/register` akan otomatis mendapatkan **9 kategori default** melalui `AuthService`, sehingga **tidak perlu menjalankan seeder dummy** di database production.

---

## 5. Verifikasi Production API & HTTPS

Setelah deployment dan migrasi selesai, lakukan smoke test HTTPS (ganti `<DOMAIN>` dengan domain Railway Anda):

```powershell
# 1. Verifikasi Healthcheck Laravel
Invoke-RestMethod -Uri "https://<DOMAIN>/up"

# 2. Verifikasi Healthcheck API + Koneksi MySQL
Invoke-RestMethod -Uri "https://<DOMAIN>/api/v1/health"
```

Respons yang diharapkan dari `/api/v1/health`:
```json
{
  "success": true,
  "status": "ok",
  "app": "NexBill",
  "environment": "production",
  "database": "connected",
  "timestamp": "2026-11-29T16:50:00.000000Z"
}
```

Pastikan juga:
- Request ke `http://<DOMAIN>/api/v1/health` diarahkan ke HTTPS atau ditolak oleh aplikasi Android release.
- Request tidak valid (misal route salah) mengembalikan JSON `404` **tanpa stack trace PHP**.

---

## 6. Build Android Release APK dengan Production API URL

### Langkah 6.1 — (Opsional) Konfigurasi Release Signing Keystore
Secara default, `frontend/android/app/build.gradle.kts` mendukung file `frontend/android/key.properties` jika Anda ingin menandatangani APK dengan kunci rilis sendiri (jika belum ada, Gradle otomatis memakai debug signing key agar build tetap berjalan untuk instalasi langsung/pengujian):

```powershell
# Contoh membuat keystore baru (SIMPAN DI LUAR REPO GIT atau pastikan ter-gitignore)
keytool -genkey -v -keystore C:\TubesPL\Projects\NexBill\frontend\android\upload-keystore.jks `
  -keyalg RSA -keysize 2048 -validity 10000 -alias nexbill
```

Lalu buat file `frontend/android/key.properties` (sudah masuk `.gitignore`):
```properties
storePassword=<PASSWORD_KEYSTORE>
keyPassword=<PASSWORD_KEY>
keyAlias=nexbill
storeFile=../upload-keystore.jks
```

### Langkah 6.2 — Kompilasi Android Release APK
**Penting**: Gunakan URL berakhiran `/api` (**tanpa `/v1`**), karena setiap provider Flutter menambahkan `/v1/...`:

```powershell
cd C:\TubesPL\Projects\NexBill\frontend
flutter clean
flutter pub get
flutter build apk --release --dart-define=API_BASE_URL=https://<DOMAIN>/api
```

Output APK final akan dihasilkan di:
`C:\TubesPL\Projects\NexBill\frontend\build\app\outputs\flutter-apk\app-release.apk`

### Langkah 6.3 — Instalasi & End-to-End Testing pada Emulator / Perangkat Android
```powershell
& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" install -r build\app\outputs\flutter-apk\app-release.apk
```

Checklist End-to-End Testing Production:
1. **Register** akun baru via HTTPS → pastikan 9 kategori default muncul otomatis.
2. **Login & Persistensi Token** → tutup paksa aplikasi, buka kembali, pastikan tetap login (`flutter_secure_storage`).
3. **CRUD Kategori** → tambah kategori pengeluaran & pemasukan, pastikan tersimpan di MySQL Railway.
4. **CRUD Transaksi** → tambah pemasukan & pengeluaran, filter, pencarian, dan hapus.
5. **CRUD Langganan & Pembayaran** → tambah langganan baru (status awal **`Belum Dibayar`**), klik **`Bayar Tagihan`**, verifikasi status berubah **`Sudah Dibayar / Lunas`**, tanggal jatuh tempo maju, transaksi riil bertambah tanpa double counting.
6. **Dashboard Analytics** → verifikasi saldo bersih, tren 6 bulan, dan estimasi bulanan konsisten.
7. **Notifications & Profile** → ubah nama/mata uang, toggle pengingat email, uji notifikasi lokal, tandai notifikasi dibaca.
8. **Logout** → verifikasi token dicabut di server dan pengguna kembali ke halaman Login.

---

## 7. Troubleshooting Umum Railway

| Gejala | Penyebab Kemungkinan | Solusi |
| :--- | :--- | :--- |
| `500 Internal Server Error` tanpa detail | `APP_KEY` kosong atau `DB_*` salah | Cek Railway **Deploy Logs** (`LOG_CHANNEL=stderr`), pastikan `APP_KEY` valid & referensi `${{MySQL.*}}` sesuai nama service. |
| `SQLSTATE[HY000] [2002] Connection refused` | Memakai `127.0.0.1` atau service MySQL belum siap | Pastikan `DB_HOST=${{MySQL.MYSQLHOST}}` dan `DB_PORT=${{MySQL.MYSQLPORT}}` (bukan localhost). |
| `404 Not Found` di semua API dari APK | Salah format `API_BASE_URL` | Pastikan `--dart-define=API_BASE_URL=https://<DOMAIN>/api`. |
| Build gagal `exec /var/www/html/docker/start.sh: no such file` | Line ending CRLF dari Windows | Sudah dicegah di `Dockerfile` dengan `sed -i 's/\r$//' docker/start.sh`. |
| Healthcheck `/up` timeout | Apache tidak mendengar di `$PORT` | Pastikan `docker/start.sh` berjalan dan variabel `PORT` tidak di-override manual dengan angka salah. |
