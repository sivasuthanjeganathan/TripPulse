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
live service connections.

On Ubuntu, Flutter 3.50.4 built the Android debug APK with no analysis issues.
All four unit and widget tests passed. The integration scenario passed in
Flutter’s headless test engine. Android device validation is pending. iOS
builds require macOS.

## Run on Android

Use stable Flutter 3.47+ with Dart 3.13+, an Android SDK and a compatible
JDK. Running the app also requires an emulator or a USB debugging device. See
[Ubuntu setup and verification](docs/mobile-setup.md) for installation steps,
Gradle details and the full test sequence. From the repository root, with
Flutter available in your terminal, run

```sh
cd apps/mobile
flutter doctor -v
flutter pub get
flutter analyze
flutter test --concurrency=1
flutter build apk --debug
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
