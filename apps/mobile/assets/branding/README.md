# TripPulse branding

[View the Phase 2.1 preview](../../../../docs/branding/trippulse_branding_preview.png)
for the original, both wordmarks, separated layers, size samples and reconstruction.
The four PNGs below are bundled individually. Their paths are in
[`BrandingAssets`](../../lib/core/assets/branding_assets.dart).

## Native geometry

The [official source](../../../../logo/TripPulse%20Blue%20Gradient%20Wordmark.png)
is a 1672 × 941 RGB PNG with an opaque near-white background. The crop removes
127 px left, 312 px top, 116 px right and 303 px bottom. No runtime asset has
added padding or scaling.

All boxes use pixel coordinates from the top left, with the right and bottom
edges excluded. Each tuple gives (left, top, right, bottom).

| PNG | Format | Size in px | Source box | Box in cropped wordmark |
| --- | --- | --- | --- | --- |
| `trippulse_wordmark.png` | RGB | 1429 × 326 | (127, 312, 1556, 638) | (0, 0, 1429, 326) |
| `trippulse_wordmark_transparent.png` | RGBA | 1429 × 326 | (127, 312, 1556, 638) | (0, 0, 1429, 326) |
| `trippulse_mark.png` | RGBA | 234 × 263 | (127, 321, 361, 584) | (0, 9, 234, 272) |
| `trippulse_wordmark_remainder.png` | RGBA | 1258 × 326 | (298, 312, 1556, 638) | (171, 0, 1429, 326) |

To reconstruct the transparent wordmark, place the T at **(0, 9)** and the
remaining letters at **(171, 0)** on a transparent 1429 × 326 canvas. The
second layer starts 171 px right and 9 px above the T. Their boxes overlap by
63 px horizontally, but no visible pixels overlap. Scale the two layers and
their offsets together to preserve alignment.

## Regenerate and check

From the repository root, run the [generator](../../../../tools/prepare_branding.py)
with Python 3, Pillow and the DejaVu Sans regular and bold fonts. On Ubuntu
the packages are `python3-pil` and `fonts-dejavu-core`. The script was tested
with Pillow 10.2.0. Flutter has no image-processing dependency.

```sh
python3 tools/prepare_branding.py
```

The generator checks the source SHA-256 before writing the four PNGs and
the preview. The RGB crop retains the original pixels. For transparency, it
separates the blue artwork from the background using red-channel contrast,
then estimates edge coverage from nearby interior pixels and removes the
white matte. Original edge alpha cannot be recovered uniquely from an RGB
image. Opaque gradient colors are preserved.

A four-connected flood fill isolates the T, keeping the adjacent r in the
second layer. The script decodes the saved PNGs, checks every retained pixel
against the source over white and compares the recomposed RGBA bytes with
the transparent wordmark. The preview shows the mark at
48, 72, 96, 144 and 192 px high without a launcher mask. The deepest blues
have limited contrast on the app's dark background (`#0D1525`).
