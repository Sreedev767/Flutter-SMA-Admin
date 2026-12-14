/// DormIn Phase 3 Canonical Design System (`/core/design`).
///
/// Single source of truth for:
/// - **Step 1 Tokens:** WCAG AA Light & Pure OLED Dark colors, 7 canonical
///   domain statuses (with Indigo/Blue Occupied distinct from Overdue Red and
///   Brand Crimson), locally bundled `Plus Jakarta Sans` + `Noto Sans Malayalam`
///   typography with tabular INR figures, 4pt spacing, G2 squircle radii
///   (`20/14/12`), elevation, and reduced-motion-safe animation tokens.
/// - **Step 2 Components:** `AppButton`, `AppCard`, `StatusChip`, `AmountText`,
///   `SectionHeader`, `EmptyState`, `ErrorState`, `OfflineState`,
///   `PermissionDeniedState`, `SkeletonLoader`, `BottomSheetScaffold`,
///   `AppTextField`, `ChipSelector`, `StepperField`, `DatePresetPicker`,
///   `AmountQuickChips`, `SearchableSelectorSheet`, `TopLevelHeader`,
///   `DrillDownHeader`, and `MaxWidthContainer`.
library;

// Tokens & Theme Extension
export 'theme/design_theme_extension.dart';
export 'tokens/design_colors.dart';
export 'tokens/design_elevation.dart';
export 'tokens/design_motion.dart';
export 'tokens/design_radii.dart';
export 'tokens/design_spacing.dart';
export 'tokens/design_typography.dart';

// Canonical Components
export 'components/amount_quick_chips.dart';
export 'components/amount_text.dart';
export 'components/app_button.dart';
export 'components/app_card.dart';
export 'components/app_feedback_states.dart';
export 'components/app_text_field.dart';
export 'components/bottom_sheet_scaffold.dart';
export 'components/chip_selector.dart';
export 'components/date_preset_picker.dart';
export 'components/design_headers.dart';
export 'components/max_width_container.dart';
export 'components/searchable_selector_sheet.dart';
export 'components/section_header.dart';
export 'components/status_chip.dart';
export 'components/stepper_field.dart';
