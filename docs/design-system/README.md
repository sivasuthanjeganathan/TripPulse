# TripPulse mobile design system

## Modern Classic · Phase 2.5.1

Use Porcelain & Royal Blue in light mode and Midnight Graphite in dark mode.
Let type, whitespace and neutral surfaces establish hierarchy. Reserve blue
for the brand, the primary action, focus and selection. Use inset separators
within related settings. Keep ordinary controls free of gradients.

The foundation dashboard places the headline and build notice directly on
the canvas. The Nine Arch Bridge scene is temporary. For production travel
screens, choose high-quality licensed editorial photography with a clear
purpose and a location caption. Keep text on a quiet surface and avoid
stacking cards around each section.

[Compare the Phase 2.5 and 2.5.1 dashboards](trippulse_comparison.png)
in both modes. This fixed comparison uses the archived and revised Flutter
captures. The current previews below can be regenerated independently.

## Logo usage

- Use the [official TripPulse artwork](../../apps/mobile/assets/branding/README.md)
  where brand identification matters, such as startup, onboarding,
  authentication and About screens.
- Prioritize meaningful content, screen titles and functional controls in
  the main app. Keep permanent logos out of app bars. The dashboard and
  showcase each keep one trailing control above the existing heading.
- Never recolor or recreate the official logo. Preserve its original gradient
  and proportions. Use normal typography for mentions of TripPulse in prose.

## Reusable components · Phase 2.6

Import [components.dart](../../apps/mobile/lib/shared/components.dart) for
the shared widgets and helpers. They read the existing Material theme and
accept values and callbacks from their host. Screens own input, selection
and operation state. Keep routes, providers and services outside the components.

| Source in `lib/shared/` | Use |
| --- | --- |
| [app_button.dart](../../apps/mobile/lib/shared/app_button.dart) | `AppButton` maps primary, secondary, outlined and text variants to the themed Material buttons. `AppIconButton` requires a tooltip. Both block activation while loading or when `onPressed` is null. |
| [app_text_field.dart](../../apps/mobile/lib/shared/app_text_field.dart) | `AppTextField` integrates with `Form`. Use `AppFieldKind.text` for standard input, `password` for an obscured field with a visibility toggle and `search` for a clear action and search keyboard key. |
| [app_content.dart](../../apps/mobile/lib/shared/app_content.dart) | `AppCard` adds content padding. `AppSectionHeader` marks headings and optionally adds supporting text. `AppSettingsRow` provides a selected checkmark and optional inset divider. `AppSelectionChip` follows the caller's selection and motion preference. |
| [screen_body.dart](../../apps/mobile/lib/shared/screen_body.dart) | Use `ScreenBody` below an app bar for short, scrollable screens with safe insets and a bounded width. |
| [app_loading_indicator.dart](../../apps/mobile/lib/shared/app_loading_indicator.dart) | `AppLoadingIndicator` shows indeterminate progress or a static hourglass with reduced motion. Use a determinate Material indicator when progress is known. |
| [app_feedback.dart](../../apps/mobile/lib/shared/app_feedback.dart) | Pair `AppStatusBadge` or `AppInlineMessage` with an `AppStatus` for a themed icon and label. Use `AppStateView.loading`, `.empty`, `.error` or `.offline` in a scrollable region. Error and offline states accept `onRetry`. Use `showAppSnackBar` for transient feedback. |
| [app_overlays.dart](../../apps/mobile/lib/shared/app_overlays.dart) | `showAppDialog<T>` and `showAppBottomSheet<T>` return a typed result or null. `showAppConfirmation` returns true only after explicit confirmation. Sheets manage scrolling, safe areas and keyboard insets. |
| [app_bar.dart](../../apps/mobile/lib/shared/app_bar.dart) | `appearanceAppBar` provides a compact, trailing appearance control for a screen with its own heading. Its tooltip describes the action. |
| [app_logo.dart](../../apps/mobile/lib/shared/app_logo.dart) | `AppLogo.wordmark()` and `AppLogo.mark()` use the transparent official PNGs. Supply a suitable light surface in branding contexts. Pass `semanticLabel: null` for a decorative duplicate. |

