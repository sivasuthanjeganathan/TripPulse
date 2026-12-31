# Mobile architecture and roadmap

## Application boundaries

The mobile project lives in [apps/mobile](../apps/mobile/).

| Path | Responsibility |
| --- | --- |
| `lib/main.dart` | Start Flutter immediately. Add asynchronous work here only if the first frame depends on it. |
| `lib/app/` | Compose the app, startup overlay, theme selection and navigation. Keep route names out of feature widgets. |
| `lib/core/assets/` | Centralize paths to official branding assets. |
| [`lib/core/database/`](../apps/mobile/lib/core/database/) | Define the local SQLite schema, Drift row types, storage conversions and native connection. |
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
the device until the user overrides it. Startup and appearance settings
do not open the trip database.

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
The [setup guide](mobile-setup.md#local-database-tooling) covers generation.

| Locked package | Scope and purpose | Maintainer and license |
| --- | --- | --- |
| [drift 2.36.0](https://pub.dev/packages/drift) | Runtime queries and native SQLite executor | Drift project, MIT |
| [path_provider 2.1.7](https://pub.dev/packages/path_provider) | Runtime access to application directories | Flutter team, BSD-3-Clause |
| [drift_dev 2.36.0](https://pub.dev/packages/drift_dev) | Development builder for typed database code | Drift project, MIT |
| [build_runner 2.17.2](https://pub.dev/packages/build_runner) | Development tool that runs the builder | Dart team, BSD-3-Clause |

Drift brings in [sqlite3 3.9.5](https://pub.dev/packages/sqlite3). Its build
hook supplies SQLite without a separate native plugin. The optional
[drift_flutter 0.3.1](https://pub.dev/packages/drift_flutter/versions/0.3.1)
helper also depends on the obsolete `sqlite3_flutter_libs` and
`sqlcipher_flutter_libs` compatibility packages. Opening the file directly
avoids both.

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
The database persists explicit enum `storageKey` values.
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

Phase 3.1.4 must map rows to domain values, recheck parents and contextual
rules in write transactions and translate failures, including errors from
the background isolate. Use separate inserts and targeted updates. SQLite
`REPLACE` can delete a parent and cascade to children. Implement ordered
reads and trip watches that emit an initial snapshot and committed changes.
Riverpod will own and dispose the database and expose the repository.

### Local trip database (Phase 3.1.3)

[`AppDatabase`](../apps/mobile/lib/core/database/app_database.dart) accepts
a Drift executor. [`openAppDatabase()`](../apps/mobile/lib/core/database/database_connection.dart)
returns a lazily opened instance. On the first query, `path_provider` resolves
the application documents directory. `File.fromUri` resolves
`trippulse.sqlite` against the directory URI, then
[`NativeDatabase.createInBackground`](https://drift.simonbinder.eu/platforms/vm/)
runs native SQLite work on a background isolate. The caller owns the instance
and must await `close()`. There is no global instance, startup hook, provider
or sample data. Host tests inject `NativeDatabase.memory()` or a temporary
directory for the same lazy file connection.

Trips are user-created, irreplaceable content, which fits
[Documents](https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationDocumentsDirectory.html).
[Application Support](https://pub.dev/documentation/path_provider/latest/path_provider/getApplicationSupportDirectory.html)
is intended for supporting files. The database stays in app-specific storage
with no new storage permissions or sharing settings. It may be included in
[Android](https://developer.android.com/identity/data/autobackup) or
[iOS](https://developer.apple.com/library/archive/documentation/FileManagement/Conceptual/FileSystemProgrammingGuide/FileSystemOverview/FileSystemOverview.html)
backups subject to platform policy and settings. The app adds no encryption,
backup or restore service.

Version 1 creates the schema in a transaction on an empty database. It
refuses nonempty unversioned files and unsupported version changes. Drift's
`beforeOpen` enables foreign keys on every connection and sets
[`temp_store = MEMORY`](https://www.sqlite.org/pragma.html#pragma_temp_store).
With the [bundled SQLite build](https://pub.dev/documentation/sqlite3/latest/topics/hook-topic.html),
temporary tables and indexes use memory, avoiding reliance on an accessible
[Android temporary directory](https://drift.simonbinder.eu/setup/) or a
process-wide directory change. Large sorts can use more memory. Journals
and permanent data still use the database directory.

#### Schema and storage

[`schema.drift`](../apps/mobile/lib/core/database/schema.drift) declares
four strict tables. Each has an explicit, checked lowercase UUID v4 `TEXT`
primary key. Generated `*Row` types and companions are storage types, separate
from domain models. Updates cannot change an ID, owning parent or trip
creation timestamp. Required names, endpoints and titles reject blank text.
Notes are nullable text on trips, stops and activities.

| Table | Relationships and checks | Indexes beyond the primary key |
| --- | --- | --- |
| `trips` | Ordered inclusive dates, positive group size, transport and preferences, update at or after creation | Unique `(start_date, id)` supports trip ordering and the day foreign key |
| `trip_stops` | Trip deletion cascades. Optional REAL coordinates must be paired and in range. Position ≥ 0 | `stops_by_trip(trip_id, position, id)` |
| `itinerary_days` | Trip deletion cascades. Date within trip, positive day number and matching start date | Unique `(trip_id, date)` supports ordered reads. Unique `(trip_id, day_number)` prevents duplicate numbers |
| `itinerary_activities` | Day deletion cascades. Deleting a stop sets its nullable link to null. Position ≥ 0, optional local minutes 0–1439 and optional positive duration | `activities_by_day(itinerary_day_id, position, id)` and partial `activities_by_stop(trip_stop_id)` for non-null links |

[`storage_converters.dart`](../apps/mobile/lib/core/database/storage_converters.dart)
keeps serialization outside the domain.

- Calendar dates are signed integer days since 1970-01-01, from −719162
  through 100000000. The domain accepts 0001-01-01 through 275760-09-13.
  Integer order and subtraction work across the four-digit year boundary,
  leap days and daylight-saving changes. No local instant is involved.
- Trip timestamps are integer Unix microseconds decoded as UTC. Drift's
  [default integer mapping](https://drift.simonbinder.eu/dart_api/tables/)
  stores seconds. Activity times remain local minutes or null.
- Transport, nullable budget and nullable pace use checked text keys.
  Interests are a JSON array of sorted, unique keys, with `[]` for none.
  SQLite checks the array shape. Typed reads return an immutable set and
  throw `FormatException` for malformed encodings, non-string members,
  duplicates and unknown keys. No fallback preference is inferred.

#### Cross-record guarantees and remaining work

Activity insert and update triggers compare the day and linked stop's trip.
Foreign keys check existence. Identity triggers prevent later reparenting.
The domain and Drift coordinate converter reject non-finite values before
binding. Raw SQLite can treat NaN as null, making two NaNs indistinguishable
from an omitted pair. Sibling positions may tie, allowing updates
without transient uniqueness failures. Phase 3.1.4 must order siblings by
position then ID, keep positions dense from zero on insertion and removal,
preserve position on ordinary edits and validate complete permutations on
reorder. Activity overlap checks remain outside the database.

Day triggers check the trip range on inserts and updates. A trip edit
excluding any day fails immediately. Each day's virtual `expected_start`
equals `date - day_number + 1`. Its
[deferred foreign key](https://sqlite.org/foreignkeys.html#fk_deferred)
on `(expected_start, trip_id)` references `trips(start_date, id)`. Gaps
are valid. A start edit leaving inconsistent day numbers fails at commit.
The database never renumbers days automatically.

Phase 3.1.4 must update the trip and explicitly recompute affected numbers
in one transaction, preserving dates, IDs and activities. Process higher
numbers first when increasing and lower numbers first when decreasing to
avoid immediate uniqueness collisions. Test this through the repository,
including failure mapping and watch emissions. The
[database tests](mobile-setup.md#phase-313-validation) cover the underlying
SQL operations.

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
