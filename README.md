<div align="center">

# 🫁 RespiraShield AI

### Pemantauan Kualitas Udara IoT & Skrining Risiko Gangguan Pernapasan Berbasis Machine Learning

[![Next.js](https://img.shields.io/badge/Next.js-16-000000?style=for-the-badge&logo=nextdotjs&logoColor=white)](https://nextjs.org/)
[![React](https://img.shields.io/badge/React-19-61DAFB?style=for-the-badge&logo=react&logoColor=black)](https://react.dev/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-4-06B6D4?style=for-the-badge&logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![FastAPI](https://img.shields.io/badge/FastAPI-0.115+-009688?style=for-the-badge&logo=fastapi&logoColor=white)](https://fastapi.tiangolo.com/)
[![Python](https://img.shields.io/badge/Python-3.12+-3776AB?style=for-the-badge&logo=python&logoColor=white)](https://www.python.org/)
[![scikit-learn](https://img.shields.io/badge/scikit--learn-ML-F7931E?style=for-the-badge&logo=scikitlearn&logoColor=white)](https://scikit-learn.org/)
[![Supabase](https://img.shields.io/badge/Supabase-PostgreSQL-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white)](https://supabase.com/)
[![ESP32](https://img.shields.io/badge/ESP32-IoT-E7352C?style=for-the-badge&logo=espressif&logoColor=white)](https://www.espressif.com/)

<p>
  <a href="#-fitur-utama">Fitur</a> •
  <a href="#️-arsitektur-sistem">Arsitektur</a> •
  <a href="#-memulai">Memulai</a> •
  <a href="#-endpoint-api">API</a> •
  <a href="#-pengujian">Pengujian</a> •
  <a href="#-dokumentasi">Dokumentasi</a>
</p>

</div>

---

**RespiraShield AI** adalah aplikasi *end-to-end* yang menggabungkan **sensor IoT multi-polutan**, **backend ingesti FastAPI**, **database time-series**, dan **model Machine Learning (Logistic Regression, 12 fitur)** untuk memantau kualitas udara secara real-time dan memberikan skrining tingkat risiko gangguan pernapasan bagi setiap pengguna melalui dashboard web modern berbasis **Next.js 16**.

> [!IMPORTANT]
> RespiraShield AI adalah instrumen **skrining / klasifikasi risiko awal**, **BUKAN** alat diagnosis medis dan tidak menggantikan tenaga kesehatan profesional.

---

## ✨ Fitur Utama

| | Fitur | Deskripsi |
|:-:|:--|:--|
| 📡 | **Ingesti Telemetri IoT** | Menerima data 8 parameter lingkungan dari ESP32 (PM2.5, PM10, SO₂, NO₂, CO, O₃, suhu, kelembaban) dengan autentikasi `X-Device-Token`. |
| 🧠 | **Prediksi Risiko ML** | Logistic Regression 12 fitur (8 sensor + 4 karakteristik individu) → risiko **Rendah / Sedang / Tinggi**. |
| 📊 | **Dashboard Real-Time** | Grafik tren polutan, kartu kualitas udara, status perangkat, dan ringkasan risiko. |
| 🛰️ | **Manajemen Perangkat** | Heartbeat, status ONLINE/OFFLINE otomatis, kesehatan per sensor, dan log aktivitas perangkat. |
| 🔐 | **Akun & Profil Pengguna** | Registrasi/login dengan token bertanda tangan (scrypt + HMAC), profil kesehatan, dan riwayat prediksi per user. |
| 🗄️ | **Database Fleksibel** | SQLite untuk lokal (tanpa konfigurasi) atau Supabase PostgreSQL untuk produksi. |
| 🧪 | **Simulator & Test Suite** | Simulator telemetri realistis (termasuk mode anomali polusi) serta pengujian unit & integrasi otomatis. |

---

## 🏗️ Arsitektur Sistem

```mermaid
flowchart LR
    subgraph IoT["📡 Perangkat IoT"]
        S["PMS5003 · MQ-7 · MiCS-2714<br/>ME2-SO2 · MQ-131 · DHT22"] --> E["ESP32 / Simulator"]
    end

    subgraph BE["⚙️ Backend FastAPI :8000"]
        API["REST API"] --> ML["🧠 Logistic Regression<br/>12 Fitur"]
        API --> DB[("🗄️ SQLite / Supabase<br/>devices · sensor_readings<br/>predictions · user_profiles")]
    end

    subgraph FE["🖥️ Frontend Next.js :3000"]
        UI["Dashboard · Monitoring<br/>Prediksi · Riwayat · Perangkat"]
    end

    E -- "POST /sensor/readings<br/>X-Device-Token" --> API
    UI -- "REST + Bearer Token" --> API
```

### Lingkungan Eksekusi

<p align="center">
  <img src="docs/images/execution-environment.jpg" alt="Lingkungan Eksekusi Frontend dan Backend" width="900"/>
</p>

---

## 🧰 Tech Stack

| Lapisan | Teknologi |
|:--|:--|
| **Frontend** | Next.js 16 (App Router), React 19, Tailwind CSS 4, Recharts, Lucide React, Supabase JS |
| **Backend** | FastAPI, Uvicorn, Pydantic v2, SQLAlchemy 2 |
| **Machine Learning** | scikit-learn (StandardScaler + LogisticRegression), pandas, joblib |
| **Database** | SQLite (lokal) · Supabase PostgreSQL (produksi) |
| **IoT** | ESP32, PMS5003, MQ-7, MiCS-2714, ME2-SO2, MQ-131, DHT22 |

---

## 🚀 Memulai

### Prasyarat

- **Node.js** 20+ dan **npm**
- **Python** 3.12+ (diuji pada Python 3.14)
- **Git**

### 1️⃣ Clone Repository

```bash
git clone https://github.com/Evan-1141/respirashield-ai.git
cd respirashield-ai
```

### 2️⃣ Konfigurasi Backend (`backend/.env`)

Backend **wajib** memiliki `AUTH_SECRET` dan `DEVICE_AUTH_TOKEN`. File `backend/.env` dimuat otomatis saat server, simulator, maupun test suite dijalankan.

```powershell
# Salin template konfigurasi
copy backend\.env.example backend\.env

# Buat secret acak, lalu tempelkan ke AUTH_SECRET dan DEVICE_AUTH_TOKEN di backend\.env
python -c "import secrets; print(secrets.token_urlsafe(48))"
```

<details>
<summary>📄 Daftar variabel lingkungan</summary>

| Variabel | Wajib | Default | Keterangan |
|:--|:-:|:--|:--|
| `AUTH_SECRET` | ✅ | — | Kunci penandatangan token login pengguna. |
| `DEVICE_AUTH_TOKEN` | ✅ | — | Token header `X-Device-Token` untuk perangkat IoT. Isi `none` untuk menonaktifkan autentikasi saat development. |
| `DATABASE_URL` | ❌ | SQLite `backend/respirashield.db` | Connection string PostgreSQL/Supabase. |
| `ALLOWED_ORIGINS` | ❌ | `http://localhost:3000,http://127.0.0.1:3000` | Origin CORS yang diizinkan. |
| `HEARTBEAT_TIMEOUT_SECONDS` | ❌ | `60` | Batas waktu sebelum perangkat dianggap OFFLINE. |

</details>

### 3️⃣ Jalankan Backend (FastAPI)

```powershell
cd backend
py -3 -m pip install -r requirements.txt
py -3 -m uvicorn main:app --host 127.0.0.1 --port 8000 --reload
```

> [!TIP]
> Di Windows, Anda juga bisa cukup klik dua kali **`run_backend.bat`** dari root project.

| Layanan | URL |
|:--|:--|
| API | http://127.0.0.1:8000 |
| Swagger UI | http://127.0.0.1:8000/docs |
| Health Check | http://127.0.0.1:8000/health |

### 4️⃣ Jalankan Frontend (Next.js)

Buka terminal baru di root project:

```powershell
npm install
npm run dev
```

| Halaman | URL |
|:--|:--|
| 🏠 Beranda | http://localhost:3000 |
| 📊 Dashboard | http://localhost:3000/dashboard |
| 🧠 Prediksi Risiko | http://localhost:3000/prediction |
| 📡 Monitoring Sensor | http://localhost:3000/monitoring |
| 🕘 Riwayat | http://localhost:3000/history |
| 🛰️ Perangkat | http://localhost:3000/devices |
| 👤 Profil | http://localhost:3000/profile |

### 5️⃣ Simulator IoT (Opsional)

Kirim telemetri tiruan yang realistis tanpa perangkat fisik:

```powershell
py -3 backend/simulator.py --burst 5               # kirim 5 data sekaligus
py -3 backend/simulator.py --interval 5            # streaming tiap 5 detik
py -3 backend/simulator.py --interval 5 --anomaly  # simulasi lonjakan polusi ekstrem
```

---

## 🔌 Endpoint API

<p align="center">
  <img src="docs/images/api-payload-endpoint.jpg" alt="Struktur Payload dan Endpoint API" width="900"/>
</p>

| Kategori | Method & Path | Auth |
|:--|:--|:-:|
| **System** | `GET /` · `GET /health` · `GET /system/status` | — |
| **Auth** | `POST /auth/register` · `POST /auth/login` | — |
| | `GET /auth/me` | 🔑 Bearer |
| **User Profile** | `GET /user/profile` · `PUT /user/profile` | 🔑 Bearer |
| **IoT Sensor** | `POST /sensor/readings` | 📡 Device Token |
| | `GET /sensor/latest` · `/sensor/history` · `/sensor/trends` · `/sensor/status` | — |
| **Devices** | `POST /devices/heartbeat` | 📡 Device Token |
| | `GET /devices` · `/devices/{id}` · `/devices/{id}/sensors` · `/devices/{id}/activity` | — |
| **Machine Learning** | `GET /model-status` | — |
| | `POST /predict` · `GET /predictions` · `GET /predictions/{id}` | 🔑 Bearer |

<details>
<summary>📦 Contoh payload <code>POST /sensor/readings</code></summary>

```json
{
  "device_id": "RSH-ESP32-001",
  "source": "iot",
  "readings": {
    "PM2_5": 35.2, "PM10": 50.1,
    "SO2": 12.0,   "NO2": 20.5,
    "CO": 1.2,     "O3": 45.0,
    "Suhu_Udara": 28.5,
    "Kelembaban_Udara": 65.0
  },
  "sensor_errors": {},
  "firmware_version": "1.0.0",
  "signal_strength": -58
}
```

</details>

<details>
<summary>🧠 Contoh payload <code>POST /predict</code> (12 fitur)</summary>

```json
{
  "PM2_5": 35.2, "PM10": 50.1, "SO2": 12.0, "NO2": 20.5,
  "CO": 1.2, "O3": 45.0, "Suhu_Udara": 28.5, "Kelembaban_Udara": 65.0,
  "Usia": 25,
  "Riwayat_Asma": 0,
  "Status_Merokok": 0,
  "Durasi_Paparan_Outdoor": 2.5
}
```

</details>

Dokumentasi interaktif lengkap tersedia di **Swagger UI** (`/docs`) saat backend berjalan.

---

## 🧪 Pengujian

```powershell
cd backend

# Unit test (tidak memerlukan server berjalan)
py -3 -m unittest test_auth test_device_status

# Test integrasi end-to-end (jalankan backend di port 8000 terlebih dahulu)
py -3 test_system.py
```

---

## 📁 Struktur Proyek

```text
respirashield-ai/
├── backend/
│   ├── database/          # Model SQLAlchemy, inisialisasi DB & schema.sql (Supabase)
│   ├── model/             # Pipeline ML terlatih (respirashield_model.pkl)
│   ├── main.py            # Aplikasi FastAPI & seluruh endpoint
│   ├── auth.py            # Hashing password (scrypt) & token bertanda tangan
│   ├── env_loader.py      # Pemuat otomatis backend/.env
│   ├── simulator.py       # Simulator telemetri IoT
│   ├── test_*.py          # Unit & integration tests
│   ├── requirements.txt
│   └── .env.example       # Template konfigurasi
├── docs/                  # Dokumentasi teknis & infografis
├── src/
│   ├── app/               # Halaman Next.js (App Router)
│   ├── components/        # Komponen UI (dashboard, monitoring, prediksi, riwayat)
│   └── lib/               # API client, konfigurasi, util
├── run_backend.bat        # Shortcut menjalankan backend di Windows
└── package.json
```

---

## 📚 Dokumentasi

- 🔧 [**Panduan Integrasi Hardware IoT & Firmware ESP32**](docs/IoT-INTEGRATION.md) — spesifikasi sensor, siklus pemanasan MQ-7, skema JSON, dan program C++ siap flash.
- 📝 [**Laporan Pembaruan Teknis & Hasil QA**](docs/UPDATE-REPORT.md) — matriks pengujian, arsitektur, dan status kesiapan IoT.
- 🗄️ [**Skema Database Supabase**](backend/database/schema.sql) — DDL migrasi PostgreSQL.

---

<div align="center">

Dibuat dengan ❤️ untuk udara yang lebih sehat · **RespiraShield AI**

</div>
