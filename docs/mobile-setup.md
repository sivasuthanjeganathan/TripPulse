# Ubuntu and Android setup

## Phase 1 verification on Ubuntu, 30 December 2026

Flutter 3.50.4 stable and Dart 3.14.4 resolved 47 dependencies. The application
lockfile is retained. Formatting passed for all 12 Dart files, analysis found
no issues and all four unit and widget tests passed.

The debug build succeeded using Android Studio’s OpenJDK 25.0.4.1, Gradle
9.5.0, Android Gradle Plugin 9.3.1, Java/Kotlin 17 bytecode and Build Tools
36.0.0. The build installed Flutter’s requested NDK 28.2.13676358 alongside
NDK 30. The APK manifest confirms `lk.trippulse.app` version `0.1.0+1`,
compile and target API 36 and minimum API 24. The 154.4 MiB APK passed
`apksigner verify`.

The existing integration scenario passed in Flutter’s headless test engine
via a temporary test entry point. ADB found no Android device. The device test
and manual launch check below remain pending. iOS compilation and testing
require macOS.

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
   In **SDK Manager** select Android SDK Platform 36, Platform-Tools,
   Build-Tools 36.0.0, Command-line Tools (latest), CMake, NDK (Side by side)
   28.2.13676358 and Android Emulator if needed. Use **Show Package Details**
   to select versions. Check for any additional platform or NDK version
   requested by the selected Flutter SDK.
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
```

On the 8 GB Ubuntu laptop, the following command limits Gradle to one worker,
caps its heap at 1,408 MiB and runs Kotlin in the same process. Use it in
place of the last command. The settings apply only to this build.

```bash
GRADLE_OPTS='-Dorg.gradle.workers.max=1 -Dorg.gradle.parallel=false -Dorg.gradle.daemon=false -Dorg.gradle.project.kotlin.compiler.execution.strategy=in-process -Dorg.gradle.jvmargs="-Xmx1408m -XX:MaxMetaspaceSize=512m -XX:ReservedCodeCacheSize=128m -XX:ActiveProcessorCount=2 -XX:+UseSerialGC"' \
  flutter build apk --debug
```

If formatting differs, run `dart format lib test integration_test` and review the
changes. Keep `pubspec.lock` under version control.
The Android debug APK should appear at `build/app/outputs/flutter-apk/app-debug.apk`.

With a connected Android test phone or a manually started emulator, continue
from `apps/mobile/` with

```bash
flutter devices
read -r -p 'Android device ID: ' device_id
flutter test integration_test/app_test.dart -d "$device_id"
flutter run -d "$device_id"
```

Open Appearance, change theme, return home and check that the selection survives
navigation. Relaunching should restore the device setting.

## iOS later

Use a Mac with Flutter, Xcode, its command-line tools and an iOS simulator.
Install CocoaPods if required by the selected Flutter SDK and plugins.
Run `flutter doctor -v`, `flutter pub get` and `flutter build ios --simulator`
from the app directory. Review any host migrations before accepting them.
The iOS target starts at [iOS 15](https://docs.flutter.dev/reference/supported-platforms)
and uses [FlutterSceneDelegate](https://docs.flutter.dev/release/breaking-changes/uiscenedelegate).
Signing, store publication and release icons are outside this phase.

The approved Android application ID and iOS bundle identifier are
`lk.trippulse.app`. Neither has been registered with an external service.