### Choosing a component

Start with the themed Material widget for a standard interaction. Use a
shared wrapper when it adds behavior, accessibility or a repeated layout.
For example, use a plain `Card` for full-width artwork or a group of tiles
with their own padding. Use `AppCard` for a padded block of content.
Use a regular `AppBar` for titled screens with a back button. The theme
already styles `NavigationBar` and `NavigationDestination`. Supply an
outlined icon, a filled `selectedIcon` and a short label. Keep destination
selection in the host and pass `AppMotion.duration(context, AppMotion.component)`
to the bar's `animationDuration`.

### Examples

These fragments use callbacks and state supplied by the parent widget.

```dart
import 'package:trippulse/shared/components.dart';

AppButton buildSaveButton(bool saving, void Function() save) => AppButton(
  label: saving ? 'Saving…' : 'Save',
  loading: saving,
  onPressed: save,
);

AppTextField buildSearch(void Function(String) search) => AppTextField(
  label: 'Search',
  kind: AppFieldKind.search,
  onChanged: search,
);
```

Use `validator` for local form rules or `errorText` to force an external
error until it is cleared. A standard field accepts `prefixIcon` and
`suffixIcon`. Search and password reserve the trailing slot. The caller
disposes any controller or focus node it supplies.

```dart
final confirmed = await showAppConfirmation(
  context,
  title: 'Reset filters?',
  message: 'This clears the current selection.',
  confirmLabel: 'Reset',
);
if (context.mounted && confirmed) {
  resetFilters();
  showAppSnackBar(context, 'Filters reset');
}
```

### Accessibility and maintenance

- Give each action a clear label or tooltip. Let Material handle focus,
  keyboard activation and disabled semantics. Include the meaning of a
  status in text. Use `liveRegion: true` for important inline updates.
- Keep touch targets at least 48 dp. Wrap groups of actions and chips at
  narrow widths. Let text scale and provide a scrolling parent for states.
  The sheet builder expects content that can determine its own height.
- Use `AppMotion` for optional motion. Loading labels remain available
  when animations are disabled or accessible navigation is enabled.
- Before adding a component, check [component themes](../../apps/mobile/lib/core/theme/component_themes.dart)
  and this inventory for an existing fit. Place shared behavior in
  `lib/shared/`, reuse the existing tokens and export it from `components.dart`.
  Keep feature-specific behavior in the feature.
- Add a working example to the isolated showcase and a focused widget test.
  Check both themes, keyboard and touch operation, 200% text and reduced
  motion. Run `flutter analyze` and `flutter test --concurrency=1` in
  `apps/mobile` before refreshing affected previews.

## Flutter previews

| View | Light | Dark |
| --- | --- | --- |
| Dashboard header | [Light](trippulse_header_light.png) | [Dark](trippulse_header_dark.png) |
| Dashboard | [Light](trippulse_dashboard_light.png) | [Dark](trippulse_dashboard_dark.png) |
| Appearance | [Light](trippulse_appearance_light.png) | [Dark](trippulse_appearance_dark.png) |
| Foundations and components | [Light](trippulse_design_system_light.png) | [Dark](trippulse_design_system_dark.png) |
| Dialog | [Light](trippulse_dialog_light.png) | [Dark](trippulse_dialog_dark.png) |
| Bottom sheet | [Light](trippulse_sheet_light.png) | [Dark](trippulse_sheet_dark.png) |

The [capture test](../../apps/mobile/test/design_system_preview_test.dart) loads
the bundled Inter and Material Icons fonts into the Flutter test engine. It
captures 412 × 892 logical pixels at 2× resolution, with a taller viewport
for the full catalog. It omits native system bars and the startup sequence.
The dashboard and Appearance captures use the real application router.
The header previews show the app bar from the same dashboard frames.

