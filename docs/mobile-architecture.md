# Mobile architecture and roadmap

## Application boundaries

The mobile project lives in [apps/mobile](../apps/mobile/).

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Start Flutter immediately. Add asynchronous work here only if the first frame depends on it. |
| `lib/app/` | Compose the app, theme selection and navigation. Keep route names out of feature widgets. |
| `lib/core/theme/` | Define Material 3 light and dark colors based on `modernUI/styles.css`. |
| `lib/features/dashboard/` | Home screen and its decorative landscape. No map or location is implied. |
| `lib/features/settings/` | Offer the system, light and dark appearance choices. |
| `lib/shared/` | Reusable, feature-independent UI such as the safe, scrollable screen body. |
| `android/`, `ios/` | Platform entry points, native build configuration and launch resources. |
| `assets/branding/` | [Phase 2 asset preparation](../apps/mobile/assets/branding/README.md). |
| `test/`, `integration_test/` | Unit and widget tests, then device-level checks. Keep fixtures and fakes here. |

The current flow is `/` → `/appearance` → back. A Riverpod `ProviderScope`
owns the GoRouter instance and a separate theme controller. Changing the
theme rebuilds the app while keeping the same router. Each launch follows
the device until the user overrides it. There is no data store yet.

### Phase 1 package review

| Dependency | Role | Maintenance and license |
| --- | --- | --- |
| [flutter_riverpod 3.5.0](https://pub.dev/packages/flutter_riverpod/versions/3.5.0) | Theme state and router lifetime | Active releases, MIT |
| [go_router 18.2.1](https://pub.dev/packages/go_router/versions/18.2.1) | Nested routes and back navigation | Flutter team, stability and bug fixes, BSD-3-Clause |
| [material_ui 1.14.0](https://pub.dev/packages/material_ui/versions/1.14.0) | Material 3 widgets and themes | Flutter team, BSD-3-Clause |

Flutter 3.50.4 resolved these versions in [pubspec.lock](../apps/mobile/pubspec.lock).
The app imports Material widgets directly from `material_ui` because this SDK
deprecates `package:flutter/material.dart`. The locked packages require
Flutter 3.47+ and Dart 3.13 through 3.x.

## How the app grows

- Add feature folders as behavior ships. A screen reads state from its feature
  controller. A controller calls a repository for real data. Keep Drift/SQLite
  queries and remote clients behind that repository. Add separate domain types
  when business rules such as itinerary calculations need them.
- Authentication, profile and settings will use Supabase Auth, with Flutter
  Secure Storage for appropriate sensitive credentials. Keep privileged keys
  and protected logic in server-side functions.
- Trips, itinerary, explore and maps will use real inputs and provider results.
  MapLibre renders maps. Geoapify or another approved OpenStreetMap-based
  provider supplies routing, places and geocoding. Request location with
  Geolocator only when needed. Missing data must stay visibly unavailable.
- Group collaboration will use Supabase Realtime and PostgreSQL/PostGIS.
  Notifications will use Firebase Cloud Messaging. AI Planner will call
  Gemini or an approved alternative through a protected Edge Function.
  Safety functionality needs independently verified data and behavior before
  activation. A failed or pending alert must never appear delivered.

## Milestones

1. **Phase 1** — the application lockfile is in place and the Android debug
   APK builds. Verify launch, appearance changes and back navigation on an
   Android device with `lk.trippulse.app`.
2. **Phase 2** — implement the official wordmark, launcher icon, native Android
   splash and iOS launch screen with light/dark treatments. Avoid artificial waits.
3. **Later** — deliver features incrementally, add GitHub Actions, and validate
   iOS on macOS before considering distribution. Review platform support,
   license obligations, maintenance, usage limits and operating costs before
   adopting a package or service. Free tiers have limits. Provisioning services
   and paid resources requires owner approval.
