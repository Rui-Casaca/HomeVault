<p align="center">
  <img src="assets/images/app_logo.png" alt="HomeVault logo" width="120" />
</p>

<h1 align="center">HomeVault</h1>

<p align="center">
  An offline-first, privacy-first Android app for cataloguing everything you own —<br/>
  homes, rooms, items, vehicles, warranties and documents — with optional end-to-end
  encrypted backup to Google Drive.
</p>

<p align="center">
  <img alt="Platform" src="https://img.shields.io/badge/platform-Android-3DDC84">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-3.x-02569B">
  <img alt="Dart" src="https://img.shields.io/badge/Dart-%5E3.11.5-0175C2">
  <img alt="License" src="https://img.shields.io/badge/license-PolyForm%20Noncommercial%201.0.0-blue">
</p>

---

## About this project

HomeVault is a **personal project** built by Rui Casaca
to solve a real need: keeping a structured, searchable inventory of everything
in the family's homes — appliances, furniture, vehicles, documents — with
warranty dates, purchase receipts, custom fields and reminders, all without
handing that data to a third-party cloud service.

It started as a personal-necessity tool and grew into a full offline-first
mobile app with local encryption, multi-device family sync, biometric app
lock, Excel/PDF export, and QR-code labeling for rooms and items. The app was
built with heavy use of AI pair-programming (Claude Code) as part of the
development workflow, with every feature manually specified, reviewed and
tested by the author.

