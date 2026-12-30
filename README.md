# AccessMap

**AccessMap** is a public accessibility and obstacle reporting platform built with Flutter and Firebase.

> Tagline: *Making Public Spaces Accessible.*
## Domain

**AccessMap**

## Problem Description & Solution

An accessibility obstacle reporter for public spaces. Users photograph broken ramps, blocked footpaths, missing tactile paving or out-of-order lifts with their location, and the app sends the report to the responsible authority, tracks its status publicly and shows a city-wide fix-rate board. Does not plan routes or travel.

## Application Outcome / Use

Accessibility barriers such as broken ramps or blocked footpaths are reported to the responsible authority with photos and location. Public status tracking and a fix-rate board push for real improvements.

## 1. Project Introduction

AccessMap helps citizens report accessibility barriers in public spaces so responsible authorities can act on them. Citizens can submit reports with photos and GPS coordinates, track progress, and view community-wide improvements. Authorities manage assigned reports, and administrators oversee departments, users, assignments, and performance analytics.

**Domain:** Public Accessibility and Obstacle Reporting  
**Application Type:** Android and Web Application (Flutter)  
**Backend:** Firebase (Authentication, Cloud Firestore, Firebase Storage)

## 2. Problem Statement

Public spaces often contain accessibility barriers such as broken ramps, blocked footpaths, missing tactile paving, damaged accessible crossings, and out-of-order lifts. These issues are difficult to report, track, and resolve transparently. Citizens lack a simple channel to notify authorities, and authorities lack a centralized system to manage and prioritize fixes.

## 3. Proposed Solution

AccessMap provides a role-based mobile/web platform where:
- Citizens report barriers with photo evidence and GPS location.
- Authorities receive assigned reports, update status, and add resolution comments.
- Administrators manage departments, users, assignments, and monitor fix-rate analytics.
- The public can view community reports, a map of obstacles, and a city-wide fix-rate leaderboard.

AccessMap is **not** a navigation app. It does not provide route planning, directions, or shortest paths.

## 4. Application Features

### Citizen
- Register/login (citizen role auto-assigned)
- Report accessibility barriers with title, description, category, photo, GPS
- Camera/gallery image upload with validation
- GPS capture with manual coordinate correction
- View "My Reports" with search and status filters
- Public community report feed with category/status filters
- Report details with status history
- In-app notifications
- Profile editing
- Interactive accessibility map (markers by status)
- City-wide fix-rate leaderboard

### Authority
- Authority dashboard with assigned report stats
- View assigned reports (by department/assignment)
- Update report status: Pending â†’ In Progress â†’ Fixed
- Add resolution comments
- View report history

### Admin
- Admin dashboard with real-time statistics
- Department management (create/edit/activate)
- Report assignment to departments and authorities
- User management (search, filter, activate/deactivate)
- Create authority accounts
- Assign/revoke roles (trusted admin action)
- View all reports, map, leaderboard, notifications

## 5. User Roles

| Role | Capabilities |
|---|---|
| **CITIZEN** | Submit and track own reports, view public feed/map/leaderboard |
| **AUTHORITY** | View and update reports assigned to their department/assignment |
| **ADMIN** | Full access: users, departments, assignments, all reports, analytics |

**Security note:** Public registration always creates a `CITIZEN` account. Authority/Admin roles are assigned only through admin-managed flows. Firestore rules enforce role checks; client-side hiding is not the only control.

## 6. Technology Stack

- **Frontend:** Flutter (Dart)
- **Backend:** Firebase
- **Authentication:** Firebase Authentication (Email/Password)
- **Database:** Cloud Firestore
- **Storage:** Firebase Storage
- **Maps:** flutter_map + OpenStreetMap tiles (no Google Maps API key required)
- **State management:** Provider
- **Other packages:** image_picker, geolocator, intl, uuid, shared_preferences

## 7. Architecture

