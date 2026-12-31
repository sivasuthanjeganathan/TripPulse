# TripPulse

TripPulse is a mobile travel companion for Sri Lanka. The goal is to help
people plan routes and itineraries, discover places, travel together and
access verified safety tools, with AI support where useful.

**Phase 2 · Mobile foundation.** The Android app includes the official
TripPulse branding, adaptive launcher icons, an animated startup with a
reduced-motion path, and the Modern Classic light and dark themes. The
[component library](docs/design-system/README.md)
uses bundled Inter, shared tokens and Material 3. Its interactive showcase
runs separately from the app.

The approved Android application ID and iOS bundle identifier are `lk.trippulse.app`.

The app opens a dashboard with an illustrated landscape. Tap **Appearance** to
choose device, light or dark mode for this session. The choice survives
navigation and resume while the app stays alive. A fresh process follows the
device setting again. Travel and safety features are unavailable. The app
contains no demo trips, simulated alerts, accounts or live service connections.

**Phase 2.7 validation.** Flutter analysis, 53 project tests and the
headless integration scenario passed on Ubuntu. Both Android builds compiled.
Use the signed debug APK for device checks. The release APK is unsigned. See the
[validation record](docs/mobile-setup.md#phase-27-validation) and
[Pixel 8 checklist](docs/mobile-setup.md#pixel-8-verification).
The owner completed Pixel 8 checks except for manual TalkBack verification.
iOS builds and testing require a Mac with Xcode.

**Phase 3.1.3 · Local database.** The [Drift and SQLite schema](docs/mobile-architecture.md#local-trip-database-phase-313)
stores trips, stops, itinerary days and activities. [Host tests](docs/mobile-setup.md#phase-313-validation)
verify constraints, transactions and persistence across file reopening.
The app still opens only Home and Appearance. The [repository contract](docs/mobile-architecture.md#trip-domain-phase-312)
awaits implementation and Riverpod integration in Phase 3.1.4.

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
| [apps/mobile](apps/mobile/) | Flutter app, Android and iOS hosts, and tests |
| [Design system](docs/design-system/README.md) | Approved themes, component inventory, usage examples and rendered previews |
| [Branding](apps/mobile/assets/branding/README.md) | Official logo assets, [launcher](docs/branding/android-launcher-icon.md) and [startup](docs/branding/android-startup.md) |
| [docs/mobile-architecture.md](docs/mobile-architecture.md) | Feature boundaries, planned stack and roadmap |
| [modernUI](modernUI/) | Earlier visual reference for layout and interactions |
| [prototypes/html-ui](prototypes/html-ui/) | Earlier interactive prototype |
| [logo](logo/) | Original TripPulse wordmark |

Open either prototype's `index.html` directly in a browser. The prototypes
include sample data and simulated actions. Their browser storage is separate
from the app. Never rely on either prototype for emergency assistance.

## Technology direction

The shell uses Dart, Flutter, Material 3, Riverpod and GoRouter. Planned
additions include secure storage, Supabase with
PostgreSQL/PostGIS, MapLibre, Geoapify and OpenStreetMap-based services,
Geolocator, Firebase Cloud Messaging and an approved AI provider. GitHub Actions
and APK distribution are planned. Introduce each dependency when the feature
needs it, after reviewing support, maintenance, licensing, quotas and costs.