From the repository root, launch the interactive [showcase](../../apps/mobile/test/support/design_system_showcase.dart)
on a connected device or regenerate the PNGs headlessly.

```sh
cd apps/mobile
flutter run -t test/support/design_system_showcase.dart
flutter test --dart-define=CAPTURE_DESIGN_SYSTEM=true test/design_system_preview_test.dart
```

The showcase lives under `test/`. Hold an enabled button to inspect its
pressed state. Edit the fields to check validation, visibility, focus and
clearing. The catalog captures show the focused search field. **About**
displays the two logo assets. **Dialog** resets the sample filters after
confirmation and **Sheet** switches the preview theme. The bottom bar
only changes the example selection. Ordinary test runs leave images untouched.

## Using the theme

Import [trip_pulse_theme.dart](../../apps/mobile/lib/core/theme/trip_pulse_theme.dart)
for the theme, semantic extension and tokens. Use Material widgets directly.
The app follows device brightness on each new launch. A Riverpod override
lasts for the current session, including navigation between screens.

```dart
final theme = Theme.of(context);
final heading = theme.textTheme.headlineSmall;
final warning = theme.semantic.warning;
```

Pair a status label and an appropriate icon with `warning.onContainer` on
`warning.container`. Use `warning.foreground` for plain surfaces. Reserve
`base` for accents. A color by itself cannot communicate a status.

### Functional colors

[AppPalette](../../apps/mobile/lib/core/theme/app_colors.dart) defines the
functional colors. [TripPulseTheme](../../apps/mobile/lib/core/theme/trip_pulse_theme.dart)
maps them to Material roles shared by both regular and reduced-motion builds.
Use the current theme inside widgets so platform brightness changes propagate.

| Role | Light 2.5 | Porcelain 2.5.1 | Dark 2.5 | Graphite 2.5.1 |
| --- | --- | --- | --- | --- |
| Canvas · scaffold | #F6F8FC | #FAFAF9 | #0D1525 | #111214 |
| Surface | #FFFFFF | #FFFFFF | #152136 | #191B20 |
| Secondary · surfaceContainerLow | #F8FAFD | #F2F3F5 | #19273E | #22252B |
| Dialog and sheet · surfaceContainerHigh | #FFFFFF | #FFFFFF | #152136 | #292D35 |
| Text · onSurface | #142440 | #171A20 | #E3EBF9 | #F4F5F7 |
| Supporting text · onSurfaceVariant | #637189 | #5F6673 | #9EADC4 | #A5ACB8 |
| Action · primary | #2563EB | #2454D6 | #83ACFF | #A3BCFF |
| Action text · onPrimary | #FFFFFF | #FFFFFF | #0D1525 | #111214 |
| Soft accent · primaryContainer | #EFF6FF | #EDF2FF | #182C4C | #202B45 |
| Decorative border · outlineVariant | #E3EAF4 | #E5E7EB | #283953 | #30343B |
| Control boundary · outline | #76849B | #797F8A | #8396B3 | #868F9F |

Secondary actions use the neutral secondary surface. Selected chips
pair the soft accent with a checkmark. Settings use a checkmark on the same
surface as the other rows. Selected navigation destinations use a filled icon
and a stronger label without a colored pill. The preview bar is isolated
from the app router.

The shared brand colors are blue #2563EB, deep blue #1E3A8A, sky #38BDF8,
cyan #06B6D4, navy #0F172A and soft blue #EFF6FF. Keep gradients for the
illustrated hero and occasional accents.

| Semantic role | Light base | Dark base | Light label on container | Dark label on container |
| --- | --- | --- | --- | --- |
| Success | #16A34A | #4ADE80 | 7.62:1 | 9.73:1 |
| Error | #DC2626 | #F87171 | 7.41:1 | 8.05:1 |
| Warning | #D97706 | #FBBF24 | 7.83:1 | 9.61:1 |
| Information | #2563EB | #60A5FA | 9.52:1 | 8.81:1 |
| Neutral | #64748B | #94A3B8 | 9.45:1 | 9.45:1 |