```
lib/
  main.dart
  firebase_options.dart          # Placeholder - replace with FlutterFire config
  authentication/
    auth_gate.dart               # Role-based routing
  models/
    user_model.dart
    report_model.dart
    department_model.dart
    notification_model.dart
  services/
    auth_service.dart
    firestore_service.dart
    storage_service.dart
    location_service.dart
  providers/
    auth_provider.dart
  repositories/                  # Reserved for future repository abstractions
  screens/
    common/                      # Splash, onboarding, report details, map, leaderboard, notifications
    auth/                        # Login, register, forgot password
    citizen/                     # Home, submit report, my reports, feed, profile
    authority/                   # Authority dashboard
    admin/                       # Admin dashboard, users, departments, assignments
  widgets/                       # Reusable UI components
  utilities/                     # Constants, validators, helpers
  theme/                         # Colors and theme
```

## 8. Firebase Configuration

> **Important:** This repository does **not** include real Firebase credentials. Cloud features will not work until Firebase is configured.

### Setup steps

1. Create a Firebase project at [Firebase Console](https://console.firebase.google.com/).
2. Enable **Authentication** â†’ Sign-in method â†’ **Email/Password**.
3. Create a **Cloud Firestore** database.
4. Enable **Firebase Storage**.
5. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```
6. Configure the app (generates real `lib/firebase_options.dart`):
   ```bash
   flutterfire configure
   ```
7. For Android, place the generated `google-services.json` in `android/app/`.
8. Deploy security rules (recommended):
   ```bash
   firebase deploy --only firestore:rules
   firebase deploy --only storage
   ```
   Rules files are included: `firestore.rules` and `storage.rules`.
9. (Recommended) Create Firestore indexes if prompted by the console for filtered queries.

### Firestore collections

- `users` â€” user profiles (uid, name, email, phone, role, isActive, departmentId, departmentName, createdAt)
- `reports` â€” accessibility reports (see data model below)
- `reports/{id}/statusHistory` â€” status change history
- `reports/{id}/assignmentHistory` â€” assignment history
- `departments` â€” departments
- `notifications` â€” in-app notifications

### Report data model

Each report contains:
- Report ID (document ID)
- Citizen ID / Citizen name
- Title, Description, Category
- Image URL (Firebase Storage)
- Latitude, Longitude, Address note
- Submission timestamp
- Status: `PENDING` | `IN_PROGRESS` | `FIXED`
- Assigned department (id/name)
- Assigned authority (id/name)
- Resolution comments
- Last updated by / updated timestamp

## 9. Installation Instructions

### Prerequisites
- Flutter SDK (3.3+ / Dart 3.3+)
- Android Studio / VS Code with Flutter & Dart extensions
- A Firebase project (for cloud features)
- Chrome (for web) or Android emulator/device

### Install
```bash
cd access_map
flutter pub get
```

## 10. Execution Commands

```bash
# Run on web
flutter run -d chrome

# Run on Android
flutter run -d android

# Build web
flutter build web

# Build Android APK
flutter build apk --release

# Analyze
flutter analyze

# Test
flutter test
```

## 11. Screenshots

_Add screenshots here after running the app:_

- [ ] Splash Screen
- [ ] Onboarding Screens
- [ ] Login / Register
- [ ] Citizen Home Dashboard
- [ ] Report Submission
- [ ] Report Details
- [ ] My Reports
- [ ] Community Feed
- [ ] Accessibility Map
- [ ] Leaderboard
- [ ] Authority Dashboard
- [ ] Admin Dashboard
- [ ] Department Management
- [ ] User Management
- [ ] Report Assignment

## 12. Security Notes

- Public registration hardcodes `CITIZEN` role in client and is enforced by Firestore rules.
- Admin/Authority privileges must be granted by admin through trusted operations.
- Firestore rules restrict report creation/status updates/role changes.
- For production, move privileged role assignment and notification fan-out to Cloud Functions (Admin SDK) for stronger guarantees.
- Do not commit real Firebase keys or service account credentials.

## 13. Demo Mode (No Firebase)

For a quick UI demo without Firebase setup:

`ash
flutter run -d chrome --dart-define=DEMO_MODE=true
`

Or run normally without Firebase config and click **"Open UI Demo (no Firebase)"** on the config screen.

Demo mode uses in-memory sample data (no real auth/database/storage). Use Firebase mode for real functionality.

## 14. Known Limitations / Demo Notes

- `lib/firebase_options.dart` contains placeholders. Run `flutterfire configure` before running.
- Without Firebase config, the app shows a configuration-required screen (by design).
- Authority account creation uses a secondary Firebase Auth instance (client-side). For production, use a Cloud Function with Admin SDK.
- Notification delivery is in-app (Firestore-based), not push notifications.
- Map uses OpenStreetMap tiles (no API key). An internet connection is required for tiles.

## 15. Task Checklist

- [x] Task 01 â€“ Project initialization
- [x] Task 02 â€“ Application design system
- [x] Task 03 â€“ Splash screen
- [x] Task 04 â€“ Onboarding
- [x] Task 05 â€“ Authentication interface
- [x] Task 06 â€“ Firebase integration (services + config placeholders + setup docs)
- [x] Task 07 â€“ User registration (CITIZEN only)
- [x] Task 08 â€“ Login and session management
- [x] Task 09 â€“ Role-based access control (AuthGate + rules)
- [x] Task 10 â€“ Citizen home dashboard
- [x] Task 11 â€“ Report submission form
- [x] Task 12 â€“ Camera and image upload
- [x] Task 13 â€“ GPS location
- [x] Task 14 â€“ Report database (Firestore model/service)
- [x] Task 15 â€“ Report details screen
- [x] Task 16 â€“ My Reports
- [x] Task 17 â€“ Public report feed
- [x] Task 18 â€“ Citizen profile
- [x] Task 19 â€“ Authority dashboard
- [x] Task 20 â€“ Authority report management
- [x] Task 21 â€“ Admin dashboard
- [x] Task 22 â€“ Department management
- [x] Task 23 â€“ Report assignment
- [x] Task 24 â€“ User management
- [x] Task 25 â€“ Interactive accessibility map
- [x] Task 26 â€“ City-wide fix-rate leaderboard
- [x] Task 27 â€“ Notification system (in-app)
- [x] Task 28 â€“ Search and filter system
- [x] Task 29 â€“ Testing and security (static review + rules; runtime testing requires Flutter/Firebase config)
- [x] Task 30 â€“ Final polish and documentation

## 16. Final Project Completion Report

### What was built
A complete AccessMap Flutter project was created from scratch with:
- Full folder structure and platform scaffolding (Android/Web)
- Design system and reusable widgets
- Splash + onboarding + auth flows
- Firebase service layer (Auth, Firestore, Storage, Location)
- Role-based routing (Citizen/Authority/Admin)
- Citizen reporting flow with image upload and GPS
- Public feed, map, leaderboard, notifications
- Authority and admin dashboards with management screens
- Firestore/Storage security rules
- Detailed README

### Files modified/created (major)
- `pubspec.yaml`, `analysis_options.yaml`, `lib/main.dart`, `lib/firebase_options.dart`
- `lib/theme/*`, `lib/utilities/*`, `lib/widgets/*`
- `lib/models/*`, `lib/services/*`, `lib/providers/*`, `lib/authentication/*`
- `lib/screens/common/*`, `lib/screens/auth/*`, `lib/screens/citizen/*`, `lib/screens/authority/*`, `lib/screens/admin/*`
- `android/*` minimal scaffold, `web/*` scaffold
- `firestore.rules`, `storage.rules`, `README.md`

### How to verify
1. Install Flutter SDK.
2. Run `flutter pub get` in `access_map/`.
3. Run `flutterfire configure` and add real Firebase config.
4. Run `flutter analyze` and `flutter run -d chrome` (or Android).
5. Create a citizen account, submit a report, then use an admin account to assign/manage it.

### Security/testing note
Runtime compilation and Firebase-backed end-to-end tests could not be executed in this environment because Flutter/Dart SDKs are not installed and Firebase credentials are not configured. The code was structured for real Firebase use and includes security rules and validation. Configure Firebase and run `flutter analyze`/`flutter test`/manual flows before demonstration.

