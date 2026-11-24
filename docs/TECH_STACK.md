# Technology Stack Specification — NexBill

Dokumen ini mendefinisikan seluruh komponen teknologi, pustaka (*libraries*), dependensi, serta alasan arsitektural di balik pemilihan teknologi pada ekosistem NexBill.

---

## 1. High-Level Architecture Overview

```
+-------------------------------------------------------------------+
|                        Android Client                             |
|  (Flutter 3.50.1 + Dart 3.14.0 | Material 3 | Riverpod | GoRouter)|
+-------------------------------------------------------------------+
                                  │
                                  │ HTTPS / RESTful JSON
                                  │ Dio + Interceptors + Auth Bearer
                                  ▼
+-------------------------------------------------------------------+
|                        Backend API Layer                          |
|             (Laravel 11 / PHP 8.3.35 | Laravel Sanctum)           |
|         Controllers -> FormRequests -> Services -> Eloquent       |
+-------------------------------------------------------------------+
                                  │
                  ┌───────────────┴───────────────┐
                  ▼                               ▼
+---------------------------------+  +------------------------------+
|   Local Dev Database (SQLite)   |  | Production Database (MySQL)  |
|   In-memory / Storage SQLite    |  | Hosted on Railway Cloud      |
+---------------------------------+  +------------------------------+
```

---

## 2. Mobile Frontend (Flutter & Dart)

| Komponen | Pilihan Teknologi | Versi Target / Keterangan | Rasional Teknis |
| :--- | :--- | :--- | :--- |
| **Framework** | Flutter | 3.50.1 Stable | Framework cross-platform berbasis kompilasi native ARM/x86, menjamin performa rendering 60-120 FPS tanpa jank. |
| **Language** | Dart | 3.14.0 | Tipe data kuat (*sound null safety*), pemrograman asinkron berbasis `Future` dan `Stream` kelas satu. |
| **Design Language**| Material 3 | Flutter Material 3 | Standar desain modern Android dengan dukungan dynamic color, elevation adaptif, dan tipografi ekspresif. |
| **State Management**| Flutter Riverpod | ^2.6.0 | State management deklaratif, *compile-time safe*, modular, mudah di-test tanpa ketergantungan pada `BuildContext`. |
| **Navigation** | GoRouter | ^14.8.0 | Declarative URL-based routing dengan dukungan bawaan untuk *Authentication Guard* dan *redirect logic*. |
| **HTTP Client** | Dio | ^5.8.0 | Mendukung request/response interceptors untuk penambahan header Bearer Token otomatis dan penanganan token expired (401). |
| **Secure Storage** | flutter_secure_storage | ^9.2.4 | Mengamankan auth token di Android KeyStore (AES cipher terenkripsi hardware). |
| **Data Visualization**| fl_chart | ^0.70.2 | Library chart native Flutter yang ringan, responsif, dan fleksibel untuk visualisasi tren pengeluaran dan bar/pie charts. |
| **Formatting** | intl | ^0.20.2 | Format mata uang Rupiah (`NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ')`) dan format tanggal Bahasa Indonesia. |
| **Local Notifications**| flutter_local_notifications | ^19.0.0 | Penjadwalan pengingat lokal di perangkat Android tanpa ketergantungan server berbayar. |
| **Timezone** | timezone | ^0.10.1 | Perhitungan waktu presisi berbasis IANA (`Asia/Jakarta`) untuk penjadwalan alarm dan reminder Android. |

---

## 3. Backend API (Laravel & PHP)

| Komponen | Pilihan Teknologi | Versi Target / Keterangan | Rasional Teknis |
| :--- | :--- | :--- | :--- |
| **Framework** | Laravel | 11.x (PHP 8.3 compatible) | Framework PHP industri standar dengan arsitektur MVC elegan, ekosistem kaya, dan fitur keamanan bawaan. |
| **Runtime** | PHP | 8.3.35 (NTS x64) | Versi stabil PHP dengan performa tinggi, JIT compilation, typed class constants, dan ekstensibilitas modern. |
| **Authentication** | Laravel Sanctum | Bawaan Laravel | Token-based personal access token yang ringan, aman, dan sangat cocok untuk aplikasi mobile REST API. |
| **ORM** | Eloquent ORM | Bawaan Laravel | Abstraksi database berorientasi objek yang kuat, mendukung relasi kompleks, mutator/accessor, dan *eager loading*. |
| **Validation** | Form Request Validation | FormRequest classes | Memisahkan aturan validasi data dari controller demi mematuhi *Single Responsibility Principle*. |
| **Authorization** | Laravel Policies | Policy classes | Mengontrol otorisasi akses resource per pengguna agar pengguna tidak dapat membaca/memanipulasi data pengguna lain. |
| **Business Logic Layer**| Service Layer | `App\Services` | Memisahkan kalkulasi keuangan kompleks, normalisasi langganan, dan transaksi pembayaran dari Controller. |

---

## 4. Database Architecture

| Environment | Engine | Konfigurasi |
| :--- | :--- | :--- |
| **Local Development** | SQLite 3 | File-based / memory storage (`database.sqlite`), bebas konfigurasi server eksternal di laptop. |
| **Automated Testing** | SQLite (in-memory) | Sangat cepat untuk eksekusi unit dan feature tests (`:memory:`). |
| **Production Cloud** | MySQL 8.x | Railway Cloud Database, koneksi aman melalui credentials / environment variables. |

---

## 5. Development & Deployment Tooling

- **IDE**: Google Antigravity & Android Studio.
- **Android Target**: Android 17 (API 37), x86_64, Logical Resolution: 412 × 915 dp.
- **Version Control**: Git monorepo (`Projects/NexBill/frontend` dan `Projects/NexBill/backend`).
- **Cloud Hosting Platform**: Railway (Containerized Laravel Backend & Managed MySQL).