This repository is published **as a portfolio / learning reference** — for
recruiters evaluating engineering practices, and for developers who want to
see a real-world Flutter app with a non-trivial local-first architecture,
client-side cryptography, and a family-sync model built without any backend.
See [License](#license) for what you're allowed to do with the code.

---

## Table of contents

- [About this project](#about-this-project)
- [Features](#features)
- [Architecture](#architecture)
  - [Tech stack](#tech-stack)
  - [High-level design](#high-level-design)
  - [Project structure](#project-structure)
- [Data model](#data-model)
- [Security & privacy model](#security--privacy-model)
- [Backup & sync model](#backup--sync-model)
- [Localization](#localization)
- [Getting started](#getting-started)
  - [Prerequisites](#prerequisites)
  - [Setup](#setup)
  - [Running](#running)
  - [Building a release](#building-a-release)
- [Documentation index](#documentation-index)
- [Known limitations](#known-limitations)
- [License](#license)

---

## Features

- **Inventory management** — organize items by Home → Room → Category →
  Subcategory, with photos (up to 5/item), a main attachment (e.g. a receipt
  or manual), brand/model/serial number, purchase price & date, estimated
  value, warranty expiry, condition, and free-form notes.
- **Custom fields** — define your own typed fields (text, number, date,
  choice) scoped globally or per category, so the data model adapts to what
  you're actually cataloguing (e.g. a vehicle's insurance expiry date).
- **Vehicles** — a built-in category with insurance, inspection (IPO) and
  maintenance due dates, surfaced as local notifications and a dashboard
  widget so nothing lapses unnoticed.
- **QR codes** — every room and item gets a scannable QR code; scanning one
  jumps straight to its detail screen, so a printed label on a shelf or box
  becomes a live deep link into the app.
- **Search & dashboard** — full-text search across items, and an at-a-glance
  dashboard (counts, recent items, upcoming vehicle reminders).
- **Export** — generate Excel spreadsheets or PDF reports of the inventory
  for insurance, moving, or record-keeping purposes.
- **Encrypted backup & restore** — create AES-GCM-256 encrypted `.hvbackup`
  archives of the entire database + media, protected by a password only you
  know (see [Security & privacy model](#security--privacy-model)).
- **Optional Google Drive sync** — share one encrypted backup across multiple
  family devices/accounts, with a "publisher" device model and conflict-aware
  manifest — Drive only ever sees encrypted bytes.
- **App lock** — PIN (PBKDF2-hashed, never stored in plaintext) with optional
  biometric unlock as a convenience layer.
- **Background automatic backups** — optional, opt-in, keyed by a device-bound
  Android Keystore–wrapped key, so backups can run headlessly without ever
  persisting your password.
- **Bilingual UI** — English and European Portuguese, fully localized
  (1000+ translated strings) with in-app language and currency switching.

## Architecture

### Tech stack

| Concern | Choice | Why |
|---|---|---|
| Framework | [Flutter](https://flutter.dev) (Android target) | Single codebase, native performance, mature plugin ecosystem |
| State management | [flutter_riverpod](https://riverpod.dev) | Compile-safe DI, testable providers, no `BuildContext` coupling for business logic |
| Routing | [go_router](https://pub.dev/packages/go_router) | Declarative routes, nested/shell navigation, deep-link support for QR scans |
| Local database | [drift](https://drift.simonbinder.eu/) over SQLite | Type-safe SQL, DAOs, migrations, compile-time query checking |
| Local encryption | `cryptography` + `crypto` (AES-GCM-256, PBKDF2-HMAC-SHA256) | Authenticated encryption for backups; no custom crypto primitives |
| Secure key storage | `flutter_secure_storage` (Android Keystore-backed) | Hardware-backed at-rest protection for the optional automatic-backup key |
| Biometrics / PIN | `local_auth` + salted PBKDF2 hash | Convenience unlock without ever storing a usable secret in plaintext |
| Cloud storage (optional) | Google Drive API (`googleapis`, `google_sign_in`) | Used purely as encrypted blob storage — no custom backend/server |
| Background work | `workmanager` | OS-level periodic/background jobs for automatic backups and reminders |
| Export | `excel`, `pdf`, `printing` | Spreadsheet and document generation from the local database |
| Notifications | `flutter_local_notifications` + `timezone` | Local, on-device reminders (vehicle inspection/insurance/maintenance) |
| Localization | Flutter `gen-l10n` (ARB files) | Type-safe generated localization classes for en/pt |

### High-level design

HomeVault has **no backend and no server**. It's a local-first app: all
reads/writes hit the on-device SQLite database directly, and Google Drive is
used only as an optional, already-encrypted file store — never as a live data
API.

```mermaid
flowchart TB
    subgraph UI["Presentation (per feature)"]
        Screens["Screens & widgets\n(Riverpod ConsumerWidgets)"]
    end

    subgraph State["State"]
        Providers["Riverpod providers\n(controllers, repositories)"]
    end

    subgraph Data["Data"]
        DAOs["Drift DAOs"]
        DB[("SQLite\n(app-private storage)")]
        Files["Photos / attachments\n(app-private files)"]
    end

    subgraph Security["Security"]
        PinBio["PIN / biometric\n(app lock)"]
        Keystore["Android Keystore\n(secure storage)"]
        Crypto["AES-GCM-256 + PBKDF2\n(backup encryption)"]
    end

    subgraph Sync["Backup & Sync (optional)"]
        BackupSvc["Backup / restore service"]
        DriveSvc["Drive sync service\n(manifest, publisher model)"]
        Drive[("Google Drive\nencrypted .hvbackup files only")]
    end

    Screens --> Providers --> DAOs --> DB
    Providers --> Files
    Providers --> PinBio
    BackupSvc --> Crypto --> DB
    BackupSvc --> Files
    BackupSvc -.uses key from.-> Keystore
    DriveSvc --> BackupSvc
    DriveSvc <--> Drive
```

The codebase is organized **by feature**, not by technical layer, so each
feature folder is close to self-contained:

- `lib/app/` — app shell: theme, router, locale/currency controllers, root
  widget, bottom-navigation shell.
- `lib/core/` — cross-cutting concerns shared by every feature: the Drift
  database & DAOs, generic error/validation helpers, file storage and media
  picker services, shared widgets.
- `lib/features/<feature>/` — one folder per feature (`homes`, `rooms`,
  `items`, `categories`, `custom_fields`, `vehicles`, `search`, `dashboard`,
  `export`, `security`, `backup`, `sync`, `qr`, `scanner`, `onboarding`,
  `settings`), each split into `data/` (repositories/services) and
  `presentation/` (screens/widgets).
- `lib/shared/` — models, extensions and widgets reused across features.
- `lib/l10n/` — ARB translation source files + generated localization code.

### Project structure

```
lib/
├── app/                     # Router, theme, locale/currency, app shell
├── core/
│   ├── database/            # Drift tables, DAOs, migrations
│   ├── errors/               # Validation/error types
│   ├── services/             # File storage, media picker, shared providers
│   └── widgets/               # Generic loading/empty/error state widgets
├── features/
│   ├── homes/ rooms/ items/  # Core inventory hierarchy
│   ├── categories/            # Categories & subcategories
│   ├── custom_fields/         # User-defined typed fields
│   ├── vehicles/              # Vehicle reminders (insurance/inspection/maintenance)
│   ├── dashboard/              # Overview metrics
│   ├── search/                 # Full-text search
│   ├── export/                  # Excel / PDF generation
│   ├── qr/ scanner/              # QR generation & scanning, deep links
│   ├── security/                  # PIN, biometrics, app lock
│   ├── backup/                     # Encrypted backup/restore, automatic backups
│   ├── sync/                        # Local sync state + Drive sync
│   ├── onboarding/                    # First-run flow
│   └── settings/                       # Settings, about screen
├── shared/                  # Cross-feature models, extensions, widgets
└── l10n/                    # Localization (en, pt)
```

## Data model

The local database is defined with [drift](https://drift.simonbinder.eu/)
(`lib/core/database/tables.dart`), currently at schema version 6 with
additive, non-destructive migrations. Entity-relationship summary:

```mermaid
erDiagram
    HOMES ||--o{ ROOMS : contains
    HOMES ||--o{ ITEMS : contains
    ROOMS ||--o{ ITEMS : contains
    CATEGORIES ||--o{ SUBCATEGORIES : has
    CATEGORIES ||--o{ ITEMS : classifies
    SUBCATEGORIES ||--o{ ITEMS : classifies
    ITEMS ||--o{ ITEM_PHOTOS : has
    ITEMS ||--o{ ITEM_ATTACHMENTS : has
    ITEMS ||--o{ CUSTOM_FIELD_VALUES : has
    CUSTOM_FIELDS ||--o{ CUSTOM_FIELD_VALUES : defines
    USERS ||--o{ DEVICES : owns
    USERS ||--o{ HOMES : creates
    USERS ||--o{ ITEMS : creates_updates
    DEVICES ||--o{ ITEMS : recorded_on

    HOMES {
        string id PK
        string name
        string addressOptional
    }
    ROOMS {
        string id PK
        string homeId FK
        string name
        string qrCodeValue
    }
    ITEMS {
        string id PK
        string homeId FK
        string roomId FK
        string categoryId FK
        string subcategoryId FK
        string name
        string serialNumber
        int quantity
        real purchasePrice
        real estimatedValue
        datetime warrantyUntil
        string qrCodeValue
    }
    CATEGORIES {
        string id PK
        string name
        bool isSystemDefault
    }
    SUBCATEGORIES {
        string id PK
        string categoryId FK
        string name
    }
    CUSTOM_FIELDS {
        string id PK
        string scopeType
        string fieldType
    }
    CUSTOM_FIELD_VALUES {
        string id PK
        string itemId FK
        string customFieldId FK
    }
    ITEM_PHOTOS {
        string id PK
        string itemId FK
        string filePath
    }
    ITEM_ATTACHMENTS {
        string id PK
        string itemId FK
        string filePath
    }
    USERS {
        string id PK
        string displayName
        string googleAccountEmail
    }
    DEVICES {
        string id PK
        string deviceUuid
        bool canPublishSync
    }
```

`SyncState` and `BackupRecords` are single-row/append-only local bookkeeping
tables (sync status, backup history) — deliberately excluded from the
diagram above since they aren't part of the inventory domain.

## Security & privacy model

HomeVault is designed for **privacy and convenience as a personal/family
tool**, not as enterprise-grade security software. In short:

- **No backend, no server, no analytics/telemetry.** All inventory data lives
  in a local SQLite database and app-private files; nothing is sent anywhere
  unless you explicitly connect Google Drive for backup.
- **Encrypted backups only.** `.hvbackup` files are encrypted on-device with
  **AES-GCM-256**, using a key derived from your backup password via
  **PBKDF2-HMAC-SHA256** with a random salt and nonce. Google Drive (and
  anyone with folder access) can see that an encrypted file exists, but not
  its contents.
- **The backup password is never stored or transmitted**, by design — losing
  it means the encrypted backups cannot be recovered.
- **The app PIN is stored only as a salted PBKDF2 hash** in Android secure
  storage; biometric unlock is a convenience layer on top of the PIN, never a
  replacement for the backup password.
- **Optional automatic-backup key** — if you enable background backups, a
  derived key is wrapped by `flutter_secure_storage`, which on Android means
  it's encrypted at rest by the **Android Keystore** (hardware-backed where
  available) and is meaningless if copied off-device. Storing/removing it
  always requires PIN or biometric confirmation.
- **`android:allowBackup="false"`** — Android's own auto-backup is disabled so
  the Keystore-wrapped key is never cloud-restored onto a different device,
  where it would be unusable anyway.

Full details, threat model, and known limitations are documented in
[`docs/privacy_and_security_notes.md`](docs/privacy_and_security_notes.md) and
[`docs/secure_backup_key_and_automation.md`](docs/secure_backup_key_and_automation.md).

## Backup & sync model

HomeVault supports a small family of trusted devices sharing one inventory
via a **publisher model**, without any server:

- One device is the **publisher** — the one that uploads the official backup
  to a shared Google Drive folder.
- Other devices can **download/restore** the latest backup, but never
  auto-publish over it.
- A small `homevault_remote_manifest.json` file (file names, sizes,
  timestamps, device names — **never** inventory content) tracks the state of
  the shared folder so devices can tell whether the remote backup is newer,
  older, or in sync with local state.
- Conflict handling is **best-effort, last-write-wins**, intended for a
  handful of trusted family devices — not a CRDT or a high-concurrency sync
  engine.
- Automatic backups (local snapshots) can run in the background via
  `workmanager`; automatic **uploads** only ever happen in the foreground on
  app resume, because headless Google sign-in is unreliable.

See [`docs/google_drive_setup.md`](docs/google_drive_setup.md) for how the
Drive integration is configured, and
[`docs/manual_drive_sync_test_plan.md`](docs/manual_drive_sync_test_plan.md)
for the sync scenarios this model is tested against.

## Localization

The UI is fully localized in **English** and **European Portuguese** via
Flutter's `gen-l10n` tooling (`lib/l10n/app_en.arb`, `lib/l10n/app_pt.arb`,
1000+ generated strings). Language and currency are switchable in-app and are
independent of the device locale.

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable
  channel), with a Dart SDK matching `^3.11.5` (see `pubspec.yaml`).
- Android SDK / Android Studio, with a device or emulator running Android
  API 21+.
- JDK 17 (required by the Gradle/Kotlin Android build).
- (Optional, only for Google Drive sync) A Google Cloud project — see
  [`docs/google_drive_setup.md`](docs/google_drive_setup.md).

### Setup

```bash
git clone <this-repo-url>
cd homevault

# Install Dart/Flutter dependencies
flutter pub get

# Generate localization classes (also runs automatically on build)
flutter gen-l10n

# Generate Drift database code (tables/DAOs) and other build_runner output
dart run build_runner build --delete-conflicting-outputs
```

HomeVault runs fully **offline out of the box** — Google Drive sync is
entirely optional and only needed if you want cross-device family sync. If
you do want it, follow
[`docs/google_drive_setup.md`](docs/google_drive_setup.md) to create your own
OAuth client, then pass its Web client ID at run/build time:

```bash
flutter run --dart-define=GOOGLE_SERVER_CLIENT_ID=<your-client-id>.apps.googleusercontent.com
```

Without this flag, the app runs normally; only the "Connect Google Drive"
flow will be unavailable.

### Running

```bash
flutter run
```

### Building a release

Release builds fall back to debug signing automatically if no keystore is
configured, so `flutter build apk --release` works out of the box for local
verification. To produce a properly signed release, see
[`docs/release_signing.md`](docs/release_signing.md) and
[`docs/release_build_steps.md`](docs/release_build_steps.md) — in short:

```bash
cp android/key.properties.example android/key.properties
# edit android/key.properties with your own keystore details (never commit this file)

flutter build apk --release --dart-define=GOOGLE_SERVER_CLIENT_ID=<your-client-id>.apps.googleusercontent.com
```

## Documentation index

Deeper technical docs live in [`docs/`](docs/):

| Document | Covers |
|---|---|
| [google_drive_setup.md](docs/google_drive_setup.md) | Enabling the Drive API, OAuth consent, Android OAuth client, scopes, shared folder, family access |
| [oauth_debug_release_setup.md](docs/oauth_debug_release_setup.md) | Debug vs release signing, SHA-1/SHA-256, `signingReport`, common OAuth errors |
| [privacy_and_security_notes.md](docs/privacy_and_security_notes.md) | Where data lives, encryption, password vs PIN, limitations |
| [secure_backup_key_and_automation.md](docs/secure_backup_key_and_automation.md) | Secure backup-key persistence (Android Keystore), background backups, auto-sync, failure handling |
| [troubleshooting_drive_sync.md](docs/troubleshooting_drive_sync.md) | Sign-in/folder/scope/network/manifest/conflict fixes |
| [release_build_notes.md](docs/release_build_notes.md) / [release_build_steps.md](docs/release_build_steps.md) / [release_signing.md](docs/release_signing.md) | Release keystore, Gradle signing, building APK/AAB |
| [manual_drive_sync_test_plan.md](docs/manual_drive_sync_test_plan.md) | Publisher/non-publisher/conflict/manifest/delete/retention test scenarios |
| [internal_testing_checklist.md](docs/internal_testing_checklist.md) / [real_device_test_checklist.md](docs/real_device_test_checklist.md) | Manual pre-release validation checklists |
| [play_store_prep.md](docs/play_store_prep.md) | Listing copy, permissions, data-safety, store assets |

## Known limitations

Documented honestly, by design, for this phase of the project:

- No automated test suite yet — correctness is currently validated through
  the structured manual test plans in `docs/`.
- Sync is best-effort, last-write-wins — suited to a handful of trusted
  family devices, not general multi-user concurrency.
- No full-database-at-rest encryption — the backup container is encrypted;
  the live local database relies on Android app-sandboxing plus the app lock.
- Background Drive **upload** is intentionally not attempted (headless Google
  sign-in is unreliable) — uploads happen on the next foreground resume.
- Android-only; no iOS/web/desktop target.

## License

HomeVault is released under the
**[PolyForm Noncommercial License 1.0.0](LICENSE)**.

In short: you're welcome to read, run, fork, and learn from this code for
**personal, educational, or otherwise noncommercial purposes**. You may
**not** sell it, host it as a paid service, or otherwise use it (or a
derivative of it) to make money, without a separate agreement with the
author. See the [LICENSE](LICENSE) file for the full, binding terms.

---

<p align="center">Built by Rui Casaca</p>
