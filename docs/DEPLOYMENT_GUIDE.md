# Deployment Guide — NexBill (Railway & Android)

Panduan ini mendokumentasikan prosedur deployment backend Laravel ke Railway Cloud dan kompilasi build release Android APK.

---

## 1. Production Architecture Overview

```
[Android Device / Emulator]
         │
         │ HTTPS Requests (TLS 1.3)
         ▼
[Railway Cloud - Laravel API Container]
         │
         │ Internal Private Network (Encrypted)
         ▼
[Railway Cloud - Managed MySQL Database]
```

---

## 2. Backend Deployment on Railway

### 2.1 Prerequisites
1. Akun Railway aktif.
2. CLI Railway terpasang atau terkoneksi dengan repositori GitHub.

### 2.2 Konfigurasi Environment Variables di Railway
Pastikan variabel lingkungan berikut terpasang di dashboard Railway:

```env
APP_NAME=NexBill
APP_ENV=production
APP_KEY=base64:GENERATE_VIA_ARTISAN_KEY_GENERATE
APP_DEBUG=false
APP_URL=https://${{RAILWAY_PUBLIC_DOMAIN}}

DB_CONNECTION=mysql
DB_HOST=${{MYSQL_HOST}}
DB_PORT=${{MYSQL_PORT}}
DB_DATABASE=${{MYSQL_DATABASE}}
DB_USERNAME=${{MYSQL_USER}}
DB_PASSWORD=${{MYSQL_PASSWORD}}

SESSION_DRIVER=database
QUEUE_CONNECTION=sync
CACHE_STORE=database
```

### 2.3 Konfigurasi Build & Run (`Procfile` / `railway.json`)
Untuk menjalankan Laravel di container Railway, sediakan file `Procfile` di root direktori backend:
```procfile
web: php artisan migrate --force && php artisan config:cache && php artisan route:cache && php artisan view:cache && php artisan serve --host=0.0.0.0 --port=$PORT
```

---

## 3. Flutter Production Build Configuration

### 3.1 Environment-Based API Configuration
Gunakan compile-time environment variable (*Dart Define*) agar source code tidak memuat URL secara hardcoded:

```dart
class AppConfig {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:8000/api/v1', // Fallback for local emulator
  );
}
```

### 3.2 Command Build Release APK
Untuk membangun file APK siap pasang (*standalone APK*):
```powershell
flutter build apk --release --dart-define=API_BASE_URL="https://your-nexbill-api.up.railway.app/api/v1"
```
File APK biner akan dihasilkan di:
`frontend/build/app/outputs/flutter-apk/app-release.apk`

---

## 4. Keamanan & Kebijakan Rilis
- **Zero Secrets in Git**: File `.env` tidak boleh di-commit. Gunakan `.env.example`.
- **HTTPS Mandat**: Pada mode release, Flutter hanya diizinkan berkomunikasi melalui protokol HTTPS aman. Cleartext HTTP hanya diaktifkan secara selektif pada manifest `debug/AndroidManifest.xml` untuk kebutuhan emulator.
