# Facility Management App

A privacy-first, 100% offline-first **Facility Management** mobile application built with **Flutter** and **Dart** for Android. It helps facility administrators, committees, and individual caretakers organize facility profiles, office bearers, member contacts, yearly holidays, calendar events, and additional facility spaces—with encrypted local storage and portable encrypted backups.

---

## Table of Contents

1. [Project Overview](#2-project-overview)
2. [Features](#3-features)
3. [Technology Stack](#4-technology-stack)
4. [Application Screens](#5-application-screens)
5. [Project Folder Structure](#6-project-folder-structure)
6. [Installation Requirements](#7-installation-requirements)
7. [How to Download and Run the Project](#8-how-to-download-and-run-the-project)
8. [How to Build the APK](#9-how-to-build-the-apk)
9. [How to Use the Application](#10-how-to-use-the-application)
10. [Offline Storage and Database](#11-offline-storage-and-database)
11. [Backup and Restore Guide](#12-backup-and-restore-guide)
12. [Security and Privacy](#13-security-and-privacy)
13. [Troubleshooting](#14-troubleshooting)
14. [Future Improvements](#15-future-improvements)
15. [License](#16-license)
16. [Author](#17-author)

---

## 2. Project Overview

### What the Application Does
**Facility Manager** (`facility_management`) is an offline Android utility that centralizes day-to-day facility records in one clean, Material Design 3 interface. All records and photos stay on the user's device without requiring a cloud account or internet connection.

### Why It Was Developed
Small residential complexes, offices, clubs, and community centers often store important contacts, holiday calendars, and room details across scattered spreadsheets and chat messages. This app brings that information into a single structured, PIN-protected offline database with portable encrypted backups.

### Who Can Use It
- Facility managers and building caretakers
- Office bearers (Presidents, Secretaries, JCM Members)
- Residential welfare associations, clubs, and community centers
- Any individual who wants a private, offline facility and contact organizer

### How It Helps
- Keeps **facility details** (name, photo, description, address, contact info) visible on the dashboard.
- Organizes **office bearers** and **members** with validation and one-tap call/email shortcuts.
- Tracks **yearly holidays** (with JSON/CSV import) and **calendar events** on an interactive monthly calendar.
- Catalogs **other facilities** (meeting rooms, guest houses, libraries, or custom categories).
- Protects data behind an **encrypted SQLite database (SQLCipher)**, **PIN/biometric lock**, and **AES-256-GCM backups**.

---

## 3. Features

- **App Security Lock (PIN & Biometrics)**:
  - Mandatory 4–6 digit PIN setup on first launch (supports 4–8 digit PIN updates in Settings).
  - PINs are stored as salted **PBKDF2-HMAC-SHA256** hashes (never plaintext).
  - Optional **fingerprint / biometric unlock** via Android biometrics (`local_auth`).
  - Configurable **inactivity and background auto-lock** (`Immediate`, `1`, `2`, `5`, `10`, or `15` minutes).
- **Dashboard / Home Screen**:
  - Displays app name, configured facility name, and a live date & clock banner updating every second.
  - Shows the facility profile card, 7 quick-access module cards, upcoming events, and upcoming holidays.
- **Facility Details Management**:
  - Add, view, edit, and delete the main facility profile (name, photo from gallery, description, optional address, optional contact info).
- **Office Bearers Contact Management**:
  - Dedicated role support for **President**, **Secretary**, and **JCM Member**.
  - Stores name, mobile number, email address, and optional photo with input validation and quick **Call** / **Email** buttons.
- **Members Directory**:
  - Add, edit, delete, and search members by name, phone number, or email.
  - Includes one-tap calling and emailing; supports unlimited members (with an opt-in sample data loader that seeds 10 sample members for testing).
- **Holiday List Management**:
  - Yearly holiday directory with year selector, month filter, text search, and `Upcoming` highlighting.
  - Add, edit, and delete holidays manually, or import holidays from local `.json` / `.csv` files (`docs/sample_holidays.json` included as an example).
- **Calendar & Events Management**:
  - Interactive monthly calendar (`table_calendar`) highlighting holidays (orange dot) and events (blue dot).
  - Navigate between months or jump to any month/year, select a date to inspect entries, and add/edit/delete events with title, date, time, and description.
- **Other Facilities & Custom Categories**:
  - Includes default categories (`Meeting Room`, `Guest House`, `Sports Facility`, `Library`, `Community Hall`, `Medical Facility`, `Parking Facility`) plus **user-created custom categories**.
  - Supports photo, description, optional location, contact person, contact number, search, category filtering, and **list / grid view toggle**.
- **Offline Encrypted Database Storage**:
  - All structured data is saved locally in an encrypted SQLite database via **SQLCipher** (`sqflite_sqlcipher`).
  - Photos are stored in the app's private directory (`facility_media/`).
- **Encrypted Backup & Portable Restore**:
  - Exports all database tables, backup metadata (`manifest.json`), and stored photos into a single **AES-256-GCM** encrypted `.fmbak` ZIP archive.
  - Requires PIN/biometric verification before exporting or restoring, and confirms before overwriting current data.
  - Also supports an optional unencrypted JSON export behind a security warning dialog and authentication check.
- **Theme & Database Tools**:
  - Light theme by default, with Dark and System theme options.
  - Opt-in sample data seeder, database record counter, and authenticated "Clear All Data" option in Settings.

---

## 4. Technology Stack

| Technology / Package | Purpose in This Project |
| :--- | :--- |
| **Flutter** (`uses-material-design: true`) | Cross-platform UI toolkit used to build Material Design 3 screens and responsive layouts. |
| **Dart** (`>=3.4.0 <4.0.0`) | Programming language powering all models, repositories, services, providers, and UI widgets. |
| **SQLite + SQLCipher** (`sqflite_sqlcipher: ^3.1.0+1`) | Encrypted local relational database (`facility_secure.db`) with foreign key support for offline persistence. |
| **Provider** (`provider: ^6.1.2`) | State management (`ChangeNotifier` providers) separating UI widgets from repositories and services. |
| **Flutter Secure Storage** (`flutter_secure_storage: ^9.2.2`) | Stores the 256-bit SQLCipher database key and salted PIN hash using Android Keystore (`encryptedSharedPreferences: true`). |
| **SharedPreferences** (`shared_preferences: ^2.3.2`) | Persists non-sensitive preferences (selected theme mode, auto-lock timeout, biometric toggle, last backup timestamp). |
| **Path Provider & Path** (`path_provider: ^2.1.4`, `path: ^1.9.0`) | Resolves the app's private documents directory for storing and loading copied photos. |
| **Image Picker** (`image_picker: ^1.1.2`) | Lets users select photos from the device gallery for facilities, office bearers, and members. |
| **File Picker** (`file_picker: ^8.1.2`) | Picks `.json`/`.csv` files for holiday imports, chooses save locations for backups, and picks `.fmbak` files for restore. |
| **Table Calendar** (`table_calendar: ^3.1.2`) | Renders the interactive monthly calendar with custom markers for holidays and events. |
| **Intl** (`intl: ^0.19.0`) | Formats dates, month names, and live clock timestamps consistently. |
| **URL Launcher** (`url_launcher: ^6.3.1`) | Launches the device phone dialer (`tel:`) and email client (`mailto:`) from contact cards. |
| **Local Auth** (`local_auth: ^2.3.0`) | Provides Android biometric authentication (fingerprint / device biometrics) for app unlock and sensitive actions. |
| **Cryptography** (`cryptography: ^2.7.0`) | Implements **PBKDF2-HMAC-SHA256** key/PIN derivation and **AES-256-GCM** backup encryption/decryption. |
| **Archive** (`archive: ^3.6.1`) | Encodes and decodes ZIP archives containing `manifest.json`, `data.json`, and `media/` photos inside `.fmbak` backups. |
| **UUID** (`uuid: ^4.5.1`) | Generates unique filenames when copying photos into private app storage. |
| **Flutter Lints** (`flutter_lints: ^4.0.0`) | Enforces static analysis rules configured in `analysis_options.yaml`. |

---

## 5. Application Screens

| Screen | File | Purpose |
| :--- | :--- | :--- |
| **Lock / PIN Setup Screen** | `lib/ui/screens/lock_screen.dart` | Prompts first-time users to create a 4–6 digit PIN (and optional biometrics), and locks subsequent sessions. |
| **Main Navigation Shell** | `lib/ui/screens/main_shell.dart` | Hosts the 5-tab Material 3 bottom navigation bar (`Home`, `Directory`, `Calendar`, `Facilities`, `Settings`) and tracks touch activity for auto-lock. |
| **Home Dashboard** | `lib/ui/screens/dashboard_screen.dart` | Shows app & facility title, live date/time, facility profile card, 7 quick-access cards, and upcoming events/holidays. |
| **Facility Details & Form** | `lib/ui/screens/facility/facility_detail_screen.dart`, `facility_form_screen.dart` | Displays, creates, edits, and deletes the facility's name, gallery photo, description, address, and contact info. |
| **Directory Hub** | `lib/ui/screens/directory_hub_screen.dart` | Tabbed container combining **Office Bearers** and **Members** under the bottom navigation's `Directory` tab. |
| **Office Bearers & Form** | `lib/ui/screens/office_bearers/office_bearers_screen.dart`, `office_bearer_form_screen.dart` | Lists President, Secretary, and JCM Member profile cards with Call/Email shortcuts and add/edit/delete forms. |
| **Members Directory & Form** | `lib/ui/screens/members/members_directory_screen.dart`, `member_form_screen.dart` | Searchable member contact list with tap-to-call, tap-to-email, and member CRUD forms. |
| **Holiday List & Form** | `lib/ui/screens/holidays/holiday_list_screen.dart`, `holiday_form_screen.dart` | Yearly and monthly filtered holiday view with search, upcoming highlights, manual CRUD, and JSON/CSV import. |
| **Calendar & Events** | `lib/ui/screens/calendar/calendar_events_screen.dart`, `event_form_screen.dart` | Monthly calendar with holiday/event markers, date selection, month/year jump, and event add/edit/delete forms. |
| **Other Facilities** | `lib/ui/screens/other_facilities/other_facilities_screen.dart`, `other_facility_detail_screen.dart`, `other_facility_form_screen.dart` | Searchable, category-filterable list/grid of facility spaces with custom category creation and full CRUD. |
| **Backup & Restore** | `lib/ui/screens/backup/backup_restore_screen.dart` | Creates passphrase-protected AES-256 `.fmbak` backups, inspects and restores backups, and handles unencrypted JSON exports with warnings. |
| **Settings & Privacy** | `lib/ui/screens/settings/settings_screen.dart`, `privacy_policy_screen.dart` | Configures theme, PIN, biometrics, auto-lock timeout, database stats, sample data loading, data clearing, and privacy details. |

### Screenshots

Screenshots are not yet included in the repository. To add screenshots later:

1. Create a `docs/screenshots/` folder in the project root.
2. Save your PNG images there (for example: `dashboard.png`, `calendar.png`, `backup.png`).
3. Embed them in this section using standard Markdown:

```markdown
![Home Dashboard](docs/screenshots/dashboard.png)
![Calendar & Events](docs/screenshots/calendar.png)
![Backup & Restore](docs/screenshots/backup.png)
```

---

## 6. Project Folder Structure

Below is the actual folder and file layout present in this repository:

```text
facility/
├── analysis_options.yaml                 # Dart linter configuration
├── pubspec.yaml                          # Project metadata and dependencies
├── README.md                             # Project documentation
├── docs/
│   └── sample_holidays.json              # Sample JSON file for testing holiday import
├── android/
│   ├── build.gradle                      # Root Android Gradle configuration
│   ├── gradle.properties                 # Gradle JVM & AndroidX settings
│   ├── settings.gradle                   # Flutter & Android Gradle plugin loader
│   └── app/
│       ├── build.gradle                  # App module config (minSdk 23, Java 17, ProGuard)
│       ├── proguard-rules.pro            # Keep rules for SQLCipher & AndroidX Biometric
│       └── src/main/
│           ├── AndroidManifest.xml       # Permissions (USE_BIOMETRIC), queries, allowBackup=false
│           ├── kotlin/com/facility/facility_management/
│           │   └── MainActivity.kt       # FlutterFragmentActivity + FLAG_SECURE
│           └── res/
│               ├── drawable/launch_background.xml
│               ├── values/styles.xml
│               ├── values-night/styles.xml
│               └── xml/
│                   ├── backup_rules.xml
│                   └── data_extraction_rules.xml
├── lib/
│   ├── main.dart                         # App entry point and MultiProvider setup
│   ├── app.dart                          # MaterialApp, theme binding, lock gate, lifecycle observer
│   ├── core/
│   │   ├── constants/app_constants.dart  # App version, schema version, preference keys
│   │   ├── theme/app_theme.dart          # Material 3 light (blue/white) & dark themes
│   │   └── utils/
│   │       ├── date_utils.dart           # ISO date parsing & display formatting
│   │       ├── launcher_utils.dart       # tel: and mailto: intent launchers
│   │       └── validators.dart           # Form validators (required, phone, email, PIN, passphrase)
│   ├── data/
│   │   ├── database/
│   │   │   ├── database_helper.dart      # Encrypted SQLCipher open/close, counts, clear data
│   │   │   └── database_schema.dart      # SQLite table DDL, indexes, default categories
│   │   └── repositories/
│   │       ├── event_repository.dart
│   │       ├── facility_repository.dart
│   │       ├── holiday_repository.dart
│   │       ├── member_repository.dart
│   │       ├── office_bearer_repository.dart
│   │       └── other_facility_repository.dart
│   ├── models/
│   │   ├── backup_metadata.dart
│   │   ├── calendar_event.dart
│   │   ├── facility_category.dart
│   │   ├── facility_info.dart
│   │   ├── holiday.dart
│   │   ├── member.dart
│   │   ├── office_bearer.dart
│   │   └── other_facility.dart
│   ├── providers/
│   │   ├── backup_provider.dart
│   │   ├── event_provider.dart
│   │   ├── facility_provider.dart
│   │   ├── holiday_provider.dart
│   │   ├── member_provider.dart
│   │   ├── office_bearer_provider.dart
│   │   ├── other_facility_provider.dart
│   │   ├── security_provider.dart
│   │   └── theme_provider.dart
│   ├── services/
│   │   ├── auth_service.dart             # Biometric check and prompt wrapper
│   │   ├── backup_service.dart           # ZIP + AES-256-GCM backup/restore engine
│   │   ├── media_storage_service.dart    # Private internal image storage helper
│   │   ├── sample_data_service.dart      # Opt-in sample dataset seeder
│   │   └── secure_storage_service.dart   # Android Keystore DB key & PBKDF2 PIN hashing
│   └── ui/
│       ├── screens/
│       │   ├── backup/backup_restore_screen.dart
│       │   ├── calendar/
│       │   │   ├── calendar_events_screen.dart
│       │   │   └── event_form_screen.dart
│       │   ├── facility/
│       │   │   ├── facility_detail_screen.dart
│       │   │   └── facility_form_screen.dart
│       │   ├── holidays/
│       │   │   ├── holiday_form_screen.dart
│       │   │   └── holiday_list_screen.dart
│       │   ├── members/
│       │   │   ├── member_form_screen.dart
│       │   │   └── members_directory_screen.dart
│       │   ├── office_bearers/
│       │   │   ├── office_bearer_form_screen.dart
│       │   │   └── office_bearers_screen.dart
│       │   ├── other_facilities/
│       │   │   ├── other_facilities_screen.dart
│       │   │   ├── other_facility_detail_screen.dart
│       │   │   └── other_facility_form_screen.dart
│       │   ├── settings/
│       │   │   ├── privacy_policy_screen.dart
│       │   │   └── settings_screen.dart
│       │   ├── dashboard_screen.dart
│       │   ├── directory_hub_screen.dart
│       │   ├── lock_screen.dart
│       │   └── main_shell.dart
│       └── widgets/
│           ├── auth_prompt_dialog.dart
│           ├── avatar_image.dart
│           ├── confirm_delete_dialog.dart
│           ├── empty_state_view.dart
│           ├── live_date_time_banner.dart
│           ├── loading_error_view.dart
│           └── pin_keypad.dart
└── test/
    ├── models_test.dart
    ├── secure_storage_service_test.dart
    └── validators_and_dates_test.dart
```

---

## 7. Installation Requirements

Before running or building the project, install the following tools:

- **Flutter SDK** (`>= 3.22.0` recommended, with **Dart SDK `>= 3.4.0`** bundled)
- **Android Studio** (includes Android SDK and emulator tools) or **VS Code** (with Flutter & Dart extensions)
- **Android SDK** (minimum Android API **23** / Android 6.0; **Java 17** required by `android/app/build.gradle`)
- **Git** (for cloning the repository)

The Android build has been validated with **Flutter 3.41.4 / Dart 3.11.1**, **JDK 17**, **Gradle 8.11.1**, **Android Gradle Plugin 8.9.1**, and **Kotlin 2.1.0**.

### Verify Your Installation

Run these commands in a terminal or PowerShell window:

```bash
flutter --version
dart --version
flutter doctor
```

- `flutter --version` confirms Flutter is on your system `PATH`.
- `dart --version` confirms Dart SDK meets `>=3.4.0 <4.0.0`.
- `flutter doctor` checks your Android toolchain, licenses, connected devices, and IDE plugins.

### Resolving Common Setup Problems

- **Android licenses not accepted**: Run `flutter doctor --android-licenses` and accept all prompts (`y`).
- **Android SDK / cmdline-tools missing**: Open **Android Studio → Settings/Preferences → Languages & Frameworks → Android SDK → SDK Tools** and install **Android SDK Command-line Tools (latest)** and **Android SDK Platform-Tools**.
- **Java version mismatch**: Ensure JDK 17 is installed and configured (or let Android Studio's bundled JDK handle Gradle builds).

---

## 8. How to Download and Run the Project

### Step 1: Clone the repository

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
```

### Step 2: Open the project directory

```bash
cd YOUR_PROJECT_FOLDER
```

> Note: Because this repository ships custom Android security files without the generated Gradle wrapper binary (`android/gradle/wrapper/gradle-wrapper.jar`) and launcher icon mipmaps, run the following command once before building for Android if Gradle wrapper files are missing (ensure you keep the repository's existing `AndroidManifest.xml`, `MainActivity.kt`, `build.gradle`, and `res/xml/*` files):
>
> ```bash
> flutter create --platforms=android .
> ```
> If `flutter create` overwrites any manifest or Gradle file, restore them with `git checkout -- android/`.

### Step 3: Install dependencies

```bash
flutter pub get
```

### Step 4: Check available devices

```bash
flutter devices
```

### Step 5: Run the application

```bash
flutter run
```

### Running on Different Targets & IDEs

- **Android Emulator**:
  1. Open **Android Studio → Device Manager** and start an Android Virtual Device (API 23 or higher).
  2. Run `flutter devices` to confirm the emulator appears, then run `flutter run`.
- **Physical Android Phone (USB Debugging)**:
  1. On your phone, open **Settings → About phone** and tap **Build number** 7 times to enable **Developer options**.
  2. Open **Settings → System → Developer options** and turn on **USB debugging**.
  3. Connect the phone via USB and tap **Allow** on the USB debugging authorization prompt.
  4. Verify with `flutter devices` and launch using `flutter run`.
- **VS Code**:
  1. Open the project folder in VS Code and install the **Flutter** extension.
  2. Select your target Android device in the bottom-right status bar.
  3. Press `F5` (or click **Run → Start Debugging**).
- **Android Studio**:
  1. Open the project folder in Android Studio.
  2. Select your emulator or USB device in the top device dropdown.
  3. Click the green **Run** button (`Shift + F10`).

### Running Unit Tests

```bash
flutter test
flutter analyze
```

---

## 9. How to Build the APK

### Debug APK (for quick testing)

```bash
flutter build apk --debug
```

- Output location: `build/app/outputs/flutter-apk/app-debug.apk`

### Release APK (minified & resource-shrunk)

```bash
flutter build apk --release
```

- Output location: `build/app/outputs/flutter-apk/app-release.apk`

### Release Signing Requirements

Release builds use an upload key only when `android/key.properties` is present. Without it, Gradle can produce an unsigned release build for local verification, but that artifact cannot be published.

Generate and securely back up an upload keystore outside the repository:

```powershell
keytool -genkey -v -keystore "$env:USERPROFILE\facility-upload-key.jks" `
  -keyalg RSA -keysize 2048 -validity 10000 -alias facility
```

Create `android/key.properties` with the generated values (use forward slashes in the Windows path):

```properties
storeFile=C:/Users/YOUR_USER/facility-upload-key.jks
storePassword=YOUR_STORE_PASSWORD
keyAlias=facility
keyPassword=YOUR_KEY_PASSWORD
```

`android/key.properties` is excluded from Git. Never commit it or the keystore. Keep secure backups of both the keystore and its passwords; losing them can prevent future app updates.

For Google Play, build a signed Android App Bundle:

```bash
flutter build appbundle --release
```

The `.aab` will be at `build/app/outputs/bundle/release/app-release.aab`.

### Installing the APK on an Android Device

- **Via USB (`adb`)**:
  ```bash
  adb install build/app/outputs/flutter-apk/app-release.apk
  ```
- **Manually on the phone**: Copy the `.apk` file to your Android phone, open it from the **Files** app, and allow installation from unknown sources when prompted.

---

## 10. How to Use the Application

1. **Open the App and Set Your PIN**:
   - On first launch, enter a **4 to 6 digit PIN** and confirm it.
   - If your device has fingerprint or biometric security enrolled, you will be asked whether to enable **Biometric Unlock**.
   - *(Optional for quick testing)*: Open **Settings → Database & Backups → Load Sample Data** to populate sample facility details, 3 office bearers, 10 members, holidays, events, and other facilities.
2. **Add Facility Details, Photo, and Description**:
   - On the **Home** screen, tap **Set Up Facility Profile** (or the **Facility Details** quick-access card).
   - Tap **Select Photo** to pick an image from your gallery, enter the **Facility Name**, **Facility Description**, and optional **Address** / **Contact Information**, then tap **Save Facility Details**.
3. **Add President, Secretary, and JCM Member Details**:
   - Open **Office Bearers** from the dashboard (or the **Directory** bottom tab → **Office Bearers**).
   - Tap **Add Bearer**, choose the role (`President`, `Secretary`, or `JCM Member`), fill in name, mobile number, email, and optional photo, then tap **Save Office Bearer**.
4. **Add Additional Members**:
   - Open **Members Directory** from the dashboard (or **Directory** bottom tab → **Members**).
   - Tap **Add Member**, enter **Full Name**, **Mobile Number**, **Email Address**, and optional photo, then tap **Save Member**.
5. **Add, Edit, Delete, and Import Holidays**:
   - Open **Holiday List** from the dashboard.
   - Tap **Add Holiday** to enter a holiday name, date, and description, or tap the **Import** icon in the top-right bar to import a `.json` or `.csv` file (see `docs/sample_holidays.json` for format).
   - Filter by **Year** or **Month**, use the search bar, and use the `⋮` menu on any holiday card to **Edit** or **Delete**.
6. **Create Calendar Events**:
   - Open **Calendar & Events** from the dashboard or the **Calendar** bottom tab.
   - Tap any date on the calendar (or tap **Month / Year** to jump to a date), then tap **Add Event** to save an event with title, date, time, and description.
7. **Add Custom Facilities and Categories**:
   - Open **Other Facilities** from the dashboard or the **Facilities** bottom tab.
   - Tap the **folder-plus icon** (or the `+` button next to Category inside the form) to create a custom category, then tap **Add Facility** to enter name, photo, description, location, contact person, and contact number.
   - Use the **grid/list icon** in the top bar to switch layouts.
8. **Search, Edit, and Delete Records**:
   - Use the search fields on **Members Directory**, **Holiday List**, and **Other Facilities** to filter records instantly.
   - Tap the `⋮` menu on any card (or the edit/delete icons on detail pages) to edit or delete a record. Every deletion asks for confirmation first.
9. **Use Call and Email Shortcuts**:
   - On **Office Bearers** cards, tap **Call** or **Email**.
   - On **Members Directory** cards, tap the phone number or email address directly.
   - On **Other Facilities** detail pages, tap the phone icon next to the contact number.

---

## 11. Offline Storage and Database

### How Local Storage Works
The app stores all structured records offline in a local SQLite database file (`facility_secure.db`) managed by `sqflite_sqlcipher`, and persists small UI preferences (`themeMode`, `autoLockMinutes`, `biometricEnabled`, `lastBackupIso`) in `SharedPreferences`.

### Database Tables
Defined in `lib/data/database/database_schema.dart`:

| Table | Stored Data |
| :--- | :--- |
| `facility_info` | Main facility name, photo path, description, address, contact info, `updated_at` |
| `office_bearers` | Role (`President`, `Secretary`, `JCM Member`), name, mobile, email, photo path, `updated_at` |
| `members` | Full name, mobile, email, photo path, `created_at`, `updated_at` |
| `holidays` | Name, ISO date (`YYYY-MM-DD`), year, month, description, `created_at` |
| `calendar_events` | Title, ISO date (`YYYY-MM-DD`), time, description, `created_at`, `updated_at` |
| `facility_categories` | Category name (`UNIQUE`), `is_default`, `created_at` |
| `other_facilities` | Foreign key `category_id`, name, photo path, description, location, contact person, contact number, timestamps |

### Image Storage & Persistence
- When you pick an image, `MediaStorageService` copies it into `<AppDocumentsDirectory>/facility_media/<category>/` with a UUID filename and stores the relative path in SQLite.
- Because both the SQLite file and `facility_media/` live in persistent internal app storage, all records and photos remain intact after closing or restarting the app.
- The app requires **no internet access** (`INTERNET` permission is not declared in `AndroidManifest.xml`).

### Database Encryption
- On first open, `SecureStorageService` generates a random 32-byte key (base64url-encoded) and stores it in Android Keystore via `flutter_secure_storage`.
- `DatabaseHelper` passes this key to `sqflite_sqlcipher`'s `openDatabase(..., password: password)` so the SQLite database file is encrypted on disk with SQLCipher.

---

## 12. Backup and Restore Guide

### How to Create an Encrypted Backup
1. Open **Backup & Restore** from the dashboard or **Settings → Backup & Restore**.
2. Tap **Export Encrypted Backup (.fmbak)**.
3. Verify your identity using your **PIN or biometrics**.
4. Enter and confirm a **backup passphrase** (minimum 8 characters).
5. Choose the destination folder and filename (default: `facility_backup_YYYY-MM-DD.fmbak`) using the system file picker.

### What Is Included in a Backup
Inside the encrypted `.fmbak` container is a ZIP archive containing:
- `manifest.json`: format version, app version, database schema version, creation timestamp, encryption flag, and record counts per table.
- `data.json`: complete snapshot of all 7 database tables.
- `media/...`: every photo currently referenced in the database.

### How Backup Encryption Works
- A 256-bit encryption key is derived from your backup passphrase using **PBKDF2-HMAC-SHA256** (100,000 iterations, random 16-byte salt).
- The ZIP archive is encrypted and authenticated using **AES-256-GCM** (random 12-byte nonce, 16-byte authentication tag) and prefixed with the `FMBAK1` header.
- Because `data.json` and `media/` are restored into the target device's active SQLCipher database, `.fmbak` backups are portable across devices and app reinstalls.

### How to Restore a Backup
1. Open **Backup & Restore** and tap **Restore Encrypted Backup**.
2. Authenticate with your **PIN or biometrics**.
3. Pick your `.fmbak` file and enter the exact passphrase used when creating it.
4. Review the backup date, app version, and record counts shown in the confirmation dialog, then tap **Restore & Overwrite**.

### Important Precautions
- **Restoring overwrites all current data and photos** inside the app. Create a fresh backup first if you want to keep recent changes.
- **Remember your backup passphrase**: there is no cloud account or password-recovery mechanism—if you lose the passphrase, the `.fmbak` file cannot be decrypted.
- **Avoid unencrypted JSON exports for sensitive data**: the optional **Export Unencrypted JSON** action exports contacts in plaintext (without photos) and shows a warning dialog first; prefer `.fmbak` encrypted backups.

---

## 13. Security and Privacy

### Implemented Security Measures
- **Offline-Only Architecture**: No backend server, analytics SDK, or `INTERNET` permission exists in `AndroidManifest.xml`. No data is transmitted externally.
- **SQLCipher Database Encryption**: `facility_secure.db` is encrypted at rest via `sqflite_sqlcipher`.
- **Android Keystore Key Protection**: The SQLCipher key is stored in `FlutterSecureStorage` with `AndroidOptions(encryptedSharedPreferences: true)`.
- **PIN Hashing & Biometrics**: The app lock PIN is derived with **PBKDF2-HMAC-SHA256** (16-byte random salt, 100,000 iterations) and checked using constant-time byte comparison; optional biometric unlock uses `local_auth`.
- **Auto-Lock & Screen Protection**: Inactivity timer and lifecycle observer lock the app automatically on timeout or backgrounding; `MainActivity.kt` sets `WindowManager.LayoutParams.FLAG_SECURE` to block recent-app thumbnails and screenshots.
- **Disabled Android Cloud Backup**: `android:allowBackup="false"`, `backup_rules.xml`, and `data_extraction_rules.xml` exclude app files, databases, and shared preferences from Android cloud backup and device-to-device transfer.
- **Encrypted Portable Backups**: `.fmbak` files use **PBKDF2-HMAC-SHA256 + AES-256-GCM** and require PIN/biometric verification before export or restore.
- **App Permissions Requested**: Only `USE_BIOMETRIC` (plus `<queries>` entries for `tel` and `mailto` intents) is declared in `AndroidManifest.xml`.

### Known Security Limitations
- **Active Media Files**: Photos copied into `facility_media/` rely on Android's private app-sandbox directory permissions while in use; individual image files are not encrypted separately on disk outside of `.fmbak` backups.
- **Non-Sensitive Settings**: Theme choice, biometric opt-in flag, auto-lock minutes, and last backup timestamp are stored in plain `SharedPreferences`.
- **Optional Unencrypted JSON Export**: If a user explicitly chooses **Export Unencrypted JSON** and bypasses the warning dialog, that exported file is unencrypted plaintext.
- **Local PIN Recovery**: Because everything is offline, forgetting your PIN requires clearing app storage or reinstalling (which erases local data unless you have an `.fmbak` backup and its passphrase).

---

## 14. Troubleshooting

| Issue | Solution |
| :--- | :--- |
| **`flutter` command not found** | Add Flutter's `bin` directory (e.g., `C:\flutter\bin`) to your system `PATH` and restart your terminal. |
| **`flutter doctor` errors** | Run `flutter doctor --android-licenses`, install Android SDK Command-line Tools in Android Studio, and verify JDK 17 is installed. |
| **Dependency installation errors (`flutter pub get`)** | Check internet connectivity for pub.dev, run `flutter pub cache repair`, or run `flutter clean` followed by `flutter pub get`. |
| **Emulator not detected** | Launch an AVD from Android Studio **Device Manager** first, wait for Android to boot, then re-run `flutter devices`. |
| **Physical Android device not detected** | Enable **Developer options** and **USB debugging**, switch USB mode to **File Transfer (MTP)**, accept the RSA prompt on the phone, and check `adb devices`. |
| **Gradle build failure** | Ensure `android/gradle/wrapper` exists (run `flutter create --platforms=android .` without overwriting `AndroidManifest.xml`/`build.gradle`/`MainActivity.kt`), verify JDK 17, and run `cd android && ./gradlew clean`. |
| **Database initialization errors** | Make sure `minSdk` is `23` or higher (`android/app/build.gradle`) and test on a real Android device or standard Play/AOSP emulator image (SQLCipher native libraries require Android). |
| **APK installation errors** | Uninstall any earlier conflicting package with `adb uninstall com.facility.facility_management`, verify **Install unknown apps** is enabled, and confirm `minSdk >= 23` (Android 6.0+). |
| **Backup or restore failure** | Verify the backup file has the `.fmbak` extension, ensure you entered the exact passphrase (minimum 8 characters), and confirm storage permission/location access in the system file picker. |

---

## 15. Future Improvements

Potential enhancements that are **not yet implemented** in the current version:

- **iOS Platform Support**: Add and configure the `ios/` runner, Keychain entitlements, and Face ID usage descriptions.
- **Per-File Media Encryption**: Encrypt images inside `facility_media/` at rest in addition to database encryption.
- **Local Event & Holiday Reminders**: Offline scheduled notifications using `flutter_local_notifications`.
- **PDF / Printable Directory Reports**: Generate encrypted or shareable PDF summaries for meetings and holiday calendars.
- **Widget & Integration Tests**: Expand `test/` beyond unit tests to cover widget interactions and end-to-end flows.

---

## 16. License

No license has been selected for this repository yet. Before publishing or accepting external contributions, choose an appropriate open-source or proprietary license (for example, MIT, Apache-2.0, or GPL-3.0) and add a `LICENSE` file to the project root.

---

## 17. Author

- **Name**: `YOUR_NAME` *(replace with your name)*
- **GitHub**: `https://github.com/YOUR_GITHUB_USERNAME` *(replace with your actual GitHub profile URL)*
