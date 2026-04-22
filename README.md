# OBBS Parent App

Production-ready Parent Mobile App built with **Flutter**, connected to **FastAPI** and **Odoo**, with **Firebase Cloud Messaging (FCM)** for real-time attendance notifications.

---

# 📌 Overview

The app allows parents to:

- Receive real-time attendance notifications
- View attendance history
- Monitor multiple students in one account
- Access a dashboard summary of daily attendance

Architecture:

```text
Flutter App
   ↓
FastAPI Gateway
   ↓
Odoo (Student Information System)
   ↓
Firebase Cloud Messaging (Push Notifications)
```

---

# 🚀 Current Status

## Phase 1 — Core Infrastructure ✅

### Authentication
- Flutter → FastAPI `/api/v1/auth/login`
- FastAPI → Odoo `/api/auth/login`
- Returns:
  - access_token
  - refresh_token
  - partner_id
  - name

Securely stored in Flutter.

---

### Push Notifications
Device registration:

```http
POST /api/v1/device/register
```

Stores:

- partner_id
- fcm_token

Attendance events:

```text
Odoo → FastAPI /api/v1/notify/attendance → FCM
```

Handled:
- UnregisteredError
- InvalidArgumentError

Invalid tokens auto-delete (self-healing).

---

### Deep Linking
Notification payload:

```json
{
  "type": "attendance",
  "student_name": "...",
  "log_type": "...",
  "time": "..."
}
```

Flutter handles:
- onMessageOpenedApp
- getInitialMessage

Navigates directly to AttendancePage.

---

## Phase 2 — Secure Data APIs ✅

### Odoo Endpoints

### `/api/my/students`
Returns parent’s enrollments filtered by:

- logged-in user
- active school year

---

### `/api/my/attendance`

Supports:

- pagination
- optional enrollment filter

Query:

```http
GET /api/my/attendance?limit=20&offset=0&enrollment_id=386
```

---

### `/api/my/dashboard`

Returns:

```json
{
  "students": [
    {
      "id": 386,
      "name": "...",
      "grade": "...",
      "section": "...",
      "latest_attendance": {
        "attendance_datetime": "...",
        "log_type": "school_in"
      }
    }
  ],
  "summary": {
    "total_students": 1,
    "present_today": 1,
    "absent_today": 0
  }
}
```

---

### Security Rules
No trust in:

```text
parent_id
```

Identity always derived from token.

Prevents cross-parent data access.

---

## Phase 3 — Flutter UI & UX ✅

## Pages
- LoginPage
- DashboardPage
- AttendancePage

---

## Dashboard
Features:
- Multi-student selector
- Attendance summary cards
- Latest attendance card
- Pull-to-refresh

---

## Attendance Page
Features:
- Infinite scroll
- Pull-to-refresh
- Human-friendly timestamps

Examples:

```text
Today, 7:38 AM
Apr 21, 7:32 PM
```

Timezone fix:

```dart
DateTime.parse("${utcString}Z").toLocal()
```

---

## Major Bugs Fixed

### Field mismatches fixed

Dashboard:

```diff
- student_name
+ name
```

```diff
- section_name
+ section
```

```diff
- enrollment_id
+ id
```

Summary:

```diff
- present
+ present_today
```

```diff
- absent
+ absent_today
```

---

### ApiService Fix

Centralized API abstraction retained:

```dart
ApiService.get(...)
ApiService.post(...)
```

Avoided broken direct HTTP calls.

---

### Added Student Filtering

```dart
int? enrollmentId
```

Used in:

```http
/attendance?enrollment_id=...
```

---

## Phase 4 — Release Preparation ✅

Completed:

- App icon
- Feature graphic
- Play Store screenshots
- Privacy Policy
- Full store description
- Release notes
- Website landing page

---

# 📂 Project Structure

```text
lib/
 ├── main.dart
 ├── screens/
 │    ├── login_page.dart
 │    ├── dashboard_page.dart
 │    └── attendance_page.dart
 │
 └── services/
      ├── api_service.dart
      ├── auth_service.dart
      ├── push_service.dart
      └── session_service.dart
```

---

# 🔧 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter

  http:
  flutter_secure_storage:
  firebase_messaging:
  intl:
```

---

# ▶ Running Locally

## Install dependencies

```bash
flutter pub get
```

---

## Run app

```bash
flutter run
```

---

## Clean rebuild

```bash
flutter clean
flutter pub get
flutter run
```

---

# 📦 Release Build

Generate app bundle:

```bash
flutter build appbundle
```

Output:

```text
build/app/outputs/bundle/release/app-release.aab
```

Upload to Google Play.

---

# 🔔 Firebase Setup

Required:

Place:

```text
android/app/google-services.json
```

Enable:

- Firebase Cloud Messaging

Register SHA-1 in Firebase console.

---

# 🌐 Website

Basic landing page includes:

- App overview
- Privacy Policy
- Contact

Can be hosted on:

- Netlify
- GitHub Pages
- Custom domain

---

# ⚠ Known Limitations

Current limitations:

- No caching
- No offline support
- No analytics
- UI not fully branded
- API schema still should be standardized

---

# 🚀 Next Phase (Phase 5 Ideas)

## Performance
- Redis caching
- Faster dashboard load

---

## Real-Time
- WebSocket attendance updates

---

## Architecture
- Riverpod or Bloc
- Typed models
- Repository pattern

---

## Features
- Date filters
- Attendance analytics
- Reports

---

# 🧠 Lessons Learned

- API contract consistency matters
- Centralized API layer prevents bugs
- UI often evolves faster than backend
- Standardized field names avoid integration failures

---

# ✅ Current Milestone

This is no longer a prototype.

This is a deployable product.

- Internal testing ready
- Closed testing ready
- Production release ready

---

# 📄 License

Private project — All rights reserved.