The [contrast tests](../../apps/mobile/test/theme_test.dart) calculate relative
luminance using Flutter colors and composite button state layers. They check
4.5:1 for normal text and 3:1 for control boundaries and indicators.

| Checked pair | Light | Dark |
| --- | --- | --- |
| Body on surface | 17.43:1 | 15.79:1 |
| Secondary text on scaffold | 5.53:1 | 8.20:1 |
| Filled button label on primary | 6.34:1 | 9.99:1 |
| Secondary button label | 15.70:1 | 14.08:1 |
| Selected chip label on soft accent | 5.66:1 | 7.50:1 |
| Input boundary on neutral fill | 3.63:1 | 4.71:1 |
| Focus ring on focused input | 6.34:1 | 9.18:1 |
| Error text on secondary surface | 5.83:1 | 7.05:1 |
| Disabled filled button label | 4.67:1 | 5.47:1 |
| Supporting text in modals | 5.78:1 | 6.04:1 |

The decorative border on the ordinary surface measures only 1.24:1 in
light mode and 1.38:1 in dark mode. Use `outline` for enabled control edges
and a 2 dp high-contrast ring for focused buttons and fields. The light
error base on the secondary surface measures 4.35:1. Keep that combination
for indicators and use `semantic.error.foreground` for error text.

Inactive controls can have quieter outlines and Material further dims disabled
chips. Keep essential instructions outside disabled controls. Tests cover
the resolved state colors, tap targets, keyboard entry to Appearance, 200%
text scaling and scrolling with a simulated keyboard inset. Device and
screen-reader review still matter.

## Typography and layout

The upright [Google Fonts Inter distribution](https://github.com/google/fonts/tree/main/ofl/inter)
is bundled locally as `assets/fonts/inter/InterVariable.ttf` with the
[original SIL Open Font License 1.1](../../apps/mobile/assets/fonts/inter/OFL.txt).
The file is the original `Inter[opsz,wght].ttf` with a shorter local name.
Its SHA-256 is `29160a80ff49ddcab2c97711247e08b1fab27a484a329ce8b813d820dc559031`.
Flutter's [variable weight support](https://docs.flutter.dev/release/breaking-changes/font-weight-variation)
maps `FontWeight` directly to the weight axis. Text uses 400, 500 and 600.
Missing glyphs fall back to installed Noto Sans Sinhala, Noto Sans Tamil
and platform fonts. Script coverage depends on the operating system.

| Role | Size / line height | Weight |
| --- | --- | --- |
| Display | 36 / 42 | 600 |
| Headings | 30 / 36, 24 / 31, 20 / 27 | 600 |
| Title | 16 / 23 | 500 |
| Body | 16 / 25, 15 / 22, 13 / 19 | 400 |
| Button | 16 / 22 | 600 |
| Caption | 13 / 18 | 500 |

- Use the 4, 8, 12, 16, 20, 24, 32, 40, 48 and 64 dp spacing scale.
  The safe scrollable body uses 20 dp horizontal padding, a 600 dp
  maximum content width and system text scaling.
- Buttons have a 52 dp minimum height. Target at least 48 × 48 dp for
  interaction. Standard icons are 24 dp, compact icons 16 or 20 dp and
  feature icons 32 dp.
- Use 8 dp small corners, 10 dp controls, 16 dp cards, 20 dp dialogs
  and 24 dp sheets. Light cards use elevation 1 and modals 2.
  Dark surfaces use tonal separation and flat elevation.
- Micro-interactions use 140 ms, theme changes 200 ms and Android screen
  transitions 280 ms with predictive back. Other platforms keep their
  platform transitions. Use `AppMotion.duration(context, duration)` for
  optional motion. Disabled animations or accessible navigation skip
  route and theme transitions. [Startup branding](../branding/android-startup.md)
  retains its own approved timing and reduced-motion handling.
