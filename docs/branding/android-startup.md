# TripPulse startup

[Storyboard](trippulse_splash_storyboard.png) · [Animation preview](trippulse_splash_animation_preview.gif)

These are Flutter test-engine captures of the running overlay and dashboard
at 412 × 892 logical pixels. The test supplied a centered 96 dp mark in place
of an Android device measurement. The GIF pauses on the dashboard for 1.2 s
between loops. The app plays the transition once per root startup.

## Android handoff

The existing Flutter activity still uses LaunchTheme and NormalTheme. The
native resource `drawable-nodpi/trippulse_mark.png` is a byte-for-byte copy
of the [approved T](../../apps/mobile/assets/branding/trippulse_mark.png).
The launcher and native splash use separate geometry.

- API 24–30 centers the T in a 96 × 108 dp layer on white.
- API 31+ uses a static inset drawable on white in both system modes.
  The [Android splash specification](https://developer.android.com/develop/ui/views/launch/splash-screen)
  gives an unbacked icon a 288 dp canvas with a 192 dp visible circle.
  Insets of 33.334% horizontally and 31.268% vertically put the T at
  approximately 96 × 108 dp. Its corners fit within the circle. API 33+
  requests the icon when Android offers a choice of splash styles.
- The exit listener measures the icon view relative to the Flutter view.
  The [platform's foreground scaling](https://raw.githubusercontent.com/aosp-mirror/platform_frameworks_base/main/libs/WindowManager/Shell/src/com/android/wm/shell/startingsurface/SplashscreenIconDrawableFactory.java)
  expands the layer to 1.5 times the viewport. The artwork fills one third
  of that layer, so its width is half the measured icon view. Flutter divides
  the reported pixel coordinates and width by the device pixel ratio and
  derives height from the original 234 × 263 proportions.

The [root overlay](../../apps/mobile/lib/app/startup/startup_branding.dart)
starts the existing app immediately. It defers the first frame while caching
the two transparent PNGs. Failure or a two-second decode timeout bypasses
the animation. The first centered Flutter frame is submitted **before**
requesting the native measurement so Android can deliver the exit callback.
Flutter submits the adjusted frame before signaling release. If measurement
is unavailable after 350 ms, Flutter uses the nominal center and width.
Android also removes the view independently after 500 ms from the exit
callback or on activity destruction. These limits are failure guards.

## Motion

| Time | Action |
| --- | --- |
| 0–250 ms | Move and scale the T with `easeInOutCubic`. |
| 150–650 ms | Reveal the remaining PNG left to right with a soft alpha edge and `easeInOut`. Its 18 source-pixel translation settles with `easeOutCubic`. |
| 650–750 ms | Show the complete aligned wordmark. |
| 750–950 ms | Fade the white overlay with `easeInOut`. Fade the lettering by 890 ms with `easeOut` to reduce overlap with dashboard text. |

The [frame calculation](../../apps/mobile/lib/app/startup/branding_frame.dart)
centers the wordmark in the safe rectangle. Width is the smallest of 360
logical pixels, 74% of safe width and 1.55 times safe height. For scale
`s = width / 1429` and top-left origin `(X, Y)`, the T is at `(X, Y + 9s)`
and the rest at `(X + 171s, Y)`. Their sizes are `234s × 263s` and
`1258s × 326s`. See [approved geometry](../../apps/mobile/assets/branding/README.md).

The router stays mounted. Reduced motion or accessible navigation skips the
overlay, and returning to the app does not start another animation.

## Pixel 8 check

With USB debugging authorized, run from the repository root in Bash.

```bash
cd apps/mobile
adb="$HOME/Android/Sdk/platform-tools/adb"
"$adb" devices -l
read -r -p "Pixel 8 serial: " serial
"$adb" -s "$serial" install -r build/app/outputs/flutter-apk/app-debug.apk
"$adb" -s "$serial" shell am force-stop lk.trippulse.app
"$adb" -s "$serial" shell input keyevent KEYCODE_HOME
```

Tap TripPulse in the launcher. Inspect the center and size of the T through
the handoff, including the system bars. Check that the finished wordmark
reveals the dashboard, then go Home and resume from Recents. Repeat the
cold launch in dark mode and with Remove animations enabled. Check the
existing integration scenario on the same device with
`flutter test integration_test/app_test.dart -d "$serial"`.
