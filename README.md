# ⚡ VoltNetwork — Enterprise Smart EV Charging & Navigation Platform

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![Node.js](https://img.shields.io/badge/Node.js-14+-339933?style=for-the-badge&logo=node.js&logoColor=white)](https://nodejs.org)
[![Express.js](https://img.shields.io/badge/Express.js-MVC-000000?style=for-the-badge&logo=express&logoColor=white)](https://expressjs.com)
[![MySQL](https://img.shields.io/badge/MySQL-5.7+-4479A1?style=for-the-badge&logo=mysql&logoColor=white)](https://www.mysql.com)
[![JWT](https://img.shields.io/badge/Security-JWT_HS256-black?style=for-the-badge&logo=jsonwebtokens&logoColor=white)](https://jwt.io)
[![Swagger](https://img.shields.io/badge/Swagger-OpenAPI_3.0-85EA2D?style=for-the-badge&logo=swagger&logoColor=black)](http://localhost:3000/api-docs)
[![OpenStreetMap](https://img.shields.io/badge/Maps-OpenStreetMap-7EBC6F?style=for-the-badge&logo=openstreetmap&logoColor=white)](https://www.openstreetmap.org)
[![OSRM](https://img.shields.io/badge/Routing-OSRM_Engine-FF6F00?style=for-the-badge&logo=osrm&logoColor=white)](http://project-osrm.org/)
[![License](https://img.shields.io/badge/License-MIT-blue.svg?style=for-the-badge)](LICENSE)

---

## 📌 Executive Overview

**VoltNetwork** is an enterprise-grade Electric Vehicle (EV) charging station ecosystem built to solve range anxiety, inefficient station utilization, and disjointed payment flows. The platform bridges the gap between **EV Drivers** and **Charging Station Infrastructure Operators** across India (with specialized out-of-the-box geo-mapping and seed infrastructure for 24+ high-traffic locations across **Gujarat** including the Rajkot-Ahmedabad Highway corridor, Surat, Vadodara, and Gandhinagar).

The project combines:
1. A modern, cross-platform **Flutter mobile app** engineered using a tailored **Kinetic Design System**, with live turn-by-turn routing via OpenStreetMap and OSRM, dual portal interfaces (Driver & Station Owner), real-time battery analytics, and zero-latency slot reservations.
2. A scalable, production-ready **Node.js Express MVC backend** with JWT cryptographic authentication (`HS256`), MySQL relational persistence, Swagger OpenAPI 3.0 documentation, and role-based access control.

---

## 📑 Detailed Table of Contents

- [1. System Architecture & High-Level Design](#1-system-architecture--high-level-design)
- [2. Comprehensive Feature Breakdown](#2-comprehensive-feature-breakdown)
  - [2.1 Driver Portal Modules](#21-driver-portal-modules)
  - [2.2 Station Owner Management Portal](#22-station-owner-management-portal)
- [3. Complete Screen Catalog](#3-complete-screen-catalog)
- [4. Turn-by-Turn GPS Navigation & Routing Engine](#4-turn-by-turn-gps-navigation--routing-engine)
- [5. Cryptographic JWT Authentication Architecture](#5-cryptographic-jwt-authentication-architecture)
- [6. Full Database Schema & Entity Relationships](#6-full-database-schema--entity-relationships)
  - [6.1 Relational Schema & Tables](#61-relational-schema--tables)
  - [6.2 Gujarat Charging Infrastructure Coverage](#62-gujarat-charging-infrastructure-coverage)
- [7. Complete REST API Specification (OpenAPI 3.0)](#7-complete-rest-api-specification-openapi-30)
- [8. Directory Structure & Codebase Organization](#8-directory-structure--codebase-organization)
- [9. Installation, Setup & Deployment Guide](#9-installation-setup--deployment-guide)
  - [9.1 Prerequisites](#91-prerequisites)
  - [9.2 Database Setup](#92-database-setup)
  - [9.3 Backend Server Configuration](#93-backend-server-configuration)
  - [9.4 Flutter Mobile Client Setup](#94-flutter-mobile-client-setup)
- [10. Testing & Verification Suite](#10-testing--verification-suite)
- [11. Pre-Configured Demo Credentials](#11-pre-configured-demo-credentials)
- [12. Troubleshooting & FAQ](#12-troubleshooting--faq)
- [13. License & Authorship](#13-license--authorship)

---

## 1. System Architecture & High-Level Design

VoltNetwork is architected around the Model-View-Controller (MVC) pattern on the backend and Service-Repository state propagation on the frontend.

```
┌────────────────────────────────────────────────────────────────────────┐
│                        PRESENTATION LAYER                              │
│       VoltNetwork Flutter 3.x Mobile Client (iOS / Android / Web)      │
│  ┌──────────────────────────────┐    ┌──────────────────────────────┐  │
│  │      Driver Portal UI        │    │    Station Owner Portal UI   │  │
│  │ (Maps, GPS, Slots, Checkout) │    │ (Revenue, Bays, Moderation)  │  │
│  └──────────────┬───────────────┘    └──────────────┬───────────────┘  │
└─────────────────┼───────────────────────────────────┼──────────────────┘
                  │                                   │
                  ▼                                   ▼
┌────────────────────────────────────────────────────────────────────────┐
│                        CLIENT SERVICE LAYER                            │
│  • ApiService: HTTP client with 401 JWT Auto-Refresh Interceptor       │
│  • SessionManager: Secure SharedPreferences persistence                │
│  • LocationService: Geolocator GPS + OSRM REST driving route engine    │
└──────────────────────────────────┬─────────────────────────────────────┘
                                   │ HTTPS / REST JSON (Bearer JWT)
                                   ▼
┌────────────────────────────────────────────────────────────────────────┐
│                        API ROUTING & SECURITY                          │
│                      Node.js Express Server                            │
│  • CORS Headers Middleware           • Swagger OpenAPI 3.0 UI          │
│  • JWT Auth Middleware (HS256)        • Multi-Header Token Extractor    │
└──────────────────────────────────┬─────────────────────────────────────┘
                                   │
                  ┌────────────────┴────────────────┐
                  ▼                                 ▼
┌──────────────────────────────────┐ ┌───────────────────────────────────┐
│        CONTROLLERS (MVC)         │ │            MODELS                 │
│ • authController                 │ │ • userModel                       │
│ • stationController              │ │ • stationModel                    │
│ • chargerController              │ │ • chargerModel                    │
│ • bookingController              │ │ • bookingModel                    │
│ • dashboardController            │ │ • reviewModel                     │
│ • reviewController               │ │ • notificationModel               │
│ • notificationController         │ │ • otpModel                        │
└─────────────────┬────────────────┘ └─────────────────┬─────────────────┘
                  │                                    │
                  └─────────────────┬──────────────────┘
                                    │ mysql2 Connection Pool
                                    ▼
┌────────────────────────────────────────────────────────────────────────┐
│                        DATABASE LAYER                                  │
│                 MySQL 5.7+ Database (`ujjwal`)                         │
│  9 Tables with strict foreign key constraints and indexed lookups       │
└────────────────────────────────────────────────────────────────────────┘
```

---

## 2. Comprehensive Feature Breakdown

### 2.1 Driver Portal Modules
- **Dynamic Station Discovery**:
  - Live map powered by OpenStreetMap (`flutter_map`) with dynamic rendering of DC Fast and AC Level 2 chargers.
  - Interactive search querying station names, street addresses, and cities in real time.
  - Filter chips: **All**, **Nearby** (sorted by GPS distance), **Available** (chargers ready for immediate plug-in), **Fast Charging** (DC Fast CCS2 >= 60 kW).
- **Turn-by-Turn GPS Navigation**:
  - Automatically fetches the driver's current device latitude/longitude using high-accuracy GPS (`geolocator`).
  - Calls the Open Source Routing Machine (OSRM) driving API to compute real highway paths instead of straight-line estimates.
  - Interactive route preview showing remaining kilometers, estimated time of arrival (ETA), and turn instructions.
  - Continuous GPS listener updates user marker position and recalculates steps on the move.
  - Built-in arrival detector triggers celebratory arrival mode within 50 meters of the station.
  - One-tap launch to external Google Maps application if third-party navigation is preferred.
- **Charger Technical Inspection**:
  - View connector types: **CCS Combo 2** (DC Fast up to 150 kW) and **Type 2** (AC up to 22 kW).
  - Power output ratings, per-kWh pricing, and operating status indicators (*Available*, *In Use*, *Under Maintenance*).
- **Slot Reservation & Booking**:
  - Select reservation date and customizable time windows (e.g. `08:30 AM - 09:15 AM`).
  - Automatic pricing calculator estimates total cost based on planned charging duration and station rates.
  - Checkout screen supporting simulated **UPI (Google Pay, PhonePe, Paytm)**, **Credit/Debit Cards**, and **VoltNetwork Digital Wallet**.
  - Generation of unique cryptographically traceable booking codes (e.g., `VN-2026-4821`) and transaction references.
- **Rating, Reviews & Community Feedback**:
  - Star ratings (1 to 5 stars) with mandatory review comments.
  - View historical reviews alongside official replies from station operators.
- **User Profile & Vehicle Telemetry**:
  - Live battery percentage indicators, remaining driving range, and wallet funds.
  - Edit full name, phone number, vehicle model, and registration plate.
  - OTP verification system for forgotten password resets.

---

### 2.2 Station Owner Management Portal
- **Executive Operations Dashboard**:
  - Aggregated Key Performance Indicators:
    - **Total Monthly Revenue** with percentage increase versus previous periods.
    - **Active Charging Sessions** currently connected to the grid.
    - **Bay Utilization Gauge** displaying operational vs total charging points.
    - **Total Bookings Count**.
  - Recent customer activity feed showing live status (*Charging Now*, *Upcoming*, *Completed*).
- **Station Infrastructure CRUD**:
  - Add new charging stations specifying location coordinates, contact phone numbers, operating hours, and standard rates per kWh.
  - Toggle live status between **Online** and **Offline** to handle emergency shutdowns or grid repairs.
  - Edit station names, addresses, and pricing.
- **Bay Inventory & Maintenance Controls**:
  - View full charger inventory across owned stations.
  - Add new chargers specifying connector type, maximum output power (kW), and pricing.
  - Enable or disable chargers with mandatory maintenance justification logging (*Hardware sensor failure*, *Routine connector inspection*, *Firmware upgrade*).
- **Customer Review Moderation**:
  - Inspect driver reviews, see ratings, and submit official station owner replies to maintain high service scores.
- **Categorized Notification Center**:
  - Filter notifications between **All Updates**, **Alerts** (critical hardware offline alarms), and **Bookings** (new slot reservations and payment receipts).
  - Bulk action to mark all notifications as read in the database.

---

## 3. Complete Screen Catalog

| Screen File | Role | Primary Responsibility | Connected API Endpoints |
| :--- | :---: | :--- | :--- |
| `login_screen.dart` | Auth | Dual login for drivers and owners | `POST /api/auth/login` |
| `register_screen.dart` | Auth | New user account creation | `POST /api/auth/register` |
| `forgot_password_screen.dart` | Auth | Requests 4-digit reset OTP | `POST /api/auth/forgot-password` |
| `otp_verification_screen.dart` | Auth | Validates received 4-digit OTP | `POST /api/auth/verify-otp` |
| `reset_password_screen.dart` | Auth | Sets new account password | `POST /api/auth/reset-password` |
| `home_screen.dart` | Driver | Driver dashboard, battery stats, recent bookings | `GET /api/dashboard?role=driver` |
| `map_screen.dart` | Driver | OSM interactive map & searchable station feed | `GET /api/stations`, `POST /api/stations/favorite` |
| `station_detail_screen.dart` | Driver | Station profile, connectors, dynamic stats, navigate | `GET /api/stations/:id`, `GET /api/chargers`, `GET /api/reviews` |
| `navigation_screen.dart` | Driver | Real GPS turn-by-turn navigation via OSRM | Live GPS Stream + OSRM REST API |
| `book_slot_screen.dart` | Driver | Time slot selection & duration selector | Passes selection to checkout |
| `payment_screen.dart` | Driver | Payment method selection & booking submission | `POST /api/bookings` |
| `booking_successful_screen.dart`| Driver | Confirmed voucher with instant navigation trigger | Displays reservation data |
| `bookings_screen.dart` | Driver | Past & upcoming reservations, cancel & navigate | `GET /api/bookings`, `PATCH /api/bookings/:id/status` |
| `station_reviews_screen.dart` | Driver | Reads all station reviews & owner responses | `GET /api/reviews?station_id=:id` |
| `add_review_screen.dart` | Driver | Submits new star rating & review comment | `POST /api/reviews` |
| `profile_screen.dart` | Driver | Account summary & vehicle specs | `GET /api/users/:id` |
| `edit_profile_screen.dart` | Driver | Edits vehicle details, plate, phone, name | `PUT /api/users/:id` |
| `notifications_screen.dart` | Driver | Notification feed with mark-as-read | `GET /api/notifications`, `POST /api/notifications/mark-read` |
| `owner_dashboard_screen.dart` | Owner | Revenue metrics, bay usage gauge, activity | `GET /api/dashboard?role=owner` |
| `my_stations_screen.dart` | Owner | Manages owned stations & online toggling | `GET /api/stations?owner_id=:id` |
| `add_station_screen.dart` | Owner | Registers new charging location | `POST /api/stations` |
| `edit_station_screen.dart` | Owner | Modifies station info & per-kWh pricing | `PUT /api/stations/:id` |
| `charger_list_screen.dart` | Owner | Lists chargers for station with filter pills | `GET /api/chargers?station_id=:id` |
| `add_charger_screen.dart` | Owner | Adds new bay (CCS2, Type 2, power rating) | `POST /api/chargers` |
| `edit_charger_screen.dart` | Owner | Updates charger bay specifications | `PUT /api/chargers/:id` |
| `disable_charger_screen.dart` | Owner | Disables bay with maintenance reason | `PATCH /api/chargers/:id/status` |
| `owner_bookings_screen.dart` | Owner | Tracks incoming station reservations | `GET /api/bookings?owner_id=:id` |
| `owner_reviews_screen.dart` | Owner | Moderates customer reviews | `GET /api/reviews?owner_id=:id` |
| `reply_review_screen.dart` | Owner | Submits official station owner reply | `POST /api/reviews/:id/reply` |
| `owner_notifications_screen.dart`| Owner| Categorized alerts & booking notifications | `GET /api/notifications`, `POST /api/notifications/mark-read` |
| `owner_profile_screen.dart` | Owner | Company info, payout settings, owner profile | `GET /api/users/:id` |

---

## 4. Turn-by-Turn GPS Navigation & Routing Engine

VoltNetwork features a fully dynamic, in-app navigation experience that connects drivers from their real-world location to their chosen charging station:

```
┌─────────────────────────┐
│     Device GPS Sensor   │
└────────────┬────────────┘
             │ Geolocator.getCurrentPosition()
             ▼
┌────────────────────────────────────────────────────────┐
│              Origin: LatLng(userLat, userLng)          │
│         Destination: LatLng(stationLat, stationLng)    │
└────────────────────────────┬───────────────────────────┘
                             │
                             ▼
┌────────────────────────────────────────────────────────┐
│        OSRM Driving API (Free Highway Network)         │
│  router.project-osrm.org/route/v1/driving/{coords}     │
└────────────────────────────┬───────────────────────────┘
                             │
                             ▼
┌────────────────────────────────────────────────────────┐
│                     RouteResult                        │
│  • points: Polyline coordinates of highway route       │
│  • distanceKm: Accurate driving distance               │
│  • durationMinutes: Real-world driving duration        │
│  • nextInstruction: Maneuver steps (e.g. Turn Left)    │
└────────────────────────────┬───────────────────────────┘
                             │
                             ▼
┌────────────────────────────────────────────────────────┐
│             NavigationScreen (Flutter Map)             │
│  • Live blue pulsating marker at driver position       │
│  • Dark green destination marker at charging station   │
│  • Thick highlighted route polyline                    │
│  • Floating ETA card & top turn-by-turn banner         │
│  • Dynamic step updates when entering waypoint radii   │
│  • Auto-rerouting loop running every 30 seconds        │
│  • Arrival detector (triggers at distance < 50 meters) │
└────────────────────────────────────────────────────────┘
```

---

## 5. Cryptographic JWT Authentication Architecture

All protected endpoints enforce JSON Web Token authentication signed with the **HMAC-SHA256 (`HS256`)** algorithm:

- **Secret Key**: `voltnetwork_ujjwal_super_secret_jwt_key_2026`
- **Token Validity**: `7 days` (`JWT_EXPIRES_IN=7d`)
- **Standard Claims**:
  ```json
  {
    "id": 1,
    "email": "ujwal@mku.ac.in",
    "role": "driver",
    "name": "Ujjwal Ramani",
    "iss": "voltnetwork-api",
    "aud": "voltnetwork-app",
    "sub": "1",
    "iat": 1795930140,
    "exp": 1796534940
  }
  ```

### Flexible Multi-Source Header Extraction
Tokens are accepted across any of the following channels:
1. `Authorization: Bearer <token>`
2. `authorization: bearer <token>` (case-insensitive)
3. `x-access-token: <token>`
4. Query parameter `?token=<token>` (useful for WebSocket/Swagger/downloads)
5. Raw token string starting with `eyJ...`

### Client-Side Auto-Refresh Interceptor
The Flutter [api_service.dart](file:///D:/ev_charging/lib/services/api_service.dart) implements an automatic retry interceptor:
```dart
if (response.statusCode == 401 && SessionManager.currentUser != null) {
  final newToken = await _refreshAuthToken();
  if (newToken != null) {
    // Automatically retries the original request with the fresh token!
    return get(path);
  }
}
```

---

## 6. Full Database Schema & Entity Relationships

The MySQL database is named **`ujjwal`**.

### 6.1 Relational Schema & Tables

#### 1. `users`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Unique user identifier |
| `name` | `VARCHAR(120)` | `NOT NULL` | Full legal name |
| `email` | `VARCHAR(160)` | `NOT NULL`, `UNIQUE` | Unique email for login |
| `phone` | `VARCHAR(30)` | Default `+91 98765 43210` | Contact phone number |
| `password_hash` | `VARCHAR(255)` | `NOT NULL` | Bcrypt salted hash (10 rounds) |
| `role` | `ENUM('driver', 'owner')` | Default `'driver'` | User access portal |
| `company_name` | `VARCHAR(160)` | Nullable | Business entity for owners |
| `vehicle_name` | `VARCHAR(120)` | Default `'Tesla Model 3 Long Range'` | EV model description |
| `vehicle_plate` | `VARCHAR(40)` | Default `'EV-8492-CA'` | License registration number |
| `battery_percent` | `INT` | Default `78` | Current simulated battery |
| `range_km` | `INT` | Default `342` | Estimated driving range |
| `wallet_balance` | `DECIMAL(10,2)` | Default `1850.00` | Account funds balance |
| `created_at` | `DATETIME` | Default `CURRENT_TIMESTAMP` | Account creation timestamp |

#### 2. `stations`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Unique station identifier |
| `owner_id` | `INT` | Foreign Key (`users.id`) | Station owner reference |
| `name` | `VARCHAR(160)` | `NOT NULL` | Display name of the station |
| `address` | `VARCHAR(255)` | `NOT NULL` | Physical street address |
| `latitude` | `DECIMAL(10,7)` | `NOT NULL` | Geo latitude coordinate |
| `longitude` | `DECIMAL(10,7)` | `NOT NULL` | Geo longitude coordinate |
| `rating` | `DECIMAL(3,1)` | Default `4.8` | Average aggregate rating |
| `reviews_count` | `INT` | Default `0` | Total reviews submitted |
| `price_per_kwh` | `DECIMAL(6,2)` | Default `18.00` | Price in INR per kWh consumed |
| `is_online` | `TINYINT(1)` | Default `1` | Station operational toggle |
| `status` | `VARCHAR(40)` | Default `'Open'` | Human-readable status label |
| `type_badge` | `VARCHAR(80)` | Default `'DC Fast • CCS2'` | Charger category banner |
| `category` | `VARCHAR(60)` | Default `'Fast Charging'` | Filter categorization |
| `image_url` | `VARCHAR(255)` | Nullable | Asset or remote banner image |

#### 3. `chargers`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Charger bay identifier |
| `station_id` | `INT` | Foreign Key (`stations.id`) | Host charging station |
| `name` | `VARCHAR(100)` | `NOT NULL` | Bay name (e.g. `Bay 01 - DC Fast`) |
| `connector_type`| `VARCHAR(60)` | Default `'CCS2'` | Connector plug standard |
| `power_kw` | `INT` | Default `120` | Power output in Kilowatts |
| `price_per_kwh` | `DECIMAL(6,2)` | Default `18.00` | Price per kWh for this bay |
| `status` | `VARCHAR(40)` | Default `'available'` | `available`, `busy`, `offline` |
| `is_enabled` | `TINYINT(1)` | Default `1` | Operational state |
| `disable_reason`| `VARCHAR(255)` | Nullable | Justification when disabled |

#### 4. `bookings`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Reservation identifier |
| `booking_code` | `VARCHAR(40)` | `NOT NULL`, `UNIQUE` | Human reference (e.g. `VN-2026-1024`) |
| `user_id` | `INT` | Foreign Key (`users.id`) | Driver who booked slot |
| `station_id` | `INT` | Foreign Key (`stations.id`) | Target charging station |
| `charger_id` | `INT` | Foreign Key (`chargers.id`) | Allocated charging point |
| `vehicle_info` | `VARCHAR(100)` | Nullable | Car model at time of booking |
| `booking_date` | `DATE` | `NOT NULL` | Scheduled charging date |
| `time_slot` | `VARCHAR(50)` | `NOT NULL` | Slot window (e.g. `08:30 AM`) |
| `duration_minutes`| `INT` | Default `45` | Reserved charging duration |
| `estimated_cost`| `DECIMAL(8,2)` | Default `320.00` | Total cost in INR |
| `status` | `VARCHAR(40)` | Default `'Upcoming'` | `Upcoming`, `Charging Now`, `Completed`, `Cancelled` |

#### 5. `payments`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Transaction identifier |
| `booking_id` | `INT` | Foreign Key (`bookings.id`) | Associated reservation |
| `user_id` | `INT` | Foreign Key (`users.id`) | Driver making payment |
| `amount` | `DECIMAL(8,2)` | `NOT NULL` | Amount debited |
| `payment_method`| `VARCHAR(50)` | Default `'UPI'` | `UPI`, `Card`, `Wallet` |
| `transaction_ref`| `VARCHAR(80)` | `NOT NULL`, `UNIQUE` | Bank or gateway reference |
| `status` | `VARCHAR(30)` | Default `'Successful'` | Payment completion status |

#### 6. `reviews`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Review identifier |
| `station_id` | `INT` | Foreign Key (`stations.id`) | Target charging station |
| `user_id` | `INT` | Foreign Key (`users.id`) | Review author |
| `rating` | `INT` | `NOT NULL` (1 to 5) | Star rating score |
| `comment` | `TEXT` | `NOT NULL` | Written driver review |
| `owner_reply` | `TEXT` | Nullable | Official station owner response |
| `reply_date` | `DATETIME` | Nullable | Timestamp of owner reply |

#### 7. `notifications`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Notification identifier |
| `user_id` | `INT` | Foreign Key (`users.id`) | Recipient user |
| `title` | `VARCHAR(160)` | `NOT NULL` | Headline banner |
| `message` | `TEXT` | `NOT NULL` | Notification body |
| `type` | `VARCHAR(40)` | Default `'system'` | `alert`, `booking`, `payment`, `system` |
| `is_read` | `TINYINT(1)` | Default `0` | Read state tracker |

#### 8. `favorites`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | Favorite bookmark identifier |
| `user_id` | `INT` | Foreign Key (`users.id`) | User who bookmarked |
| `station_id` | `INT` | Foreign Key (`stations.id`) | Bookmarked station |

#### 9. `password_otps`
| Column | Type | Attributes | Description |
| :--- | :--- | :--- | :--- |
| `id` | `INT` | Primary Key, Auto Increment | OTP record identifier |
| `email` | `VARCHAR(160)` | `NOT NULL` | Target email address |
| `otp_code` | `VARCHAR(10)` | `NOT NULL` | 4-digit numeric code |
| `expires_at` | `DATETIME` | `NOT NULL` | 10-minute expiry window |
| `is_used` | `TINYINT(1)` | Default `0` | One-time usage flag |

---

### 6.2 Gujarat Charging Infrastructure Coverage

The seed database initializes 24+ EV stations across Gujarat:

| Station Name | City / Location | Coordinates | Connectors | Rate |
| :--- | :--- | :---: | :--- | :---: |
| **VoltHub SG Highway** | SG Highway, Ahmedabad | `23.0225, 72.5714` | 8x CCS2 150 kW | ₹18/kWh |
| **GreenGrid Kalawad Road** | Kalawad Road, Rajkot | `22.3039, 70.8022` | 6x CCS2 120 kW | ₹17/kWh |
| **Highway Express Hub** | Rajkot-Ahmedabad Highway (Limbdi) | `22.5600, 71.8000` | 12x CCS2 150 kW | ₹19/kWh |
| **Surat Ring Road Station** | Ring Road, Surat | `21.1702, 72.8311` | 8x CCS2 120 kW | ₹18/kWh |
| **Alkapuri EV Central** | Alkapuri, Vadodara | `22.3072, 73.1812` | 6x CCS2 100 kW | ₹17/kWh |
| **Infocity Green Charge** | Infocity, Gandhinagar | `23.2156, 72.6369` | 10x CCS2 150 kW | ₹16/kWh |
| **Bhavnagar Port Hub** | Port Road, Bhavnagar | `21.7645, 72.1519` | 4x CCS2 60 kW | ₹17/kWh |
| **Jamnagar Reliance Highway**| Highway Corridor, Jamnagar | `22.4707, 70.0577` | 6x CCS2 120 kW | ₹18/kWh |

---

## 7. Complete REST API Specification (OpenAPI 3.0)

Swagger UI is hosted live at **`http://localhost:3000/api-docs`**.

### Authentication Endpoints

#### `POST /api/auth/login`
- **Description**: Authenticate driver or station owner.
- **Request Body**:
  ```json
  {
    "email": "ujwal@mku.ac.in",
    "password": "password123",
    "role": "driver"
  }
  ```
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "message": "Login successful.",
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "token_type": "Bearer",
    "expires_in": "7d",
    "data": {
      "id": 1,
      "name": "Ujjwal Ramani",
      "email": "ujwal@mku.ac.in",
      "role": "driver",
      "vehicle_name": "Tesla Model 3 Long Range",
      "wallet_balance": 1850.0
    }
  }
  ```

#### `POST /api/auth/register`
- **Description**: Create new account.
- **Request Body**:
  ```json
  {
    "name": "Alex Rivera",
    "email": "alex.rivera@volthub.com",
    "password": "password123",
    "role": "owner",
    "company_name": "VoltHub Networks",
    "phone": "+91 98765 00000"
  }
  ```

#### `GET /api/auth/me` *(Protected)*
- **Header**: `Authorization: Bearer <token>`
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "id": 1,
      "name": "Ujjwal Ramani",
      "email": "ujwal@mku.ac.in",
      "role": "driver"
    }
  }
  ```

#### `GET /api/auth/verify-token` *(Protected)*
- **Header**: `Authorization: Bearer <token>`
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "message": "JWT token is valid.",
    "data": {
      "valid": true,
      "token_payload": { "id": 1, "email": "ujwal@mku.ac.in", "role": "driver" }
    }
  }
  ```

#### `POST /api/auth/token`
- **Description**: Issues a refreshed JWT token given authenticated user context or verified user email.

---

### Dashboard Endpoints

#### `GET /api/dashboard?role=driver&user_id=1` *(Protected)*
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "user": { "name": "Ujjwal Ramani", "battery_percent": 78, "range_km": 342, "wallet_balance": 1850.0 },
      "active_booking": { "id": 4, "booking_code": "VN-2026-1042", "station_name": "VoltHub SG Highway", "time_slot": "08:30 AM" },
      "nearby_stations": [ ... ],
      "unread_notifications": 2
    }
  }
  ```

#### `GET /api/dashboard?role=owner&user_id=3` *(Protected)*
- **Response `200 OK`**:
  ```json
  {
    "success": true,
    "data": {
      "owner": { "name": "Alex Rivera", "company_name": "VoltHub Networks" },
      "metrics": {
        "total_revenue": 14280.50,
        "total_bookings": 184,
        "active_sessions": 3,
        "available_bays": 7,
        "total_bays": 12
      },
      "recent_bookings": [ ... ],
      "unread_notifications": 4
    }
  }
  ```

---

### Stations Endpoints

#### `GET /api/stations`
- **Query Params**: `owner_id`, `user_id`, `category`, `search`
- **Response `200 OK`**: Returns array of stations with calculated available chargers, online status, and distance labels.

#### `GET /api/stations/:id`
- **Response `200 OK`**: Returns station details, nested `chargers_list`, and recent `reviews_list`.

#### `POST /api/stations/favorite` *(Protected)*
- **Request Body**: `{ "user_id": 1, "station_id": 2 }`
- **Response `200 OK`**: `{ "success": true, "data": { "is_favorite": true } }`

---

### Bookings Endpoints

#### `GET /api/bookings` *(Protected)*
- **Query Params**: `status` (`Upcoming`, `Charging Now`, `Completed`, `Cancelled`)
- **Response `200 OK`**: Returns list of bookings with station names, addresses, and geo coordinates for direct GPS navigation.

#### `POST /api/bookings` *(Protected)*
- **Request Body**:
  ```json
  {
    "user_id": 1,
    "station_id": 2,
    "booking_date": "2026-11-29",
    "time_slot": "09:00 AM",
    "duration_minutes": 45,
    "estimated_cost": 340.00,
    "payment_method": "UPI",
    "vehicle_info": "Tesla Model 3"
  }
  ```
- **Response `201 Created`**:
  ```json
  {
    "success": true,
    "message": "Booking confirmed!",
    "data": {
      "id": 15,
      "booking_code": "VN-2026-8492",
      "transaction_ref": "TXN-VN-482910"
    }
  }
  ```

---

## 8. Directory Structure & Codebase Organization

The repository is structured into distinct frontend and backend directories:
- `backend/`: Standard Node.js Express MVC pattern. Controllers handle HTTP request/response lifecycles, Models execute parametrized SQL queries against MySQL connection pools, and Middleware handles authentication and CORS.
- `lib/`: Flutter client structured by feature screens (`lib/screens/`), station owner administration (`lib/screens/owner/`), cross-cutting services (`lib/services/`), design system tokens (`lib/theme/`), and shared widgets (`lib/widgets/`).

---

## 9. Installation, Setup & Deployment Guide

### 9.1 Prerequisites
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.20.0 or higher)
- [Node.js](https://nodejs.org/) (14.x or higher)
- [MySQL Server](https://dev.mysql.com/downloads/mysql/) (5.7 or higher, via standalone, Laragon, or XAMPP)
- Git CLI

---

### 9.2 Database Setup
1. Start your local MySQL service on default port `3306`.
2. Connect using your MySQL client:
   ```bash
   mysql -u root -p
   ```
3. Create the database:
   ```sql
   CREATE DATABASE IF NOT EXISTS `ujjwal` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
   ```
4. Import the provided schema:
   ```bash
   mysql -u root ujjwal < D:\xampp\htdocs\ev_api\schema.sql
   ```

---

### 9.3 Backend Server Configuration
1. Navigate to the backend directory:
   ```bash
   cd D:\ev_charging\backend
   ```
2. Verify your `.env` file configuration:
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
3. Install backend dependencies:
   ```bash
   npm install
   ```
4. Run the automated JWT verification suite:
   ```bash
   node test-jwt.js
   ```
5. Start the server:
   ```bash
   npm run dev
   # Or on Windows, double-click start-backend.bat
   ```
   *Server will listen on `http://localhost:3000` with Swagger available at `/api-docs`.*

---

### 9.4 Flutter Mobile Client Setup
1. Return to the root Flutter directory:
   ```bash
   cd D:\ev_charging
   ```
2. Fetch dependencies:
   ```bash
   flutter pub get
   ```
3. Verify zero analysis errors:
   ```bash
   flutter analyze --no-fatal-infos --no-fatal-warnings
   ```
4. Launch on your chosen target:
   ```bash
   # Android Emulator (points automatically to 10.0.2.2:3000)
   flutter run -d emulator-5554

   # Chrome Browser
   flutter run -d chrome

   # Windows Desktop
   flutter run -d windows
   ```

---

## 10. Testing & Verification Suite

### Automated Backend Test Suite
Run the included test script to verify cryptographic token creation, claim decoding, header parsing, and expiration handling:
```bash
node backend/test-jwt.js
```
Expected output:
```text
================================================================
       VoltNetwork Real JWT Verification Test Suite
================================================================
Configured JWT_SECRET : voltnetwork_ujjwal_super_secret_jwt_key_2026
Configured JWT_ISSUER : voltnetwork-api
Configured AUDIENCE   : voltnetwork-app
----------------------------------------------------------------
  [PASS] #1  Token generated as non-empty string starting with eyJ
  [PASS] #2  Decoded payload has correct user id
  [PASS] #3  Decoded payload has correct email
  [PASS] #4  Decoded payload has correct role
  [PASS] #5  Decoded payload has correct name
  [PASS] #6  Decoded payload has issuer claim
  [PASS] #7  Decoded payload has audience claim
  [PASS] #8  Decoded payload has subject claim
  [PASS] #9  Token has future expiration date
  [PASS] #10 Tampered/Wrong secret token is strictly rejected
  [PASS] #11 Authorization: Bearer <token> accepted by middleware
  [PASS] #12 authorization: bearer <token> (lowercase) accepted
  [PASS] #13 x-access-token header accepted
  [PASS] #14 Query parameter ?token= accepted
  [PASS] #15 Raw token in Authorization header accepted
  [PASS] #16 Missing token returns 401 status
  [PASS] #17 Missing token returns NO_TOKEN code
  [PASS] #18 Malformed token returns 401 status
  [PASS] #19 Malformed token returns INVALID_TOKEN code
  [PASS] #20 optionalAuth populates req.user when valid token present
  [PASS] #21 optionalAuth does not fail when token absent
----------------------------------------------------------------
Results: 21 / 21 tests passed.
STATUS: REAL JWT SYSTEM IS 100% PERFECT AND FULLY OPERATIONAL!
```

### Static Analysis
```bash
flutter analyze --no-fatal-infos --no-fatal-warnings
# Exit code 0 (46 warnings/infos, 0 errors)
```

---

## 11. Pre-Configured Demo Credentials

All seed accounts are initialized with the default password: **`password123`**

| Portal | Email | Password | Role | Features Available |
| :--- | :--- | :--- | :---: | :--- |
| **Driver Portal** | `ujwal@mku.ac.in` | `password123` | `driver` | Tesla Model 3, live GPS routing, slot bookings, reviews |
| **Driver Portal** | `driver@voltnetwork.com` | `password123` | `driver` | Hyundai Ioniq 5, active booking tests |
| **Station Owner** | `alex.rivera@volthub.com`| `password123` | `owner` | VoltHub Networks operator, revenue analytics, charger controls |

---

## 12. Troubleshooting & FAQ

#### Q: Getting `connect ECONNREFUSED 127.0.0.1:3306` on backend start?
- Ensure your MySQL server service is active. If using Laragon, verify that MySQL is started from the Laragon panel, or start it via:
  ```powershell
  Start-Process -FilePath "C:\laragon\bin\mysql\mysql-5.7.24-win32\bin\mysqld.exe" -ArgumentList "--defaults-file=C:\laragon\bin\mysql\mysql-5.7.24-win32\my.ini" -WindowStyle Hidden
  ```

#### Q: Android emulator cannot reach the backend API?
- Android emulators run inside a virtual network where `localhost` points to the emulator itself. The app automatically detects Android and uses `http://10.0.2.2:3000/api` to communicate with the host machine.

#### Q: How do I test the API with Swagger?
- Start the backend and open `http://localhost:3000/api-docs`. Click the **Authorize** button at the top right, login via `/api/auth/login` to obtain your token, and paste it into the dialog to execute protected queries.

---

## 13. License & Authorship

Distributed under the **MIT License**. See `LICENSE` for details.

Developed with 💚 for clean electric mobility by the **VoltNetwork Team**.
