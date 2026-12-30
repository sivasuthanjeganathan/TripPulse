# TripPulse Android launcher icon

[Review the launcher preview](trippulse_launcher_icon_preview.png) for the
approved T, adaptive layers, mask and wallpaper simulations, safe circle and
legacy icons. The preview uses the generated PNGs. Launcher masks and themed
colors vary by device.

## Android resources

The [manifest](../../apps/mobile/android/app/src/main/AndroidManifest.xml)
uses `@mipmap/ic_launcher` for both `android:icon` and `android:roundIcon`.
The display name is TripPulse and the application ID is `lk.trippulse.app`.
All paths below are relative to
[`apps/mobile/android/app/src/main/res/`](../../apps/mobile/android/app/src/main/res/).

| Android version | Resources | Behavior |
| --- | --- | --- |
| API 24–25 | `mipmap-<density>/ic_launcher.png` | Legacy white disc with the gradient T and transparent corners. |
| API 26–32 | `mipmap-anydpi-v26/ic_launcher.xml` | Android masks the separate white background and transparent color foreground. |
| API 33+ | `mipmap-anydpi-v33/ic_launcher.xml` | Same adaptive layers, plus a monochrome layer for supported themed launchers. |

Both adaptive definitions use `values/ic_launcher_background.xml` for pure
white (`#FFFFFF`) and `mipmap-<density>/ic_launcher_foreground.png` for the T.
The white silhouette in `mipmap-<density>/ic_launcher_monochrome.png` uses
the exact same alpha as the scaled T. With themed icons enabled, the launcher
chooses the tint and intentionally replaces the blue gradient. The normal
icon keeps the gradient. See [Android's adaptive icon guidance](https://developer.android.com/develop/ui/compose/system/icon_design_adaptive).

## Placement for Phase 2.3

The [approved mark](../../apps/mobile/assets/branding/trippulse_mark.png) is
234 × 263 px. Use the top left of the **108 × 108 dp** layer as the origin.
Android's central 72 × 72 dp viewport starts at (18, 18). The 66 dp safe
circle is centered at (54, 54).

- Scale the T uniformly by **48 / 234 = 0.205128 dp per source pixel**.
  The ideal height is 53.9487 dp. At each density, round the height to the
  nearest pixel, giving a 48 × 54 dp raster footprint.
- Keep the crossbar horizontally centered. Its visual weight sits high, so
  the artwork center moves **4.5 dp down** from (54, 54) to (54, 58.5).
  The nominal padding is **30 left, 31.5 top, 30 right, 22.5 bottom** in dp.
  Round the top coordinate to the nearest pixel, with half pixels rounded up
  toward the top edge of the canvas.
- Relative to the 72 dp viewport, the nominal T starts at (12, 13.5).
  The 48 dp legacy canvas uses this composition at two-thirds scale.

Actual raster measurements are in pixels. The adaptive canvas and legacy
icon are square. Padding is listed left, top, right, bottom.

| Density | Adaptive side | T size | Scale (width / 234) | Padding | Legacy side |
| --- | ---: | ---: | ---: | --- | ---: |
| mdpi | 108 | 48 × 54 | 0.205128 | 30, 31, 30, 23 | 48 |
| hdpi | 162 | 72 × 81 | 0.307692 | 45, 47, 45, 34 | 72 |
| xhdpi | 216 | 96 × 108 | 0.410256 | 60, 63, 60, 45 | 96 |
| xxhdpi | 324 | 144 × 162 | 0.615385 | 90, 94, 90, 68 | 144 |
| xxxhdpi | 432 | 192 × 216 | 0.820513 | 120, 126, 120, 90 | 192 |

On Android 12 and later, the [system startup screen](https://developer.android.com/develop/ui/views/launch/splash-screen)
can automatically show this launcher icon on cold and warm starts. Android
may omit the icon background when it blends into the window. Phase 2.2
leaves the launch themes and Flutter startup unchanged.

For the future handoff, measure the system icon bounds on the target device.
If the visible viewport has side length `V`, the nominal T width is
`48 × V / 72` and its center is `4.5 × V / 72` below the viewport center.
For full adaptive layer bounds use 108 as the denominator. Keep the original
aspect ratio and account for the density rounding above. The
[wordmark geometry](../../apps/mobile/assets/branding/README.md) gives the
final placement of the T and remaining letters.

## Reproduce and verify

From the repository root, use Python 3, Pillow and DejaVu Sans regular and
bold, as in Phase 2.1. The [generator](../../tools/prepare_launcher_icons.py)
was tested with Pillow 10.2.0.

```sh
python3 tools/prepare_launcher_icons.py
```

The script verifies the source SHA-256 and white background, then writes
15 PNGs and the preview. Each density is downsampled directly from the
approved mark with bicubic filtering. The script decodes the outputs, checks
the two foreground alpha channels, tests every visible pixel center against
the safe circle and checks for clipping under circle, rounded-square,
squircle and teardrop masks. The adaptive layers contain no baked-in mask,
border or shadow. The manifest and adaptive XML files are maintained separately.
