# DormIn Design System (`lib/core/design`)

Single source of truth for DormIn's Light (Apple HIG Grouped) and Pure OLED Dark UI tokens and reusable components.

Import via one barrel:
```dart
import 'package:admin_app/core/design/design.dart';
```

Access semantic tokens via `context.ds`, `context.designColors`, or `context.designText`. Never use raw `Colors.*`, `Color(0x...)`, `AppTheme.*`, or `DashboardColors.*` in feature code.

## Tokens
- **Colors (`tokens/design_colors.dart`):** DormIn Crimson (`#E11D48` / `#BE123C`) is brand-only (primary buttons, links, active accents). Every ink/surface and status pair meets WCAG 2.1 AA (`>= 4.5:1`).
- **7 Canonical Statuses (`DormInStatus`):** `vacant` (Green), `occupied` (Indigo/Blue — distinct from Overdue Red and Brand Crimson), `maintenance` (Slate), `notice` (Orange), `due` (Warm Amber), `overdue` (Red), `paid` (Emerald).
- **Typography (`tokens/design_typography.dart`):** Bundled local `Plus Jakarta Sans` (`400..800`) + bundled local `Noto Sans Malayalam` (`400..700`) fallback in `pubspec.yaml`. Zero runtime font fetching (`google_fonts` removed). Min body size `14sp`. `FontWeight.w800` is reserved strictly for Home KPI `display` / `moneyDisplay`; `titleLarge` uses `w700`.
- **Spacing & Layout (`tokens/design_spacing.dart`):** Strict 4pt grid (`s0..s64`), `minTouchTarget = 48dp`, gutters `16dp` mobile / `24dp` desktop, `maxFormWidth = 640`, `maxDataWidth = 1040`.
- **Radii (`tokens/design_radii.dart`):** Apple G2 squircle (`cornerSmoothing: 0.7`): `card = 20`, `tile = 14`, `chip = 12`, `sheet = 28`, `pill = 999`.

## Component Catalog & Migration Map

| Canonical Component | When to Use | Replaces (Legacy Widgets) |
|---|---|---|
| **`AppButton`** | All primary, secondary, destructive, text, and compact pill CTAs (regular `50dp` or compact pill with `>= 48dp` hit box, loading/disabled, web hover/focus). | `IosG2Button`, legacy `design_system/.../AppButton`, `ElevatedButton`, `OutlinedButton`, `TextButton`, `CupertinoButton`, `_AirbnbGradientButton`, custom `GestureDetector` pills |
| **`AppCard`** | Grouped content cards, KPI blocks, interactive list cards (`DesignRadii.card = 20`, Light shadow / Dark hairline border). | `IosG2Card`, legacy `design_system/.../AppCard`, ad-hoc rounded `Container`s |
| **`StatusChip`** | Displaying any of the 7 domain statuses (`DormInStatus`) on bed tiles, bookings, residents, dues, and tasks. | `AppBadge`, `BedStatusStyle` inline pills, ad-hoc status `Container`s |
| **`AmountText`** | Every ₹ currency figure (`display`, `title`, `body`, `caption`) with Indian digit grouping (`₹1,24,500`) and tabular figures. | `formatInr(...)` + manual `Text(...)`, unformatted `₹${...}` strings |
| **`SectionHeader`** | Section titles with optional subtitle and trailing action (`>= 48dp`). | Inline section title `Row`s / `Padding(child: Text(...))` |
| **`EmptyState`** | Zero-data screens/lists with optional primary CTA. | Feature-local empty `Column`s and legacy `app_states.dart` |
| **`ErrorState`** | Failed data loads with built-in Retry CTA and retrying spinner. | Ad-hoc error `Text`s / SnackBar-only load failures |
| **`OfflineState`** | Offline placeholder card when live data cannot be fetched. | Feature-local offline placeholders |
| **`PermissionDeniedState`** | Fail-closed RBAC access-denied card with Refresh Permissions CTA. | Inline `Access Restricted` containers |
| **`SkeletonLoader`** | Loading placeholders (`SkeletonLoader`, `SkeletonLoader.card`), reduced-motion safe. | Feature-specific shimmer/skeleton widgets and raw spinners |
| **`BottomSheetScaffold`** (`showDesignBottomSheet`) | Every modal bottom sheet (drag handle, sticky header, keyboard-safe scroll body, sticky CTA footer). | `IosG2BottomSheet`, `ModalSheetScaffold`, raw `showModalBottomSheet` |
| **`AppTextField`** | Every text input and search box (inline validation, `maxLength` + counter, working reactive `×` clear button fixing `BUG-33`, dark-safe fixing `DS-01`). | `IosG2TextField`, legacy `design_system/.../AppTextField`, raw `CupertinoTextField`, `AppSearchBar`, raw `TextFormField` |
| **`ChipSelector`** | Single- or multi-select filter/category chips (`>= 48dp` targets, hover/focus). | Raw `ChoiceChip`, `FilterChip`, custom `GestureDetector` filter chips |
| **`StepperField`** | Numeric quantity/floor/capacity inputs (`>= 48dp` `-`/`+` buttons, tabular value). | Ad-hoc `- / +` stepper `Row`s in room & property setup sheets |
| **`DatePresetPicker`** | Date fields with 1-tap `Today`, `Tomorrow`, `+1 Month`, and `Custom` calendar picker. | Raw `showDatePicker` tap rows in Check-In, Bookings, and Leave sheets |
| **`AmountQuickChips`** | 1-tap preset ₹ amounts for rent collection, deposits, and expenses. | Ad-hoc quick-amount `Wrap` chips |
| **`SearchableSelectorSheet`** (`showSearchableSelectorSheet`) | Picking rooms, beds, residents, staff, or categories with live search + `StatusChip`. | Raw `DropdownButton`, ad-hoc modal pickers |
| **`TopLevelHeader`** | Sticky left-aligned `24sp w700` header for top-level tab hubs. | Custom inline header `Container`s and non-sticky `Row` headers |
| **`DrillDownHeader`** | Centered `18sp w700` header with safe `canPop()` back button for sub-pages. | `IosMinimalAppBar`, `PageHeader`, raw Material `AppBar` |
| **`MaxWidthContainer`** | Desktop/Web width constraint on every page (`.form` `640px`, `.data` `1040px`). | Legacy unused `design_system/.../MaxWidthContainer` and 7 ad-hoc `ConstrainedBox` widths |

## Debug Gallery Preview
Run the interactive Light / Dark / Split gallery without logging in:
```powershell
flutter run -t lib/core/design/gallery/design_gallery_main.dart -d chrome
```
