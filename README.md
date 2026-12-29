# TripPulse

TripPulse is a mobile travel companion for Sri Lanka. The goal is to help
people plan routes and itineraries, discover places, travel together and
access verified safety tools, with AI support where useful.

**Phase 1 · Flutter foundation.** Android is the first development and release
target on Ubuntu. iOS builds and testing will follow on macOS. There are no
Flutter web or desktop targets.

The approved Android application ID and iOS bundle identifier are `lk.trippulse.app`.

The app opens a dashboard with an illustrated landscape. Tap **Appearance** to
choose device, light or dark mode for this session. Travel and safety features
are unavailable. The app contains no demo trips, simulated alerts, accounts or
live service connections. Flutter analysis, tests and platform builds still
need verification.

## Run on Android

Use stable Flutter 3.44+ with Dart 3.12+, an Android SDK, a compatible
JDK, and a running emulator or a USB debugging device. See
[Ubuntu setup and verification](docs/mobile-setup.md) for installation steps,
Gradle details and the full test sequence. From the repository root, with
Flutter available in your terminal, run

```sh
cd apps/mobile
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run -d "ANDROID_DEVICE_ID"
```

Replace `ANDROID_DEVICE_ID` with the ID from `flutter devices`. The first run
may download dependencies and build tools. No API keys are required.

## Repository guide

| Path | Purpose |
| --- | --- |
| [apps/mobile](apps/mobile/) | Flutter app, Android and iOS hosts, tests and branding preparation |
| [docs/mobile-architecture.md](docs/mobile-architecture.md) | Feature boundaries, planned stack and roadmap |
| [modernUI](modernUI/) | Primary reference for interaction, layout and light/dark colors |
| [prototypes/html-ui](prototypes/html-ui/) | Earlier interactive prototype |
| [logo](logo/) | Original TripPulse wordmark |

Open either prototype's `index.html` directly in a browser. The prototypes
include sample data and simulated actions. Their browser storage is separate
from the app. Never rely on either prototype for emergency assistance.

## Technology direction

The shell uses Dart, Flutter, Material 3, Riverpod and GoRouter. Planned
additions include Drift/SQLite and secure storage, Supabase with
PostgreSQL/PostGIS, MapLibre, Geoapify and OpenStreetMap-based services,
Geolocator, Firebase Cloud Messaging and an approved AI provider. GitHub Actions
and APK distribution are planned. Introduce each dependency when the feature
needs it, after reviewing support, maintenance, licensing, quotas and costs.
