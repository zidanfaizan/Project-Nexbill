# REST API Specification — NexBill

Versi API: `v1`  
Base URL (Local Android Emulator): `http://10.0.2.2:8000/api/v1`  
Base URL (Production Railway): `https://<railway-app-domain>.up.railway.app/api/v1`  
Format Payload: `application/json`  
Authentication: HTTP Bearer Token (`Authorization: Bearer <sanctum_token>`)

---

## 1. Global Response Structure

### 1.1 Success Response Standard
```json
{
  "success": true,
  "message": "Operasi berhasil dilakukan.",
  "data": { ... }
}
```

### 1.2 Error Response Standard
```json
{
  "success": false,
  "message": "Deskripsi kesalahan umum.",
  "errors": {
    "field_name": [
      "Pesan validasi spesifik."
    ]
  }
}
```

---

## 2. Authentication Endpoints

### 2.1 Register
- **Endpoint**: `POST /api/v1/auth/register`
- **Auth**: None
- **Request Body**:
  ```json
  {
    "name": "Danang Wijaya",
    "email": "danang@example.com",
    "password": "Password123!",
    "password_confirmation": "Password123!"
  }
  ```
- **Response (201 Created)**:
  ```json
  {
    "success": true,
    "message": "Pendaftaran berhasil.",
    "data": {
      "user": {
        "id": 1,
        "name": "Danang Wijaya",
        "email": "danang@example.com",
        "currency": "IDR"
      },
      "token": "1|sanctum_personal_access_token_string..."
    }
  }
  ```

### 2.2 Login
- **Endpoint**: `POST /api/v1/auth/login`
- **Auth**: None
- **Request Body**:
  ```json
  {
    "email": "danang@example.com",
    "password": "Password123!"
  }
  ```
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Login berhasil.",
    "data": {
      "user": { "id": 1, "name": "Danang Wijaya", "email": "danang@example.com", "currency": "IDR" },
      "token": "2|sanctum_personal_access_token_string..."
    }
  }
  ```

### 2.3 Logout
- **Endpoint**: `POST /api/v1/auth/logout`
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "message": "Logout berhasil. Token telah dicabut."
  }
  ```

### 2.4 Get Current User Profile
- **Endpoint**: `GET /api/v1/auth/me`
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "id": 1,
      "name": "Danang Wijaya",
      "email": "danang@example.com",
      "currency": "IDR",
      "email_reminder_enabled": false
    }
  }
  ```

---

## 3. Dashboard & Analytics Endpoints

### 3.1 Financial Summary
- **Endpoint**: `GET /api/v1/dashboard?month=11&year=2026`
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": {
      "period": { "month": 11, "year": 2026 },
      "total_income": 4500000.00,
      "total_expense": 2150000.00,
      "net_balance": 2350000.00,
      "active_subscriptions_count": 4,
      "estimated_monthly_subscription_cost": 345000.00,
      "upcoming_subscriptions": [
        {
          "id": 2,
          "name": "Spotify Premium",
          "cost": 54990.00,
          "billing_cycle": "monthly",
          "next_billing_date": "2026-11-28",
          "days_remaining": 4
        }
      ],
      "recent_transactions": [ ... ]
    }
  }
  ```

