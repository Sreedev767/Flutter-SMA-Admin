import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../design.dart';
import 'isometric_cutout_preview_page.dart';

/// Preview theme mode inside the debug-only [DesignGalleryPage].
enum DesignGalleryThemeMode { light, dark, sideBySide }

/// Debug-only Component & Token Gallery showcasing every `/core/design` token
/// and live Step 2 component in Light, Pure OLED Dark, Split Side-by-Side, and
/// 1.3x Text Scale modes.
///
/// Strictly guarded by [kDebugMode] — returns [SizedBox.shrink] in release
/// builds and registers no production routes.
class DesignGalleryPage extends StatefulWidget {
  final DesignGalleryThemeMode initialMode;

  const DesignGalleryPage({
    super.key,
    this.initialMode = DesignGalleryThemeMode.light,
  });

  @override
  State<DesignGalleryPage> createState() => _DesignGalleryPageState();
}

class _DesignGalleryPageState extends State<DesignGalleryPage> {
  late DesignGalleryThemeMode _mode;
  double _textScale = 1.0;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  @override
  Widget build(BuildContext context) {
    if (!kDebugMode) {
      return const SizedBox.shrink();
    }

    final isWide = MediaQuery.sizeOf(context).width >= 960;
    final effectiveMode =
        (_mode == DesignGalleryThemeMode.sideBySide && !isWide)
        ? DesignGalleryThemeMode.dark
        : _mode;

    final lightTheme = AppTheme.lightTheme();
    final darkTheme = AppTheme.darkTheme();
    final outerTheme = effectiveMode == DesignGalleryThemeMode.dark
        ? darkTheme
        : lightTheme;

    return Theme(
      data: outerTheme,
      child: CupertinoTheme(
        data: MaterialBasedCupertinoThemeData(materialTheme: outerTheme),
        child: Builder(
          builder: (themedCtx) {
            final c = themedCtx.designColors;
            final t = themedCtx.designText;
            return Scaffold(
              key: const Key('design_gallery_page'),
              backgroundColor: c.background,
              body: SafeArea(
                child: Column(
                  children: [
                    _GalleryControlBar(
                      mode: effectiveMode,
                      allowSideBySide: isWide,
                      textScale: _textScale,
                      onModeChanged: (m) => setState(() => _mode = m),
                      onTextScaleChanged: (s) => setState(() => _textScale = s),
                    ),
                    Expanded(
                      child: MediaQuery(
                        data: MediaQuery.of(themedCtx).copyWith(
                          textScaler: TextScaler.linear(_textScale),
                        ),
                        child: switch (effectiveMode) {
                          DesignGalleryThemeMode.light => Theme(
                            data: lightTheme,
                            child: CupertinoTheme(
                              data: MaterialBasedCupertinoThemeData(
                                materialTheme: lightTheme,
                              ),
                              child: const _GalleryCanvas(
                                key: Key('gallery_canvas_light'),
                                badgeLabel: 'LIGHT · APPLE HIG',
                              ),
                            ),
                          ),
                          DesignGalleryThemeMode.dark => Theme(
                            data: darkTheme,
                            child: CupertinoTheme(
                              data: MaterialBasedCupertinoThemeData(
                                materialTheme: darkTheme,
                              ),
                              child: const _GalleryCanvas(
                                key: Key('gallery_canvas_dark'),
                                badgeLabel: 'DARK · PURE OLED',
                              ),
                            ),
                          ),
                          DesignGalleryThemeMode.sideBySide => Row(
                            children: [
                              Expanded(
                                child: Theme(
                                  data: lightTheme,
                                  child: CupertinoTheme(
                                    data: MaterialBasedCupertinoThemeData(
                                      materialTheme: lightTheme,
                                    ),
                                    child: const _GalleryCanvas(
                                      key: Key('gallery_canvas_light'),
                                      badgeLabel: 'LIGHT · APPLE HIG',
                                    ),
                                  ),
                                ),
                              ),
                              Container(width: 1, color: c.divider),
                              Expanded(
                                child: Theme(
                                  data: darkTheme,
                                  child: CupertinoTheme(
                                    data: MaterialBasedCupertinoThemeData(
                                      materialTheme: darkTheme,
                                    ),
                                    child: const _GalleryCanvas(
                                      key: Key('gallery_canvas_dark'),
                                      badgeLabel: 'DARK · PURE OLED',
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        },
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignSpacing.s16,
                        vertical: DesignSpacing.s8,
                      ),
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border(top: BorderSide(color: c.divider)),
                      ),
                      child: Text(
                        'DEBUG-ONLY DESIGN GALLERY · Bundled Plus Jakarta Sans + Noto Sans Malayalam · Form 640px / Data 1040px',
                        textAlign: TextAlign.center,
                        style: t.caption.copyWith(color: c.textTertiary),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _GalleryControlBar extends StatelessWidget {
  final DesignGalleryThemeMode mode;
  final bool allowSideBySide;
  final double textScale;
  final ValueChanged<DesignGalleryThemeMode> onModeChanged;
  final ValueChanged<double> onTextScaleChanged;

  const _GalleryControlBar({
    required this.mode,
    required this.allowSideBySide,
    required this.textScale,
    required this.onModeChanged,
    required this.onTextScaleChanged,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s16,
        vertical: DesignSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Wrap(
        spacing: DesignSpacing.s12,
        runSpacing: DesignSpacing.s8,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: DesignRadii.decoration(
                  gradient: c.brandGradient,
                  radius: DesignRadii.chip,
                ),
                child: Icon(
                  CupertinoIcons.paintbrush_fill,
                  size: 18,
                  color: c.onBrand,
                ),
              ),
              const SizedBox(width: DesignSpacing.s12),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'DormIn Design System',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.title.copyWith(color: c.textPrimary),
                    ),
                    Text(
                      'Phase 3 · Tokens & Components (Debug Only)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          Wrap(
            spacing: DesignSpacing.s8,
            runSpacing: DesignSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Semantics(
                label: 'Switch gallery theme mode',
                child: CupertinoSlidingSegmentedControl<DesignGalleryThemeMode>(
                  key: const Key('gallery_theme_toggle'),
                  groupValue: mode,
                  children: {
                    DesignGalleryThemeMode.light: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignSpacing.s8,
                      ),
                      child: Text(
                        'Light',
                        style: t.labelCompact.copyWith(color: c.textPrimary),
                      ),
                    ),
                    DesignGalleryThemeMode.dark: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: DesignSpacing.s8,
                      ),
                      child: Text(
                        'Dark',
                        style: t.labelCompact.copyWith(color: c.textPrimary),
                      ),
                    ),
                    if (allowSideBySide)
                      DesignGalleryThemeMode.sideBySide: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: DesignSpacing.s8,
                        ),
                        child: Text(
                          'Split',
                          style: t.labelCompact.copyWith(color: c.textPrimary),
                        ),
                      ),
                  },
                  onValueChanged: (v) {
                    if (v != null) onModeChanged(v);
                  },
                ),
              ),
              AppButton(
                key: const Key('gallery_text_scale_toggle'),
                label: 'Scale ${textScale.toStringAsFixed(1)}x',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                onPressed: () =>
                    onTextScaleChanged(textScale == 1.0 ? 1.3 : 1.0),
              ),
              AppButton(
                key: const Key('gallery_open_cutouts_preview'),
                label: 'Isometric Cut-Outs',
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.compact,
                leadingIcon: CupertinoIcons.photo_on_rectangle,
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const IsometricCutoutPreviewPage(),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _GallerySampleBed {
  final String code;
  final String room;
  final DormInStatus status;

  const _GallerySampleBed(this.code, this.room, this.status);
}

class _GalleryCanvas extends StatefulWidget {
  final String badgeLabel;

  const _GalleryCanvas({super.key, required this.badgeLabel});

  @override
  State<_GalleryCanvas> createState() => _GalleryCanvasState();
}

class _GalleryCanvasState extends State<_GalleryCanvas> {
  final TextEditingController _nameCtrl = TextEditingController(
    text: 'Aarav Menon',
  );
  final TextEditingController _cupFieldCtrl = TextEditingController(
    text: 'Dark-mode Cupertino check',
  );
  String _selectedCategory = 'hostel';
  double _selectedAmount = 8500;
  DateTime _selectedDate = DateTime.now();
  int _stepperValue = 3;
  _GallerySampleBed _selectedBed = const _GallerySampleBed(
    '101-A',
    'Room 101 · 2-Sharing AC',
    DormInStatus.vacant,
  );

  static const _sampleBeds = <_GallerySampleBed>[
    _GallerySampleBed('101-A', 'Room 101 · 2-Sharing AC', DormInStatus.vacant),
    _GallerySampleBed(
      '101-B',
      'Room 101 · Aarav Sharma',
      DormInStatus.occupied,
    ),
    _GallerySampleBed(
      '201-A',
      'Room 201 · Vacating 15 Jul',
      DormInStatus.notice,
    ),
    _GallerySampleBed(
      '202-B',
      'Room 202 · AC Servicing',
      DormInStatus.maintenance,
    ),
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _cupFieldCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return ColoredBox(
      color: c.background,
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s20),
        child: MaxWidthContainer.data(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Theme Banner
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignSpacing.s12,
                      vertical: DesignSpacing.s4,
                    ),
                    decoration: DesignRadii.decoration(
                      color: c.brandContainer,
                      radius: DesignRadii.chip,
                      borderColor: c.brandBorder,
                    ),
                    child: Text(
                      widget.badgeLabel,
                      style: t.caption.copyWith(
                        color: c.brandText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignSpacing.s8),
                  Expanded(
                    child: Text(
                      c.isDark
                          ? 'Pure OLED #000000 · #1C1C1E cards'
                          : 'Grouped #F2F2F7 · #FFFFFF cards',
                      style: t.caption.copyWith(color: c.textSecondary),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 1. Semantic Palette + 7 StatusChips (Indigo/Blue Occupied)
              const SectionHeader(
                title: '1. Brand & 7 Canonical StatusChips',
                subtitle:
                    'Crimson is brand-only · Occupied uses Indigo/Blue (distinct from Overdue Red)',
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: DesignSpacing.s8,
                      runSpacing: DesignSpacing.s8,
                      children: [
                        _ColorSwatchTile(
                          name: 'Brand Crimson',
                          bg: c.brandPrimary,
                          fg: c.onBrand,
                        ),
                        _ColorSwatchTile(
                          name: 'Brand Text',
                          bg: c.surface,
                          fg: c.brandText,
                          border: c.border,
                        ),
                        _ColorSwatchTile(
                          name: 'Surface Card',
                          bg: c.surface,
                          fg: c.textPrimary,
                          border: c.border,
                        ),
                        _ColorSwatchTile(
                          name: 'Secondary Ink',
                          bg: c.surface,
                          fg: c.textSecondary,
                          border: c.border,
                        ),
                      ],
                    ),
                    Divider(color: c.divider, height: DesignSpacing.s24),
                    Wrap(
                      spacing: DesignSpacing.s8,
                      runSpacing: DesignSpacing.s8,
                      children: DormInStatus.values
                          .map((status) => StatusChip(status: status))
                          .toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 2. Typography Scale, Malayalam Local Font & AmountText
              const SectionHeader(
                title: '2. Typography, Malayalam & AmountText',
                subtitle:
                    'Bundled Plus Jakarta Sans + Noto Sans Malayalam · w800 Display KPI only · titleLarge w700',
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Display KPI · 28sp w800',
                      style: t.caption.copyWith(color: c.textTertiary),
                    ),
                    const AmountText(
                      amount: 124500,
                      size: AmountTextSize.display,
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Text(
                      'Title Large · 24sp w700',
                      style: t.caption.copyWith(color: c.textTertiary),
                    ),
                    Text(
                      'Live Beds Board',
                      style: t.titleLarge.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Text(
                      'Title · 18sp w700 / Body · 14sp floor',
                      style: t.caption.copyWith(color: c.textTertiary),
                    ),
                    Text(
                      'Room 101 · Monthly rent includes housekeeping and Wi-Fi.',
                      style: t.body.copyWith(color: c.textPrimary),
                    ),
                    Divider(color: c.divider, height: DesignSpacing.s24),
                    Text(
                      'Bundled Noto Sans Malayalam Fallback',
                      style: t.caption.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: DesignSpacing.s4),
                    Text(
                      'ഡോർമിൻ ഹോസ്റ്റൽ · കൊച്ചി · പ്രതിമാസ വാടക ₹8,500',
                      style: t.bodyLarge.copyWith(
                        color: c.textPrimary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Divider(color: c.divider, height: DesignSpacing.s24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Monthly Collection',
                            style: t.body.copyWith(color: c.textSecondary),
                          ),
                        ),
                        AmountText(
                          amount: 124500,
                          size: AmountTextSize.title,
                          showPlusSign: true,
                          color: c.statusPaid.foreground,
                        ),
                      ],
                    ),
                    const SizedBox(height: DesignSpacing.s4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            'Overdue Balance',
                            style: t.body.copyWith(color: c.textSecondary),
                          ),
                        ),
                        AmountText(
                          amount: 18500,
                          size: AmountTextSize.body,
                          suffix: '/mo',
                          color: c.statusOverdue.foreground,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 3. Canonical Headers (`TopLevelHeader` & `DrillDownHeader`)
              const SectionHeader(
                title: '3. Two Canonical Headers (DS-05)',
                subtitle: 'TopLevelHeader (left w700) & DrillDownHeader (centered + safe back)',
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    TopLevelHeader(
                      title: 'Bookings',
                      subtitle: 'DormIn Koramangala · Hostel / PG',
                      actions: [
                        AppButton(
                          label: 'Manage rooms',
                          variant: AppButtonVariant.secondary,
                          size: AppButtonSize.compact,
                          onPressed: () {},
                        ),
                      ],
                    ),
                    DrillDownHeader(
                      title: 'Room 101 Details',
                      subtitle: '1st Floor · 2-Sharing AC',
                      onBack: () {},
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 4. AppButton (All variants, sizes, loading & disabled)
              const SectionHeader(
                title: '4. AppButton (DS-04)',
                subtitle:
                    'Primary, Secondary, Destructive, Text · Regular & Compact Pill · Hover & Focus',
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppButton(
                      label: 'Confirm Check-In',
                      leadingIcon: CupertinoIcons.checkmark_circle_fill,
                      expand: true,
                      onPressed: () {},
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Wrap(
                      spacing: DesignSpacing.s8,
                      runSpacing: DesignSpacing.s8,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        AppButton(
                          label: 'Secondary',
                          variant: AppButtonVariant.secondary,
                          onPressed: () {},
                        ),
                        AppButton(
                          label: 'Archive Bed',
                          variant: AppButtonVariant.destructive,
                          onPressed: () {},
                        ),
                        AppButton(
                          label: 'Text Action',
                          variant: AppButtonVariant.text,
                          onPressed: () {},
                        ),
                        AppButton(
                          label: 'Compact Pill',
                          size: AppButtonSize.compact,
                          leadingIcon: CupertinoIcons.add,
                          onPressed: () {},
                        ),
                        AppButton(
                          label: 'Saving',
                          isLoading: true,
                          onPressed: () {},
                        ),
                        const AppButton(
                          label: 'Disabled',
                          onPressed: null,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 5. Inputs, Pickers, Stepper & Sheets
              const SectionHeader(
                title: '5. Inputs, Pickers, Stepper & Modal Sheets',
                subtitle:
                    'AppTextField (clear btn BUG-33 + DS-01), ChipSelector, StepperField, DatePresetPicker, AmountQuickChips',
              ),
              const SizedBox(height: DesignSpacing.s12),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      label: 'Resident Full Name',
                      controller: _nameCtrl,
                      hintText: 'Enter full name',
                      prefixIcon: CupertinoIcons.person,
                      showClearButton: true,
                      maxLength: 40,
                      showCharacterCounter: true,
                    ),
                    const SizedBox(height: DesignSpacing.s12),
                    Text(
                      'Dark-Safe CupertinoTextField (DS-01)',
                      style: t.labelCompact.copyWith(color: c.textSecondary),
                    ),
                    const SizedBox(height: DesignSpacing.s4),
                    CupertinoTextField(
                      key: const Key('gallery_cupertino_field'),
                      controller: _cupFieldCtrl,
                      padding: const EdgeInsets.all(DesignSpacing.s12),
                      decoration: BoxDecoration(
                        color: c.surfaceSecondary,
                        borderRadius: DesignRadii.tileBorderRadius,
                        border: Border.all(color: c.border),
                      ),
                      style: t.bodyLarge.copyWith(color: c.textPrimary),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    ChipSelector<String>.single(
                      label: 'Property Archetype',
                      selected: _selectedCategory,
                      options: const [
                        ChipSelectorOption(value: 'hostel', label: 'Hostel / PG'),
                        ChipSelectorOption(value: 'hotel', label: 'Hotel'),
                        ChipSelectorOption(value: 'stay', label: 'Tourist Stay'),
                      ],
                      onChanged: (v) => setState(() => _selectedCategory = v),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    AmountQuickChips(
                      label: 'Quick Rent Amount',
                      amounts: const [5000, 8500, 10000, 12500],
                      selectedAmount: _selectedAmount,
                      onSelected: (v) => setState(() => _selectedAmount = v),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    DatePresetPicker(
                      label: 'Check-In Date',
                      selectedDate: _selectedDate,
                      onDateChanged: (d) => setState(() => _selectedDate = d),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    StepperField(
                      label: 'Bed Capacity',
                      subtitle: 'Beds inside this room',
                      value: _stepperValue,
                      min: 1,
                      max: 12,
                      onChanged: (v) => setState(() => _stepperValue = v),
                    ),
                    const SizedBox(height: DesignSpacing.s16),
                    Wrap(
                      spacing: DesignSpacing.s8,
                      runSpacing: DesignSpacing.s8,
                      children: [
                        AppButton(
                          key: const Key('gallery_open_selector_btn'),
                          label: 'Pick Bed (${_selectedBed.code})',
                          variant: AppButtonVariant.secondary,
                          leadingIcon: CupertinoIcons.search,
                          onPressed: () async {
                            final picked =
                                await showSearchableSelectorSheet<
                                  _GallerySampleBed
                                >(
                                  context: context,
                                  title: 'Select Room or Bed',
                                  subtitle: 'Search by room, bed code, or resident',
                                  searchHint: 'Search 101-A, Aarav...',
                                  items: _sampleBeds,
                                  selectedItem: _selectedBed,
                                  labelBuilder: (b) => 'Bed ${b.code}',
                                  subtitleBuilder: (b) => b.room,
                                  statusBuilder: (b) => b.status,
                                );
                            if (picked != null && mounted) {
                              setState(() => _selectedBed = picked);
                            }
                          },
                        ),
                        AppButton(
                          key: const Key('gallery_open_sheet_btn'),
                          label: 'Preview BottomSheet',
                          variant: AppButtonVariant.secondary,
                          leadingIcon: CupertinoIcons.rectangle_dock,
                          onPressed: () {
                            showDesignBottomSheet<void>(
                              context: context,
                              title: 'Collect Rent Payment',
                              subtitle: 'Room 101 · Bed 101-B · Aarav Sharma',
                              bodyBuilder: (_) => const Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    label: 'Amount (₹)',
                                    hintText: '8500',
                                    showClearButton: true,
                                  ),
                                ],
                              ),
                              footerBuilder: (sheetCtx) => AppButton(
                                label: 'Confirm ₹8,500',
                                expand: true,
                                onPressed: () => Navigator.of(sheetCtx).pop(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: DesignSpacing.s24),

              // 6. Shared Feedback & Loading States
              const SectionHeader(
                title: '6. Shared States (Empty, Error, Offline, Denied, Skeleton)',
                subtitle: 'Consistent state language for every Phase 3 screen',
              ),
              const SizedBox(height: DesignSpacing.s12),
              Wrap(
                spacing: DesignSpacing.s12,
                runSpacing: DesignSpacing.s12,
                children: [
                  SizedBox(
                    width: 300,
                    child: EmptyState(
                      icon: CupertinoIcons.bed_double,
                      title: 'No Vacant Beds',
                      message: 'All beds on this floor are currently occupied.',
                      actionLabel: 'View All Floors',
                      onAction: () {},
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: ErrorState(
                      title: 'Could Not Load Ledger',
                      message: 'Check your connection and retry.',
                      onRetry: () {},
                    ),
                  ),
                  const SizedBox(
                    width: 300,
                    child: OfflineState(),
                  ),
                  const SizedBox(
                    width: 300,
                    child: PermissionDeniedState(),
                  ),
                  const SizedBox(
                    width: 300,
                    child: SkeletonLoader.card(lines: 3),
                  ),
                ],
              ),
              const SizedBox(height: DesignSpacing.s32),
            ],
          ),
        ),
      ),
    );
  }
}

class _ColorSwatchTile extends StatelessWidget {
  final String name;
  final Color bg;
  final Color fg;
  final Color? border;

  const _ColorSwatchTile({
    required this.name,
    required this.bg,
    required this.fg,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    final t = context.designText;
    final cr = DesignColorTokens.contrastRatio(fg, bg);
    final hex =
        '#${bg.toARGB32().toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
    return Container(
      width: 148,
      padding: const EdgeInsets.all(DesignSpacing.s12),
      decoration: DesignRadii.decoration(
        color: bg,
        radius: DesignRadii.tile,
        borderColor: border,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(name, style: t.labelCompact.copyWith(color: fg)),
          const SizedBox(height: DesignSpacing.s4),
          Text(
            '$hex · AA ${cr.toStringAsFixed(1)}:1',
            style: t.caption.copyWith(color: fg).tabular,
          ),
        ],
      ),
    );
  }
}
