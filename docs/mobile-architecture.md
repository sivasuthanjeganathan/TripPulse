# Mobile architecture and roadmap

## Application boundaries

The mobile project lives in [apps/mobile](../apps/mobile/).

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Start Flutter immediately. Add asynchronous work here only if the first frame depends on it. |
| `lib/app/` | Compose the app, startup overlay, theme selection and navigation. Keep route names out of feature widgets. |
| `lib/core/assets/` | Centralize paths to official branding assets. |
| `lib/core/theme/` | Define Modern Classic light and dark palettes, semantic colors, Inter typography, layout and motion tokens, and Material component themes. |
| `lib/features/dashboard/` | Home screen and its decorative landscape. No map or location is implied. |
| `lib/features/settings/` | Offer the system, light and dark appearance choices. |
| `lib/shared/` | [Reusable components](../apps/mobile/lib/shared/components.dart) and the safe, scrollable screen body. Callers supply state and actions. |
| `android/`, `ios/` | Platform entry points, native build configuration and launch resources. |
| `assets/branding/` | [Phase 2 asset preparation](../apps/mobile/assets/branding/README.md). |
| `test/`, `integration_test/` | Unit, widget and integration checks. The [development showcase](../apps/mobile/test/support/design_system_showcase.dart) has its own entry point under `test/`. |

The current flow is `/` → `/appearance` → back. A Riverpod `ProviderScope`
owns the GoRouter instance and a separate theme controller. Changing the
theme rebuilds the app while keeping the same router. Each launch follows
the device until the user overrides it. There is no data store yet.

The Android host coordinates the [native splash and Flutter overlay](branding/android-startup.md).
The router mounts behind the overlay. Android can signal reduced motion
before the first Flutter frame. The Flutter layer also checks accessibility
preferences, including changes during startup.

The [component inventory](design-system/README.md) explains when to use
Material directly. Shared widgets depend on Flutter, Material and the
project's theme and asset definitions. They do not read provider state,
choose destinations or call services. The preview navigation bar only
changes a local selection.

### Foundation packages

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

1. **Phase 1** established the Flutter shell, application lockfile, platform
   hosts and the two-screen flow.
2. **Phase 2** delivered the artwork, Android launcher and startup, reduced
   motion, themes, shared components and isolated showcase. The
   [validation record](mobile-setup.md#phase-27-validation) tracks pending
   device approval and outstanding iOS work.
3. **Later** — deliver features incrementally, add GitHub Actions, and validate
   iOS on macOS before considering distribution. Review platform support,
   license obligations, maintenance, usage limits and operating costs before
   adopting a package or service. Free tiers have limits. Provisioning services
   and paid resources requires owner approval.
