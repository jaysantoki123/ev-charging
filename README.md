# ⚡ VoltNetwork — EV Charging Station Platform

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Node.js](https://img.shields.io/badge/Node.js-14+-339933?logo=node.js&logoColor=white)](https://nodejs.org)
[![Express.js](https://img.shields.io/badge/Express.js-MVC-000000?logo=express&logoColor=white)](https://expressjs.com)
[![MySQL](https://img.shields.io/badge/MySQL-ujjwal-4479A1?logo=mysql&logoColor=white)](https://www.mysql.com)
[![JWT](https://img.shields.io/badge/Auth-JWT_HS256-000000?logo=jsonwebtokens&logoColor=white)](https://jwt.io)
[![Swagger](https://img.shields.io/badge/Swagger-OpenAPI_3.0-85EA2D?logo=swagger&logoColor=black)](http://localhost:3000/api-docs)
[![OpenStreetMap](https://img.shields.io/badge/Maps-OpenStreetMap-7EBC6F?logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org)
[![License](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

**VoltNetwork** is an end-to-end Electric Vehicle (EV) smart charging network ecosystem consisting of a feature-packed **Flutter mobile client (iOS, Android, Web & Desktop)** and a robust **Node.js Express MVC REST API** connected to a **MySQL database (`ujjwal`)**.

The platform supports dual role-based workflows: an intuitive **Driver App** for EV owners to discover stations, navigate via live turn-by-turn GPS, book time slots, and pay, and a comprehensive **Station Owner Portal** for EV infrastructure operators to monitor revenue, bay utilization, manage chargers, and resolve maintenance alerts in real time.

---

## 📑 Table of Contents

- [Key Features](#-key-features)
  - [Driver Portal](#-driver-portal)
  - [Station Owner Portal](#-station-owner-portal)
- [Architecture & Tech Stack](#-architecture--tech-stack)
- [Project Structure](#-project-structure)
- [Database Schema](#-database-schema)
- [JWT Authentication System](#-jwt-authentication-system)
- [API Documentation (Swagger OpenAPI 3.0)](#-api-documentation-swagger-openapi-30)
- [Installation & Setup](#-installation--setup)
  - [Prerequisites](#prerequisites)
  - [1. Database Configuration](#1-database-configuration)
  - [2. Backend Setup](#2-backend-setup)
  - [3. Flutter App Setup](#3-flutter-app-setup)
- [Default Demo Credentials](#-default-demo-credentials)
- [Testing & Verification](#-testing--verification)

---

## 🌟 Key Features

### 🚗 Driver Portal
- **Interactive Live Map & List View**:
  - OpenStreetMap with custom animated pins indicating online and availability status.
  - Comprehensive coverage of **24+ EV stations across Gujarat** (Ahmedabad, Rajkot, Surat, Vadodara, Gandhinagar, Bhavnagar, Jamnagar, Junagadh).
  - Search by station name or location with quick filtering (*All*, *Nearby*, *Available*, *Fast Charging*).
- **Real-Time GPS Navigation**:
  - Live turn-by-turn navigation powered by Open Source Routing Machine (OSRM) and OpenStreetMap.
  - Live route polylines, dynamic ETA calculations, and automatic distance-based rerouting.
  - 50-meter arrival detection and one-tap external Google Maps launcher.
- **Slot Reservation & Booking**:
  - Browse connector types (CCS2 DC Fast Charger 150 kW, Type 2 22 kW AC).
  - Select time slot, specify duration, and review transparent price per kWh estimates.
  - Multi-method checkout simulation (UPI, Debit/Credit Card, Digital Wallet).
  - Booking confirmation voucher with unique identifier (e.g. `VN-2026-4821`).
- **Rating & Reviews**:
  - Read community reviews, leave 1-to-5 star ratings, and view verified owner responses.
- **Account & Vehicle Management**:
  - View battery level, remaining driving range, and wallet balance.
  - Edit personal details and vehicle specifications (make, model, license plate).
  - OTP-based password reset flow.

### 🏢 Station Owner Portal
- **Executive Operations Dashboard**:
  - Total monthly revenue metrics with percentage comparisons.
  - Active charging sessions, total bookings count, and bay availability meters.
  - Quick action shortcuts (Add Station, Add Charger, Manage Schedule).
  - Real-time recent bookings and activity feed.
- **Station Management**:
  - Manage charging stations across multiple locations.
  - Toggle station online/offline availability and update pricing per kWh.
  - Add new stations with GPS coordinates, phone, address, and operating hours.
- **Charger & Bay Control**:
  - Add, configure, and edit chargers (CCS2, Type 2, CHAdeMO) with custom power ratings (kW).
  - Enable or disable individual charger bays with maintenance reason logging.
- **Review Moderation**:
  - View customer feedback with detailed ratings and post official owner replies.
- **Dynamic Notifications**:
  - Filter notifications by category (*All Updates*, *Alerts*, *Bookings*).
  - Mark single or all notifications as read.

---

## 🏗️ Architecture & Tech Stack

```
┌────────────────────────────────────────────────────────┐
│             VoltNetwork Flutter Client                │
│    (Drivers & Station Owners UI / Kinetic Theme)       │
└───────────────────────────┬────────────────────────────┘
                            │ REST JSON over HTTP
                            ▼
┌────────────────────────────────────────────────────────┐
│               Node.js Express MVC API                  │
│  Controllers ─── Models ─── Middleware (JWT HS256)     │
│  Swagger UI at /api-docs ─── CORS ─── Bcrypt           │
└───────────────────────────┬────────────────────────────┘
                            │ mysql2 Connection Pool
                            ▼
┌────────────────────────────────────────────────────────┐
│               MySQL Database (`ujjwal`)               │
│   users • stations • chargers • bookings • payments    │
│   reviews • notifications • favorites • password_otps  │
└────────────────────────────────────────────────────────┘
```

| Layer | Technologies |
| :--- | :--- |
| **Mobile App (Frontend)** | Flutter 3.x, Dart, `flutter_map`, `latlong2`, `geolocator`, `shared_preferences`, `url_launcher`, `http` |
| **Backend API** | Node.js (v14+), Express.js (MVC), `jsonwebtoken`, `bcryptjs`, `mysql2`, `cors`, `dotenv`, `swagger-ui-express` |
| **Database** | MySQL 5.7+ / MariaDB (`ujjwal` database with InnoDB foreign key constraints) |
| **Authentication** | JSON Web Tokens (JWT) signed with `HS256`, 7-day TTL, multi-header extraction, client-side auto-refresh interceptor |
| **Mapping & Routing** | OpenStreetMap vector tiles & Open Source Routing Machine (OSRM) driving API |

---

## 📂 Project Structure

```
ev_charging/
├── android/                             # Android native configuration & permissions
├── assets/images/                       # App banners, icons, and illustrations
├── backend/                             # Node.js Express MVC API
│   ├── config/
│   │   ├── db.js                        # MySQL connection pool configuration
│   │   └── swagger.js                   # OpenAPI 3.0 specification & documentation
│   ├── controllers/
│   │   ├── authController.js            # Login, register, OTP reset, me, tokens
│   │   ├── bookingController.js         # Booking CRUD, payments, slot check
│   │   ├── chargerController.js         # Charger inventory, status toggling
│   │   ├── dashboardController.js       # Driver & Owner aggregated metrics
│   │   ├── notificationController.js    # Notifications & read status
│   │   ├── reviewController.js          # Reviews & owner replies
│   │   └── stationController.js         # Stations listing, details, favorites
│   ├── middleware/
│   │   └── authMiddleware.js            # JWT sign, verify, multi-header extractor
│   ├── models/
│   │   ├── bookingModel.js              # Booking database queries
│   │   ├── chargerModel.js              # Charger database queries
│   │   ├── notificationModel.js         # Notification database queries
│   │   ├── otpModel.js                  # 4-digit OTP lifecycle queries
│   │   ├── reviewModel.js               # Review database queries
│   │   ├── stationModel.js              # Station database queries
│   │   └── userModel.js                 # User database queries
│   ├── routes/
│   │   ├── authRoutes.js                # /api/auth & /api/users
│   │   ├── bookingRoutes.js             # /api/bookings
│   │   ├── chargerRoutes.js             # /api/chargers
│   │   ├── dashboardRoutes.js           # /api/dashboard
│   │   ├── notificationRoutes.js        # /api/notifications
│   │   ├── reviewRoutes.js              # /api/reviews
│   │   └── stationRoutes.js             # /api/stations
│   ├── .env                             # Environment variables (DB, JWT Secret, Port)
│   ├── .env.example                     # Environment template
│   ├── package.json                     # Backend dependencies
│   ├── server.js                        # Express server entry point
│   ├── start-backend.bat                # Windows quick-start script
│   └── test-jwt.js                      # Automated 21-point JWT test suite
├── lib/                                 # Flutter Application Source
│   ├── screens/
│   │   ├── add_review_screen.dart       # Submit review with star rating
│   │   ├── book_slot_screen.dart        # Choose date, duration, time slot
│   │   ├── booking_successful_screen.dart # Confirmation voucher & navigate button
│   │   ├── bookings_screen.dart         # Upcoming, active, and past booking list
│   │   ├── charger_detail_screen.dart   # Driver charger technical specifications
│   │   ├── edit_profile_screen.dart     # Update profile & vehicle info
│   │   ├── forgot_password_screen.dart  # Email submission for OTP
│   │   ├── home_screen.dart             # Driver dashboard & recent sessions
│   │   ├── login_screen.dart            # Dual-portal login screen
│   │   ├── main_screen.dart             # Driver bottom navigation bar container
│   │   ├── map_screen.dart              # Interactive OSM map & station feed
│   │   ├── navigation_screen.dart       # Turn-by-turn GPS route guidance
│   │   ├── notifications_screen.dart    # Driver notification center
│   │   ├── otp_verification_screen.dart # 4-digit OTP input screen
│   │   ├── payment_screen.dart          # Payment method selection & checkout
│   │   ├── profile_screen.dart          # Driver account overview
│   │   ├── register_screen.dart         # Sign up as driver or station owner
│   │   ├── reset_password_screen.dart   # Set new password
│   │   ├── station_detail_screen.dart   # Station info, connectors, navigate
│   │   ├── station_reviews_screen.dart  # All user reviews & owner replies
│   │   └── owner/                       # Station Owner Management Portal
│   │       ├── add_charger_screen.dart
│   │       ├── add_station_screen.dart
│   │       ├── charger_list_screen.dart
│   │       ├── charging_details_screen.dart
│   │       ├── disable_charger_screen.dart
│   │       ├── edit_charger_screen.dart
│   │       ├── edit_station_screen.dart
│   │       ├── my_stations_screen.dart
│   │       ├── owner_bookings_screen.dart
│   │       ├── owner_dashboard_screen.dart
│   │       ├── owner_main_screen.dart
│   │       ├── owner_notifications_screen.dart
│   │       ├── owner_profile_screen.dart
│   │       ├── owner_reviews_screen.dart
│   │       ├── reply_review_screen.dart
│   │       └── station_details_screen.dart
│   ├── services/
│   │   ├── api_service.dart             # HTTP client with JWT interceptor & auto-refresh
│   │   ├── location_service.dart        # GPS location & OSRM route fetcher
│   │   └── session_manager.dart         # SharedPreferences user & JWT persistence
│   ├── theme/
│   │   └── kinetic_design_system.dart   # Colors, typography, and widget styling
│   ├── widgets/                         # Reusable UI components
│   └── main.dart                        # Application bootstrap & session init
└── pubspec.yaml                         # Flutter dependencies
```

---

## 🗄️ Database Schema

The backend connects to MySQL database **`ujjwal`**. The full SQL schema and seed data is located at `D:\xampp\htdocs\ev_api\schema.sql`.

```mermaid
erDiagram
    USERS ||--o{ STATIONS : "owns"
    USERS ||--o{ BOOKINGS : "books"
    USERS ||--o{ REVIEWS : "writes"
    USERS ||--o{ NOTIFICATIONS : "receives"
    USERS ||--o{ FAVORITES : "favorites"
    STATIONS ||--o{ CHARGERS : "contains"
    STATIONS ||--o{ BOOKINGS : "hosts"
    STATIONS ||--o{ REVIEWS : "receives"
    CHARGERS ||--o{ BOOKINGS : "allocated"
    BOOKINGS ||--|| PAYMENTS : "paid via"

    USERS {
        int id PK
        string name
        string email UK
        string phone
        string password_hash
        enum role "driver | owner"
        string vehicle_name
        string vehicle_plate
        int battery_percent
        int range_km
        decimal wallet_balance
    }

    STATIONS {
        int id PK
        int owner_id FK
        string name
        string address
        decimal latitude
        decimal longitude
        decimal price_per_kwh
        boolean is_online
        decimal rating
    }

    CHARGERS {
        int id PK
        int station_id FK
        string name
        string connector_type
        int power_kw
        enum status "available | charging | busy | offline"
        boolean is_enabled
    }

    BOOKINGS {
        int id PK
        string booking_code UK
        int user_id FK
        int station_id FK
        int charger_id FK
        date booking_date
        string time_slot
        int duration_minutes
        decimal estimated_cost
        enum status "Upcoming | Charging Now | Completed | Cancelled"
    }
```

---

## 🔐 JWT Authentication System

The platform implements RFC 7519 JSON Web Token authentication:

- **Secret Key**: `voltnetwork_ujjwal_super_secret_jwt_key_2026`
- **Signing Algorithm**: `HS256`
- **Token Validity**: `7 days`
- **Token Extraction Order**:
  1. `Authorization: Bearer <token>` (case-insensitive)
  2. `x-access-token: <token>`
  3. Query string `?token=<token>`
  4. Raw `Authorization: eyJ...`
- **Client Auto-Refresh Interceptor**:
  - The Flutter `ApiService` automatically handles token expiration (`401 TOKEN_EXPIRED`) by invoking `/api/auth/token` with the remembered session credentials and retrying the request seamlessly without logging the user out.

---

## 📖 API Documentation (Swagger OpenAPI 3.0)

When the backend is running, browse interactive API documentation, schema models, and execute live queries at:

👉 **[http://localhost:3000/api-docs](http://localhost:3000/api-docs)**

### Summary of Key Endpoints

| Method | Endpoint | Description | Auth Required |
| :--- | :--- | :--- | :---: |
| `GET` | `/api/health` | Service health & MySQL connection status | No |
| `POST` | `/api/auth/login` | Login as driver or owner (returns JWT) | No |
| `POST` | `/api/auth/register` | Create account (returns user & JWT) | No |
| `POST` | `/api/auth/token` | Issue or refresh a JWT token | Optional |
| `GET` | `/api/auth/verify-token` | Validate JWT token & inspect claims | **Yes** |
| `GET` | `/api/auth/me` | Current authenticated user profile | **Yes** |
| `POST` | `/api/auth/forgot-password` | Generate 4-digit OTP for password reset | No |
| `POST` | `/api/auth/verify-otp` | Verify 4-digit OTP code | No |
| `POST` | `/api/auth/reset-password` | Set new account password | No |
| `GET` | `/api/dashboard` | Dashboard metrics for driver or owner | **Yes** |
| `GET` | `/api/stations` | List charging stations with search & filters | Optional |
| `GET` | `/api/stations/:id` | Detailed station info, chargers & reviews | No |
| `POST` | `/api/stations` | Create new charging station | **Yes (Owner)** |
| `PUT` | `/api/stations/:id` | Update station details & online status | **Yes (Owner)** |
| `POST` | `/api/stations/favorite` | Toggle favorite station bookmark | **Yes** |
| `GET` | `/api/chargers` | List chargers for a station or owner | Optional |
| `POST` | `/api/chargers` | Add new charger bay to a station | **Yes (Owner)** |
| `PATCH`| `/api/chargers/:id/status`| Enable/disable charger or toggle status | **Yes (Owner)** |
| `GET` | `/api/bookings` | List user or owner booking reservations | **Yes** |
| `POST` | `/api/bookings` | Create reservation with simulated payment | **Yes** |
| `PATCH`| `/api/bookings/:id/status`| Update status (Start Charge, Complete) | **Yes** |
| `GET` | `/api/reviews` | List reviews for station or owner | No |
| `POST` | `/api/reviews` | Submit star rating and user feedback | **Yes** |
| `POST` | `/api/reviews/:id/reply` | Station owner reply to customer review | **Yes (Owner)** |
| `GET` | `/api/notifications` | User notifications feed | **Yes** |
| `POST` | `/api/notifications/mark-read` | Mark notifications as read | **Yes** |

---

## 🚀 Installation & Setup

### Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (v3.20+ recommended)
- [Node.js](https://nodejs.org/) (v14.x or higher)
- [MySQL Server](https://dev.mysql.com/downloads/mysql/) (via XAMPP, Laragon, or standalone)
- Git

---

### 1. Database Configuration

1. Start your local MySQL service on port `3306`.
2. Open phpMyAdmin or your MySQL client and create a database named `ujjwal`:
   ```sql
   CREATE DATABASE ujjwal CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
3. Import the schema file:
   ```bash
   mysql -u root ujjwal < D:\xampp\htdocs\ev_api\schema.sql
   ```
   *This initializes all 9 tables along with 6 seed users, 24+ Gujarat charging stations, and chargers.*

---

### 2. Backend Setup

1. Open a terminal and navigate to the backend folder:
   ```bash
   cd D:\ev_charging\backend
   ```
2. Ensure your `.env` configuration is set:
   ```env
   PORT=3000
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_USER=root
   DB_PASSWORD=
   DB_NAME=ujjwal
   JWT_SECRET=voltnetwork_ujjwal_super_secret_jwt_key_2026
   JWT_EXPIRES_IN=7d
   ```
3. Install dependencies:
   ```bash
   npm install
   ```
4. Run the automated JWT test suite to verify configuration:
   ```bash
   node test-jwt.js
   ```
   *(Expected: `Results: 21 / 21 tests passed`)*
5. Start the API server:
   ```bash
   npm run dev
   # Or on Windows double-click: start-backend.bat
   ```
   Server will listen on: **`http://localhost:3000`**

---

### 3. Flutter App Setup

1. In a new terminal, navigate to the Flutter project root:
   ```bash
   cd D:\ev_charging
   ```
2. Fetch Flutter packages:
   ```bash
   flutter pub get
   ```
3. Verify zero analysis issues:
   ```bash
   flutter analyze --no-fatal-infos --no-fatal-warnings
   ```
4. Run the application:
   ```bash
   # Android emulator (uses http://10.0.2.2:3000/api automatically)
   flutter run -d emulator-5554

   # Chrome Web
   flutter run -d chrome

   # Windows Desktop
   flutter run -d windows
   ```

---

## 👥 Default Demo Credentials

All seed accounts share the default password: **`password123`**

| Portal | Role | Name | Email | Password |
| :--- | :--- | :--- | :--- | :--- |
| **Driver** | `driver` | Ujjwal Ramani | `ujwal@mku.ac.in` | `password123` |
| **Driver** | `driver` | Alex Driver | `driver@voltnetwork.com` | `password123` |
| **Station Owner** | `owner` | Alex Rivera | `alex.rivera@volthub.com` | `password123` |
| **Driver** | `driver` | Marcus Chen | `marcus.chen@example.com` | `password123` |

---

## 🧪 Testing & Verification

- **Backend Health Check**:
  ```bash
  curl http://localhost:3000/api/health
  # {"success":true,"message":"VoltNetwork Node MVC API & MySQL (ujjwal) connected."}
  ```
- **Automated JWT Test Suite**:
  ```bash
  node backend/test-jwt.js
  ```
- **Flutter Code Analysis**:
  ```bash
  flutter analyze --no-fatal-infos --no-fatal-warnings
  ```

---

## 📄 License

This project is licensed under the MIT License — see the [LICENSE](LICENSE) file for details.

Developed with 💚 for clean electric mobility by the **VoltNetwork Team**.
