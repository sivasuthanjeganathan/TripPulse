# Ubuntu and Android setup

## Phase 3.1.3 validation

The [local trip database](mobile-architecture.md#local-trip-database-phase-313)
was checked on Ubuntu with Flutter 3.50.4 stable and Dart 3.14.4.
From `apps/mobile`, use the [generation commands](#local-database-tooling)
and the [foundation checks](#verify-the-foundation). To repeat the focused
and alternate timezone runs, use

```bash
flutter test test/core/database
TZ=America/New_York flutter test test/core/database test/features/trips/domain
```

| Check | Result |
| --- | --- |
| Dependencies and generation | `flutter pub get` left the lockfile unchanged. The generated Dart part and version 1 snapshot were byte-identical on repeat runs. |
| Formatting and analysis | All 58 Dart files passed. Flutter and Drift analyzers reported no issues. |
| Schema | The SQL export matched all 16 snapshot objects. The exported schema loaded into SQLite and passed integrity and foreign-key checks. Drift generated test helpers from the snapshot in a temporary directory. |
| Flutter tests | All 116 passed, including 86 existing and 30 database tests. The 63 domain and database tests passed in New York time. |
| Database tests | Verified empty initialization, indexes, typed reads and writes, raw constraint failures, ownership, date changes, cascades, stop unlinking, commit and rollback. A temporary background database preserved a linked trip and enforced foreign keys after close and reopen. Nonempty unversioned and newer files were refused without losing data. |
| Headless integration | Launch, change theme and return home passed with the expected missing native plugin warning. |
| Android builds | Debug and release passed ZIP and alignment checks. Both packaged SQLite for arm64-v8a, armeabi-v7a and x86_64. Debug verified with signature v2. Release matched Gradle's unsigned APK. |

These are host tests and compilation checks. The temporary directory
substitutes for native directory lookup. No app restart, mobile database
runtime, physical device, iOS or real schema upgrade was exercised.
Repository and Riverpod integration remain in Phase 3.1.4.

## Phase 3.1.2 validation

The [trip domain and repository contract](mobile-architecture.md#trip-domain-phase-312)
were checked on Ubuntu on 31 December 2026 using Flutter 3.50.4 stable
and Dart 3.14.4. Run the [foundation checks](#verify-the-foundation) for
the full suite. To repeat the focused tests across daylight-saving changes
from `apps/mobile`, run `TZ=America/New_York flutter test test/features/trips/domain`.

| Check | Result |
| --- | --- |
| Dependency resolution | `flutter pub get` passed. Only the classification of `uuid` 4.7.0 changed in the lockfile, from transitive to direct runtime. |
| Formatting and analysis | All 49 Dart files passed formatting checks. `flutter analyze` reported no issues. |
| Project tests | All 86 passed, including the 53 existing tests and 33 new domain tests. The 33 also passed with the New York timezone. |
| Headless integration | Launch, change to Dark and return home passed separately. The expected native plugin warning appeared. |
| Android debug | `flutter build apk --debug` passed. The APK signature verified with v2. |
| Android release | `flutter build apk --release` passed with the existing `CupertinoIcons` warning. The APK matches Gradle's unsigned output. |

Domain tests require no device or database. The Phase 3.1.2 run covered
model rules and parent checks. It excluded persistence, repository
operations, scheduling conflicts, iOS and physical devices.

## Phase 3.1.1 validation

On 31 December 2026, Flutter 3.50.4 stable and Dart 3.14.4 on Ubuntu
resolved the [local persistence packages](mobile-architecture.md#local-persistence-dependencies-phase-311)
without changing any of the 47 existing lockfile entries or SDK constraints.
The app still opens the same two screens and keeps appearance in memory.

| Check | Result |
| --- | --- |
| `flutter pub get` and `flutter pub deps --style=compact` | Passed. Four direct and 53 transitive packages added. |
| `dart run build_runner --help` and `dart run drift_dev identify-databases` | Passed. The scan found no databases. No source was generated. |
| `flutter analyze` and `flutter test` | No issues. All 53 existing tests passed. |
| Headless integration | Launch, select Dark in Appearance and return home passed separately in Flutter's test engine. |
| `flutter build apk --debug` | Built `app-debug.apk`. The debug signature verified with APK Signature Scheme v2. |
| `flutter build apk --release` | Built `app-release.apk`. It matches Gradle's unsigned output. The Phase 2 `CupertinoIcons` warning recurred. |

Both APKs passed ZIP integrity and alignment checks. They retain
`lk.trippulse.app` version `0.1.0+1`, minimum API 24 and target API 36.
Both include `libsqlite3.so` for arm64-v8a, armeabi-v7a and x86_64.
Phase 3.1.1 verified native packaging only. This run did not open a
database, build for iOS or use a physical device.

## Local database tooling

The [directory plugin](https://pub.dev/packages/path_provider) supports
Android API 24+ and iOS 13+, covering the project's API 24 and iOS 15
minimums. Use the existing native hosts. The first build may download
packages, Android tools and [SQLite binaries from GitHub releases](https://pub.dev/documentation/sqlite3/latest/topics/hook-topic.html).
Local storage requires no network service, account, key or paid resource.

From `apps/mobile`, regenerate after changing the schema, converters or
generator configuration. Use `dart run build_runner watch` for ongoing edits.

```bash
flutter pub get
dart run build_runner build
dart run drift_dev analyze
dart run drift_dev schema export lib/core/database/app_database.dart
```

Review and commit `lib/core/database/app_database.g.dart` with its sources.
`build.yaml` disables the optional manager API. The table, row and companion
APIs remain available. Keep `.dart_tool/`, `build/`, local database files and
SQLite sidecars out of version control. Never hand-edit generated files.

### Schema snapshots and future migrations

The initial [Drift snapshot](../apps/mobile/drift_schemas/drift_schema_v1.json)
is the version 1 baseline. Verify it without overwriting the file by running

```bash
check_dir="$(mktemp -d)"
dart run drift_dev schema dump lib/core/database/app_database.dart "$check_dir/"
cmp drift_schemas/drift_schema_v1.json "$check_dir/drift_schema_v1.json"
```

For a future schema change, retain each released snapshot. Increment
`AppDatabase.schemaVersion`, change the schema, regenerate the Dart part
and then run the [schema tools](https://drift.simonbinder.eu/migrations/exports/)
from `apps/mobile`.

```bash
dart run drift_dev schema dump lib/core/database/app_database.dart drift_schemas/
dart run drift_dev schema steps drift_schemas/ lib/core/database/schema_versions.dart
dart run drift_dev schema generate drift_schemas/ test/core/database/generated/
```

Implement explicit, data-preserving [migration steps](https://drift.simonbinder.eu/migrations/)
for supported paths and keep unsupported upgrades and downgrades as errors.
Never reset the file on failure. Use Drift's
[migration tests](https://drift.simonbinder.eu/migrations/tests/) to seed
each historical schema, migrate and compare it with fresh creation. Check
linked rows, values, constraints, triggers, indexes, `PRAGMA foreign_key_check`
and rollback on failure. Review the new snapshot and generated helpers with
the migration. Version 1 has creation and reopening tests only.

## Phase 2.7 validation

Validated on Ubuntu on 30–31 December 2026 with Flutter 3.50.4 stable,
Dart 3.14.4 and Android Build Tools 36.0.0. This run covered the local
Phase 2.6 changes on top of `9075eca`, including the untracked shared
components and tests. The owner subsequently completed the
[Pixel 8 checks](#pixel-8-verification) except for TalkBack.

| Check | Result |
| --- | --- |
| Formatting, analysis and Git whitespace | All 35 Dart files passed formatting verification. No analysis issues or whitespace errors. |
| Project tests | All 53 passed, including branding, startup, theme contrast, interaction, overlay and component tests |
| Accessibility and layout | Automated checks passed for labels, tap targets, keyboard activation, 200% text, keyboard insets, both themes and reduced motion |
| Headless integration | Launch, open Appearance, select Dark and return home passed in Flutter's test engine |
| Branding | Verified original source and T hashes, four Flutter PNGs, native T, Inter checksum, legacy and adaptive assets at five densities, matching monochrome alpha and safe-circle bounds |
| Android debug | Built `app-debug.apk` (189,932,626 bytes). The Android debug signature passed APK Signature Scheme v2 verification. |
| Android release | Built `app-release.apk` (49,393,853 bytes). It matches Gradle's unsigned output byte for byte. Release signing remains unconfigured. |
| Physical devices | ADB listed no device during this run. iOS requires macOS and Xcode. |

The [component library and showcase](design-system/README.md) use the
approved theme and tokens. Only the dashboard and Appearance are routed
in the app. The demonstration controls and sample navigation stay under
`test/`. Appearance overrides last only for the current app session.

### Build and audit notes

Both APKs identify `lk.trippulse.app` version `0.1.0+1`, minimum API 24
and target API 36. Both include arm64 code for the Pixel 8 and passed ZIP
integrity and alignment checks. The four Flutter branding assets, native T,
Inter and its license match their source files. All 15 launcher PNGs retain
their visible pixels and alpha. Release packaging changed RGB values only
under fully transparent pixels in four launcher images.

The release build warned about a missing `CupertinoIcons` font. The app
does not reference that font. The packaged Material font contains all six
icons used by the two Android screens, including Back. No runtime defect
was reproduced. Check the icons on the phone as part of visual review.
Use the signed debug build for installation. The unsigned release APK is
for compilation verification only.

Review of the current tree and a pattern scan of reachable Git history
found no tracked credentials, signing keys or compiled build artifacts.
The production imports use the existing Flutter, Material, Riverpod and
GoRouter dependencies. Theme, branding, platform, startup and dependency
files matched the approved baseline. TalkBack, release signing and iOS
verification remain outstanding.

## Check existing tools first

```bash
command -v flutter dart java adb
flutter --version
dart --version
java -version
flutter doctor -v
flutter devices
```

Use the Android toolchain section of `flutter doctor -v` to check the SDK and
Java paths Flutter actually selected. Linux desktop and Chrome checks do not
block the Android target.

## Install missing components only

1. **Flutter and Dart.** Use the official [Flutter SDK archive](https://docs.flutter.dev/install/archive)
   to download the stable Linux bundle for your CPU. Check that Git, curl,
   unzip, xz, zip and the OpenGL utility library are installed using Ubuntu's
   package manager. The package names are `git`, `curl`, `unzip`, `xz-utils`,
   `zip` and `libglu1-mesa`. Extract the downloaded archive in a user-owned
   directory outside the repository. For example, with one matching download
   and no existing Flutter installation at the destination, run

   ```bash
   mkdir -p "$HOME/develop"
   tar -xf "$HOME"/Downloads/flutter_linux_*-stable.tar.xz -C "$HOME/develop"
   "$HOME/develop/flutter/bin/flutter" --version
   "$HOME/develop/flutter/bin/dart" --version
   ```

   Dart ships with Flutter. If Flutter is outside your PATH, substitute the
   quoted executable paths above for `flutter` and `dart` in all commands.
   No shell configuration change is needed. The manifest requests Flutter
   3.47 or newer and Dart 3.13 through 3.x. Follow the [Linux installation instructions](https://docs.flutter.dev/install/manual)
   if the download format changes.

2. **Android Studio and Java.** The [Android Studio Linux prerequisites](https://developer.android.com/studio/install#linux)
   list `libc6:i386`, `libncurses5:i386`, `libstdc++6:i386`, `lib32z1` and
   `libbz2-1.0:i386`. Review the applicable libraries before installation. Package
   availability depends on the Ubuntu release. Download the Linux archive from
   [Android Studio](https://developer.android.com/studio). With one matching
   archive and a fresh destination, run

   ```bash
   tar -xzf "$HOME"/Downloads/android-studio-*-linux.tar.gz -C "$HOME"
   "$HOME/android-studio/bin/studio"
   ```

   Complete the setup wizard with the standard Android SDK location. Start
   with the bundled JDK. The project targets Java 17 bytecode. If a separate
   JDK is required, install `openjdk-17-jdk` via Ubuntu's package manager and
   select that JDK for Gradle in Android Studio. Check the CLI Java selection
   separately with `flutter doctor -v`.

3. **Android SDK.** Follow [Flutter's Android setup](https://docs.flutter.dev/platform-integration/android/setup).
   In **SDK Manager** select Android SDK Platforms 35 and 36, Platform-Tools,
   Build-Tools 36.0.0, Command-line Tools (latest), CMake 3.22.1, NDK
   (Side by side) 28.2.13676358 and Android Emulator if needed. Use
   **Show Package Details** to select versions. The JNI plugins used by
   `path_provider_android` compile against API 35. Gradle installed that
   platform and CMake 3.22.1 automatically during Phase 3.1.1. Check for
   any additional platform or NDK version requested by the Flutter SDK.
   Review the licenses interactively and rerun diagnostics.

   ```bash
   flutter doctor --android-licenses
   flutter doctor -v
   ```

4. **Gradle.** Use the Flutter CLI for Android builds. The Android project
   declares Gradle 9.5.0 and [Android Gradle Plugin 9.3.1](https://developer.android.com/build/releases/agp-9-3-0-release-notes)
   with [built-in Kotlin](https://docs.flutter.dev/release/breaking-changes/migrate-to-built-in-kotlin/for-app-developers).
   Flutter supplies the local wrapper scripts and JAR during Android setup.
   Gradle then downloads the distribution and build dependencies if uncached.
   These versions match the Flutter 3.50.4 project template. A global Gradle
   installation is unnecessary.

5. **Device.** In Android Studio **Device Manager**, create a phone emulator,
   choose a system image matching the host CPU, and start it. Hardware
   acceleration on Ubuntu may require KVM access. Alternatively enable
   Developer options and USB debugging on a test phone, connect a data cable
   and accept the debugging prompt on that phone. Run `flutter devices`
   and copy the Android device ID.

6. **Editor.** Open `apps/mobile/` in VS Code with the Flutter and Dart
   extensions, or install the Flutter and Dart plugins in Android Studio.
   Select the extracted Flutter SDK directory if prompted.

## Verify the foundation

From the repository root in Bash, run

```bash
cd apps/mobile
flutter pub get
dart format --output=none --set-exit-if-changed lib test integration_test
flutter analyze
flutter test --concurrency=1
flutter build apk --debug
flutter build apk --release
```

On the 8 GB Ubuntu laptop, use this subshell for the two builds. It limits
Gradle to one worker and a 1,408 MiB heap and runs Kotlin in the same
process. The limits apply only inside the subshell.

```bash
(
  export GRADLE_OPTS='-Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false -Dorg.gradle.daemon=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process -Dorg.gradle.jvmargs="-Xmx1408m -XX:MaxMetaspaceSize=512m -XX:ReservedCodeCacheSize=128m -XX:ActiveProcessorCount=2 -XX:+UseSerialGC"'
  flutter build apk --debug && flutter build apk --release
)
```

If formatting differs, format the affected handwritten files and regenerate
any affected Drift parts. Keep `pubspec.lock` under version control.
The Android debug APK should appear at `build/app/outputs/flutter-apk/app-debug.apk`.

To exercise the existing integration scenario without a device, run from
`apps/mobile/`. The temporary entry point calls the same test. The engine
reports that the native integration plugin is absent in this mode. This
run cannot exercise the launcher, Android splash handoff or TalkBack.

```bash
headless_dir="$(mktemp -d)"
printf "import 'file://%s/integration_test/app_test.dart' as integration;\nvoid main() => integration.main();\n" \
  "$PWD" > "$headless_dir/headless_app_test.dart"
flutter test --concurrency=1 "$headless_dir/headless_app_test.dart"
```

## Pixel 8 verification

To repeat the checks, unlock the Pixel 8. If Developer options
are hidden, tap **Settings → About phone → Build number** seven times.
Enable **System → Developer options → USB debugging**, connect a USB data
cable and accept the debugging prompt for this computer.

Start in the repository root in Bash. Use the same terminal for all steps.

```bash
cd apps/mobile
adb start-server
adb devices -l
flutter devices
```

Continue when the Pixel is listed as `device`. If it is `unauthorized`,
unlock the phone, approve the prompt and repeat detection. Enter the
serial from the first column. Check the model before installing.

```bash
read -r -p 'Pixel 8 serial: ' serial
adb -s "$serial" get-state
adb -s "$serial" shell getprop ro.product.model
adb -s "$serial" shell getprop ro.build.version.release
```

Build and launch the debug app. The device integration test is optional
for manual review. If running it, run it first so the normal application
replaces the test entry point afterward.

```bash
flutter pub get
export GRADLE_OPTS='-Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false -Dorg.gradle.daemon=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process -Dorg.gradle.jvmargs="-Xmx1408m -XX:MaxMetaspaceSize=512m -XX:ReservedCodeCacheSize=128m -XX:ActiveProcessorCount=2 -XX:+UseSerialGC"'
# Optional on-device integration. Uncomment to run before the normal build.
# flutter test integration_test/app_test.dart -d "$serial"
flutter build apk --debug
adb -s "$serial" install -r build/app/outputs/flutter-apk/app-debug.apk
adb -s "$serial" shell am start -W -n lk.trippulse.app/.MainActivity
```

For an attached session, use `flutter run --debug -d "$serial"` and
press `d` to detach before testing cold launches. If installation reports
a signing mismatch, stop and report it before removing the existing app.

For each **cold launch**, run the two commands below and then tap
TripPulse in the launcher. Hot reload and hot restart skip the native
launch path.

```bash
adb -s "$serial" shell am force-stop lk.trippulse.app
adb -s "$serial" shell input keyevent KEYCODE_HOME
```

For a **warm launch** check, return to Home, dismiss TripPulse from Recents
and start it again without force-stopping. If Android reports a launch state,
record it. A new activity may replay startup. If Android reports `COLD` or
`HOT`, leave the warm result unverified.

```bash
adb -s "$serial" shell am start -W -a android.intent.action.MAIN \
  -c android.intent.category.LAUNCHER -n lk.trippulse.app/.MainActivity
```

- [ ] **Launcher** — Check the centered gradient T on white, the TripPulse label and unclipped edges. If themed icons are enabled, check the launcher-tinted silhouette too.
- [ ] **Cold start** — With TalkBack and Remove animations off, launch in light and dark system modes. Check the centered T, one smooth wordmark reveal and fade to the dashboard, with no jump, repeated splash or stuck frame. The Flutter animation lasts about 950 ms.
- [ ] **Warm start** — Verify that a warm launch reaches a usable dashboard without duplicate animation, flashing or a stuck splash.
- [ ] **Reduced motion** — Enable **Remove animations** in Android Accessibility settings and cold-launch again. The native launch screen may appear briefly. The Flutter reveal should be skipped and the dashboard should respond immediately. Restore the original setting.
- [ ] **Dashboard and navigation** — Check the headline, illustration, caption, build notice and icons. The header has only the Appearance control. Open it and return using Android Back.
- [ ] **Appearance** — Try Light, Dark and Use device setting. With the last option selected, change the system theme and check that the app follows it.
- [ ] **Resume** — Select the opposite theme to the system. Go Home and tap the icon. Then switch apps and return via Recents without dismissing the task. While the same app session remains alive, verify that selection and navigation state survive and the splash does not replay.
- [ ] **Fresh process** — With the override still selected, force-stop and cold-launch. Expect Use device setting again. There is no persistent theme storage.
- [ ] **TalkBack** — Check focus order, headings, the Appearance label, announced theme selection, double-tap activation and Back. Confirm that decorative artwork and the splash do not trap focus.
- [ ] **Scaling and stability** — Increase both font and display size. Check scrolling, readable text and reachable controls on both screens. Look for overflow stripes, blank or frozen frames, rendering errors and crashes. Restore the original accessibility settings.

Report the Android version, pass or fail for each item and reproduction
steps for any failure. Record the on-device integration result separately
if run.

## iOS later

Use a Mac with Flutter, Xcode, its command-line tools and an iOS simulator.
Install CocoaPods if required by the selected Flutter SDK and plugins.
Run `flutter doctor -v`, `flutter pub get` and `flutter build ios --simulator`
from the app directory. Review any host migrations before accepting them.
The iOS target starts at [iOS 15](https://docs.flutter.dev/reference/supported-platforms)
and uses [FlutterSceneDelegate](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate).
Signing, store publication and release icons are outside this phase.

The approved Android application ID and iOS bundle identifier are
`lk.trippulse.app`. The iOS host still uses its plain launch storyboard.
The adaptive icon and native splash checks above apply to Android only.
