# 💊 HealthTrack (Offline / Isar Edition)

A fully offline Flutter health monitoring app. No Firebase, no internet, no account needed.
All data lives on the user's device using **Isar** — a fast, type-safe local database built for Flutter.

---

## ✨ Features

| Feature | Details |
|---|---|
| 📱 100% Offline | No internet or account required — ever |
| 🆕 First-launch setup | One-time name + age profile screen |
| 💊 Medications | Add, toggle, delete with daily reminders |
| 🔔 Notifications | Exact daily alarms via `flutter_local_notifications` |
| ❤️ Vitals Logging | Blood pressure & blood sugar with status colours |
| 🎨 7 Themes | Dark, Light, AMOLED, Ocean, Sunset, Forest, Rose |
| 📊 Reports | Weekly & monthly on-device averages |
| ⚙️ Settings | Theme picker + inline profile editor |

---

## 🗂 Project Structure

```
lib/
├── main.dart                          # App entry + AppGate (profile check)
├── models/
│   ├── user_profile_model.dart        # Isar collection — single user
│   ├── medication_model.dart          # Isar collection
│   └── vital_record_model.dart        # Isar collection + status logic
├── services/
│   ├── database_service.dart          # Isar singleton initializer
│   └── notification_service.dart      # Schedule / cancel reminders
├── providers/
│   ├── profile_provider.dart          # Profile CRUD + hasProfile gate
│   ├── medication_provider.dart       # CRUD + notification wiring
│   ├── vitals_provider.dart           # CRUD + report aggregation
│   └── theme_provider.dart            # Persisted theme (SharedPreferences)
├── screens/
│   ├── profile/
│   │   └── setup_screen.dart          # First-launch name + age form
│   ├── home/
│   │   ├── home_screen.dart           # NavigationBar shell (4 tabs)
│   │   └── dashboard_screen.dart      # Report cards + quick actions
│   ├── vitals/
│   │   ├── vitals_history_screen.dart # Colour-coded swipeable list
│   │   └── add_vital_screen.dart      # BP / Sugar form
│   ├── medication/
│   │   ├── medication_screen.dart     # Active medications list
│   │   └── add_medication_screen.dart # Name, dosage, time picker
│   └── settings/
│       └── settings_screen.dart       # Theme grid + profile editor
└── utils/
    ├── app_theme.dart                 # 7 ThemeData definitions
    └── snackbar_utils.dart            # Error & success helpers
```

---

## 🚀 Setup — 3 Steps

### Step 1 — Install Flutter dependencies

```bash
flutter pub get
```

### Step 2 — Generate Isar schema files (REQUIRED)

Isar uses code generation. Run this once after cloning:

```bash
dart run build_runner build --delete-conflicting-outputs
```

This generates three files:
- `lib/models/user_profile_model.g.dart`
- `lib/models/medication_model.g.dart`
- `lib/models/vital_record_model.g.dart`

> **Note:** These files are not included in the zip because they are generated from your
> local Dart toolchain. You must run `build_runner` before the app will compile.

### Step 3 — Run

```bash
flutter run
```

---

## 📱 First Launch Flow

```
App opens
    └─ AppGate checks: does UserProfile(id=1) exist in Isar?
           │
      No ──┤──► SetupScreen (enter name + age)
           │         └─► saves UserProfile to Isar → navigates to HomeScreen
           │
      Yes ─┤──► HomeScreen directly
```

---

## 🗄 Database: Isar

| Collection | Records | Key |
|---|---|---|
| `UserProfile` | 1 (single user) | Fixed `id = 1` |
| `Medication` | Unlimited | Auto-increment |
| `VitalRecord` | Unlimited | Auto-increment |

Data is stored in `<app_documents>/healthtrack.isar` on the device.
No sync, no backup, no cloud — the data belongs entirely to the user.

### Watching vs querying

All list screens use Isar's `.watch(fireImmediately: true)` which returns a `Stream`.
Riverpod `StreamProvider` wraps this — the UI rebuilds automatically on any DB change.

---

## 🩺 Health Status Thresholds

### Blood Pressure

| Status | Systolic | Diastolic | Colour |
|---|---|---|---|
| Normal | < 120 | AND < 80 | 🟢 |
| Elevated | 120–139 | OR 80–89 | 🟠 |
| Critical | ≥ 140 | OR ≥ 90 | 🔴 |

### Blood Sugar

| Status | Fasting | Random / Post-Meal | Colour |
|---|---|---|---|
| Normal | < 100 | < 140 | 🟢 |
| Warning | 100–125 | 140–199 | 🟠 |
| High | ≥ 126 | ≥ 200 | 🔴 |

---

## 🎨 Themes

| ID | Name | Accent |
|---|---|---|
| `dark` | 🌙 Dark | #6C63FF Purple |
| `light` | ☀️ Light | #4F8EF7 Blue |
| `amoled` | ⚫ AMOLED | #E040FB Neon Purple |
| `ocean` | 🌊 Ocean | #00BCD4 Teal |
| `sunset` | 🌅 Sunset | #FF6B35 Orange |
| `forest` | 🌿 Forest | #4CAF50 Green |
| `rose` | 🌸 Rose | #E91E8C Pink |

Theme selection is persisted via `SharedPreferences` and survives app restarts.

---

## 🔔 Notifications

- Scheduled using `zonedSchedule()` + `DateTimeComponents.time` for true daily repeats
- Unique notification IDs: `hash(medicationId-timeIndex) % 100000`
- Cancelled automatically on medication edit, deactivate, or delete
- Boot receiver in `AndroidManifest.xml` reschedules after device restart

---

## 📦 Key Dependencies

| Package | Purpose |
|---|---|
| `isar` + `isar_flutter_libs` | Local on-device database |
| `isar_generator` + `build_runner` | Schema code generation (dev only) |
| `path_provider` | Finds the app documents directory |
| `flutter_riverpod` | State management |
| `flutter_local_notifications` | Medication reminders |
| `flutter_timezone` | Timezone-aware scheduling |
| `shared_preferences` | Theme persistence |
| `intl` | Date formatting |
