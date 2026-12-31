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
| [`lib/features/trips/domain/`](../apps/mobile/lib/features/trips/domain/) | Define trip models, validation and the repository interface in plain Dart. |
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

### Local persistence dependencies (Phase 3.1.1)

Phase 3.1.1 configured the dependencies and development tools.
There are no tables, migrations, repository implementations or database providers yet.
The [setup guide](mobile-setup.md#phase-311-validation) records the checks
and future generation commands.

| Locked package | Scope and purpose | Maintainer and license |
| --- | --- | --- |
| [drift 2.36.0](https://pub.dev/packages/drift) | Runtime queries and native SQLite executor | Drift project, MIT |
| [path_provider 2.1.7](https://pub.dev/packages/path_provider) | Runtime access to application directories | Flutter team, BSD-3-Clause |
| [drift_dev 2.36.0](https://pub.dev/packages/drift_dev) | Development builder for typed database code | Drift project, MIT |
| [build_runner 2.17.2](https://pub.dev/packages/build_runner) | Development tool that runs the builder | Dart team, BSD-3-Clause |

In Phase 3.1.3, use [NativeDatabase.createInBackground](https://drift.simonbinder.eu/platforms/vm/)
to open the file on demand. Keep file I/O off the startup path
and Drift types out of domain contracts, screens and shared widgets.
Both Android and iOS support this [native executor](https://drift.simonbinder.eu/platforms/).
Drift brings in [sqlite3 3.9.5](https://pub.dev/packages/sqlite3). Its build
hook supplies SQLite without a separate native plugin. The optional
[drift_flutter 0.3.1](https://pub.dev/packages/drift_flutter/versions/0.3.1)
helper also depends on the obsolete `sqlite3_flutter_libs` and
`sqlcipher_flutter_libs` compatibility packages. Opening the file directly
avoids both.

Plan to store user-created trips in `trippulse.sqlite` under the
[application documents directory](https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html).
Resolve the filename against `Directory.uri` and pass the result to
`File.fromUri`. This avoids hard-coded paths and a direct `path` import.
Review temporary storage before opening the database on Android, where
the system temporary directory can be inaccessible. If using
`sqlite3.tempDirectory` as in the [Drift setup guide](https://drift.simonbinder.eu/setup/),
declare `sqlite3` directly before importing it.

### Trip domain (Phase 3.1.2)

`lib/features/trips/domain/models/` holds immutable values with field-based
equality and hashing. The domain imports no Flutter, Riverpod or database
APIs. The app does not yet call it.

| Model | Rules enforced by construction and copying |
| --- | --- |
| `Trip` | Non-blank name, origin and destination, inclusive ordered dates, transport, positive group size and preferences. Same-day, historical and round trips are valid. Modification cannot precede creation. |
| `TripStop` | One trip, a non-blank name and a zero-based position. Coordinates are optional as a pair. Latitude and longitude must be finite and within ±90° and ±180° respectively. |
| `ItineraryDay` | One trip, a calendar date and a positive day number. Day 1 is the start date, even if the first planned activity is later. |
| `ItineraryActivity` | One day, a non-blank title and a zero-based position. Stop, local start time and positive duration in minutes are independently optional. |

The [original](../prototypes/html-ui/script.js) and [Modern UI](../modernUI/script.js)
forms informed the transport and preference choices. Both motorcycle labels
map to `TransportMode.motorcycle`. `TripPreferences` holds optional budget
and pace choices and an immutable, order-independent set of interests.
Persist explicit enum `storageKey` values when storage is implemented.
Prototype limits, estimated routes and automatic departure schedules are
outside the domain rules. Departure can be a timed activity on day one.

- **Identity.** Call `newTripEntityId()` in `trip_id.dart` once for each
  new record. [uuid 4.7.0](https://pub.dev/packages/uuid/versions/4.7.0)
  (MIT) is now a direct dependency. Constructors accept canonical lowercase
  UUID v4 strings, so tests and future readers supply IDs explicitly.
  IDs can be issued offline. Account ownership and cloud synchronization
  remain outside this model.
  Copies preserve IDs, parents and creation time. Omit nullable edits to
  keep the value or pass a callback such as `notes: () => null` to clear it.
- **Time.** `CalendarDate` validates Gregorian year, month and day. It reads
  the supplied date fields directly and uses UTC midnight internally for
  day differences across timezone and daylight-saving changes. Duration
  includes both endpoints. Activity `startTime` is local minutes from
  midnight (0–1439), with null for unscheduled activities. Trip timestamps
  normalize to UTC. Callers supply `updatedAt` explicitly on edits.
- **Validation.** `validation/trip_validation.dart` defines
  `TripValidationException` with a field and message. Checks run in release
  builds. Given parent context, `ItineraryDay.validateFor` checks trip ID,
  range and day offset. `ItineraryActivity.validateFor` checks day ID and
  the exact stop and its trip when linked. Overlap detection needs the
  wider itinerary and remains deferred.

#### Repository and database obligations

The [TripRepository interface](../apps/mobile/lib/features/trips/domain/repositories/trip_repository.dart)
groups trip, stop, day and activity operations so an implementation can
enforce ownership and coordinated changes in a single transaction. It
specifies async reads, trip watches and separate insert and update operations.
Only single-trip reads and watches return null for absence. Missing parents
or write targets, duplicate IDs, integrity conflicts and storage errors
use distinct `TripRepositoryFailure` values.

Future storage must recheck ownership and contextual rules on every write,
including same-trip stop links. Order trips by start date then ID, days by
unique date per trip and siblings by position then ID. Reorder only a complete
permutation of siblings, atomically assigning contiguous positions from zero.
Reject date edits that exclude any day. Preserve remaining dates and activities
and recompute day numbers when the start moves. Explicit trip deletion
removes all children. Day deletion removes its activities. Stop deletion
clears stop references while preserving activities. The
[validation record](mobile-setup.md#phase-312-validation) covers model checks.
Storage and transaction tests come later.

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
   [validation record](mobile-setup.md#phase-27-validation) covers the foundation.
3. **Phase 3** covers core trip planning and local data management. Domain
   models and repository contracts (3.1.2) precede the database schema and
   implementation (3.1.3), repository and Riverpod integration (3.1.4), and
   persistence testing (3.1.5).
4. **Later** — deliver features incrementally, add GitHub Actions, and validate
   iOS on macOS before considering distribution. Review platform support,
   license obligations, maintenance, usage limits and operating costs before
   adopting a package or service. Free tiers have limits. Provisioning services
   and paid resources requires owner approval.