### 3.2 Expense Trend Chart
- **Endpoint**: `GET /api/v1/analytics/expenses?period=last_6_months`
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": [
      { "month": "2026-06", "label": "Jun", "income": 4000000.00, "expense": 1800000.00 },
      { "month": "2026-07", "label": "Jul", "income": 4200000.00, "expense": 1950000.00 },
      { "month": "2026-08", "label": "Agu", "income": 4500000.00, "expense": 2300000.00 },
      { "month": "2026-09", "label": "Sep", "income": 4500000.00, "expense": 2100000.00 },
      { "month": "2026-10", "label": "Okt", "income": 5000000.00, "expense": 2600000.00 },
      { "month": "2026-11", "label": "Nov", "income": 4500000.00, "expense": 2150000.00 }
    ]
  }
  ```

### 3.3 Category Spending Distribution
- **Endpoint**: `GET /api/v1/analytics/categories?month=11&year=2026`
- **Auth**: Bearer Token
- **Response (200 OK)**:
  ```json
  {
    "success": true,
    "data": [
      { "category_id": 1, "name": "Makanan & Minuman", "color": "#F59E0B", "total": 950000.00, "percentage": 44.18 },
      { "category_id": 6, "name": "Langganan Digital", "color": "#2563EB", "total": 345000.00, "percentage": 16.05 },
      { "category_id": 2, "name": "Transportasi", "color": "#10B981", "total": 450000.00, "percentage": 20.93 },
      { "category_id": 5, "name": "Lainnya", "color": "#64748B", "total": 405000.00, "percentage": 18.84 }
    ]
  }
  ```

---

## 4. Categories Endpoints

- `GET /api/v1/categories`: Mendapatkan daftar kategori milik user (support query param `?type=income|expense`).
- `POST /api/v1/categories`: Menambahkan kategori kustom (`name`, `type`, `icon`, `color`).
- `GET /api/v1/categories/{id}`: Detail kategori.
- `PUT /api/v1/categories/{id}`: Mengubah nama, ikon, atau warna kategori.
- `DELETE /api/v1/categories/{id}`: Soft delete kategori.

---

## 5. Transactions Endpoints

- `GET /api/v1/transactions`: Menampilkan riwayat transaksi (mendukung query filter `search`, `type`, `category_id`, `start_date`, `end_date`, `page`).
- `POST /api/v1/transactions`: Mencatat transaksi manual baru.
  - Payload: `{ "category_id": 1, "amount": 25000, "type": "expense", "description": "Makan Siang", "transaction_date": "2026-11-24", "payment_method": "Cash", "notes": "Ayam Geprek" }`
- `GET /api/v1/transactions/{id}`: Detail transaksi.
- `PUT /api/v1/transactions/{id}`: Update data transaksi.
- `DELETE /api/v1/transactions/{id}`: Soft delete transaksi.

---

## 6. Subscriptions Endpoints

- `GET /api/v1/subscriptions`: Daftar langganan aktif, paused, dan cancelled.
- `POST /api/v1/subscriptions`: Mendaftarkan langganan baru.
  - Payload: `{ "category_id": 6, "name": "ChatGPT Plus", "cost": 330000, "billing_cycle": "monthly", "start_date": "2026-10-15", "next_billing_date": "2026-11-15", "reminder_days_before": 3, "auto_renew": true, "notes": "Langganan riset skripsi" }`
- `GET /api/v1/subscriptions/{id}`: Detail komprehensif langganan beserta riwayat pembayarannya.
- `PUT /api/v1/subscriptions/{id}`: Perbarui rincian biaya, siklus, atau tanggal jatuh tempo.
- `DELETE /api/v1/subscriptions/{id}`: Hapus/batalkan langganan.
- `POST /api/v1/subscriptions/{id}/pay`: **Operasi Kritis** — Tandai sudah dibayar.
  - Request Body: `{ "payment_date": "2026-11-24", "payment_method": "BCA Transfer", "notes": "Pembayaran siklus November" }`
  - Efek: Menghasilkan transaksi pengeluaran baru, memajukan `next_billing_date`, dan memperbarui status reminder.
- `GET /api/v1/subscriptions/{id}/payments`: Mendapatkan daftar transaksi riil yang terafiliasi dengan langganan ini.

---

## 7. Notifications Endpoints

- `GET /api/v1/notifications`: Mengambil daftar pengingat yang tersimpan/jatuh tempo.
- `PATCH /api/v1/notifications/{id}/read`: Menandai notifikasi telah dibaca oleh pengguna.

---

## 8. Profile Endpoints

- `GET /api/v1/profile`: Detail profil akun.
- `PUT /api/v1/profile`: Perbarui nama, mata uang default, atau preferensi reminder.
