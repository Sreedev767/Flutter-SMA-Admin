import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/design/design.dart';
import '../../../../../core/design_system/design_system.dart' show Property3DThumb;
import '../../../domain/entities/plan_entitlement_model.dart';

/// Current Property Management Hub opened from Manage Rooms & Beds or Home.
/// Opens to 90% viewport height with Floors (respecting the Phase 0.5 floor lock
/// when rooms exist), Room Categories (backed by `InsertRoomType`), and direct
/// Room/Staff management shortcuts.
void showPropertySetupHubSheet({
  required BuildContext context,
  required String propertyName,
  required String propertyTypeLabel,
  PropertySubType? subType,
  int initialFloorCount = 3,
  List<String> initialFloors = const [],
  List<PropertyRoomCategory> initialCategories = const [],
  bool floorsLocked = false,
  required VoidCallback onOpenRooms,
  required VoidCallback onOpenStaff,
  ValueChanged<List<String>>? onFloorsSaved,
  FutureOr<bool?> Function(PropertyRoomCategory)? onCategoryAdded,
}) {
  HapticFeedback.mediumImpact();
  final resolvedSubType =
      subType ?? PropertySubType.fromString(propertyTypeLabel);

  showDesignBottomSheet<void>(
    context: context,
    maxHeightFactor: 0.90,
    expandToMaxHeight: true,
    scrollable: false,
    title: propertyName.trim().isNotEmpty
        ? propertyName.trim()
        : resolvedSubType.displayLabel,
    leading: Property3DThumb.forSubType(
      resolvedSubType,
      size: 40,
      radius: DesignRadii.chip,
      isSelected: true,
    ),
    bodyBuilder: (sheetCtx) => _PropertySetupHubBody(
      resolvedSubType: resolvedSubType,
      initialFloorCount: initialFloorCount,
      initialFloors: initialFloors,
      initialCategories: initialCategories,
      floorsLocked: floorsLocked,
      onOpenRooms: onOpenRooms,
      onOpenStaff: onOpenStaff,
      onFloorsSaved: onFloorsSaved,
      onCategoryAdded: onCategoryAdded,
    ),
  );
}

class _PropertySetupHubBody extends StatefulWidget {
  final PropertySubType resolvedSubType;
  final int initialFloorCount;
  final List<String> initialFloors;
  final List<PropertyRoomCategory> initialCategories;
  final bool floorsLocked;
  final VoidCallback onOpenRooms;
  final VoidCallback onOpenStaff;
  final ValueChanged<List<String>>? onFloorsSaved;
  final FutureOr<bool?> Function(PropertyRoomCategory)? onCategoryAdded;

  const _PropertySetupHubBody({
    required this.resolvedSubType,
    required this.initialFloorCount,
    required this.initialFloors,
    required this.initialCategories,
    required this.floorsLocked,
    required this.onOpenRooms,
    required this.onOpenStaff,
    this.onFloorsSaved,
    this.onCategoryAdded,
  });

  @override
  State<_PropertySetupHubBody> createState() => _PropertySetupHubBodyState();
}

class _PropertySetupHubBodyState extends State<_PropertySetupHubBody> {
  late int _floorCount;
  late List<String> _floors;
  late final List<PropertyRoomCategory> _categories;
  late final TextEditingController _nameCtrl;
  bool _isSavingCategory = false;
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _floorCount = widget.initialFloorCount.clamp(1, 12);
    _floors = widget.initialFloors.isNotEmpty
        ? List<String>.from(widget.initialFloors)
        : generateDefaultFloorLabels(_floorCount);
    _categories = List<PropertyRoomCategory>.from(widget.initialCategories);
    _nameCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Compact Isometric Property Showcase Banner
        Container(
          padding: const EdgeInsets.all(14),
          decoration: DesignRadii.decoration(
            color: c.surfaceSecondary,
            radius: DesignRadii.card,
            borderColor: c.divider,
          ),
          child: Row(
            children: [
              Property3DThumb.forSubType(
                widget.resolvedSubType,
                size: 68,
                radius: DesignRadii.tile,
                isSelected: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Wrap(
                  spacing: DesignSpacing.s8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: DesignRadii.decoration(
                        color: c.brandContainer,
                        radius: DesignRadii.chip,
                        borderColor: c.brandBorder,
                      ),
                      child: Text(
                        widget.resolvedSubType.displayLabel,
                        style: t.caption.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: c.brandText,
                        ),
                      ),
                    ),
                    Text(
                      '$_floorCount Floors',
                      style: t.labelCompact.copyWith(
                        fontSize: 13.5,
                        color: c.textPrimary,
                      ).tabular,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        CupertinoSlidingSegmentedControl<int>(
          groupValue: _tabIndex,
          children: const {
            0: Text('Floors'),
            1: Text('Categories'),
            2: Text('Manage'),
          },
          onValueChanged: (val) {
            if (val != null) setState(() => _tabIndex = val);
          },
        ),
        const SizedBox(height: DesignSpacing.s16),

        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_tabIndex == 0) ...[
                  if (widget.floorsLocked) ...[
                    Container(
                      key: const Key('setup_sheet_floors_locked_banner'),
                      padding: const EdgeInsets.all(DesignSpacing.s12),
                      margin: const EdgeInsets.only(bottom: DesignSpacing.s12),
                      decoration: DesignRadii.decoration(
                        color: c.warning.background,
                        radius: DesignRadii.tile,
                        borderColor: c.warning.border,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            CupertinoIcons.lock_fill,
                            size: 16,
                            color: c.warning.foreground,
                          ),
                          const SizedBox(width: DesignSpacing.s8),
                          Expanded(
                            child: Text(
                              'Floors are locked while rooms exist on this property to preserve room-floor links.',
                              style: t.caption.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  StepperField(
                    label: 'Building Floors',
                    value: _floorCount,
                    min: 1,
                    max: 12,
                    enabled: !widget.floorsLocked,
                    onChanged: widget.floorsLocked
                        ? null
                        : (next) => setState(() {
                              _floorCount = next;
                              _floors = generateDefaultFloorLabels(_floorCount);
                            }),
                  ),
                  const SizedBox(height: DesignSpacing.s12),
                  Wrap(
                    spacing: DesignSpacing.s8,
                    runSpacing: DesignSpacing.s8,
                    children: _floors
                        .map(
                          (fl) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: DesignSpacing.s12,
                              vertical: DesignSpacing.s8,
                            ),
                            decoration: DesignRadii.decoration(
                              color: c.surfaceElevated,
                              radius: DesignRadii.chip,
                              borderColor: c.divider,
                            ),
                            child: Text(
                              fl,
                              style: t.labelCompact.copyWith(
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ] else if (_tabIndex == 1) ...[
                  if (_categories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: DesignSpacing.s8),
                      child: Text(
                        'Add room categories (e.g., 2-Sharing AC, Deluxe Suite).',
                        style: t.body.copyWith(color: c.textSecondary),
                      ),
                    )
                  else
                    ..._categories.map(
                      (cat) => Padding(
                        padding: const EdgeInsets.only(
                          bottom: DesignSpacing.s8,
                        ),
                        child: AppCard(
                          radius: DesignRadii.tile,
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignSpacing.s12,
                            vertical: DesignSpacing.s12,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  cat.name,
                                  style: t.bodyStrong.copyWith(
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                              if (cat.baseRateInr > 0)
                                AmountText(
                                  amount: cat.baseRateInr,
                                  size: AmountTextSize.caption,
                                  color: c.textSecondary,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: DesignSpacing.s8),
                  // DS-01 + BUG-33: Canonical dark-mode-safe AppTextField with clear button
                  AppTextField(
                    key: const Key('setup_sheet_category_name_field'),
                    controller: _nameCtrl,
                    label: 'Category Name',
                    hintText: 'e.g., 2-Sharing AC',
                    prefixIcon: CupertinoIcons.tag,
                    showClearButton: true,
                    maxLength: 60,
                  ),
                  const SizedBox(height: DesignSpacing.s8),
                  Text(
                    'Tariff, AC, and bed count are configured per room when adding rooms.',
                    style: t.caption.copyWith(color: c.textSecondary),
                  ),
                  const SizedBox(height: DesignSpacing.s16),
                  AppButton(
                    label: '+ Save Room Category',
                    expand: true,
                    isLoading: _isSavingCategory,
                    onPressed: _isSavingCategory
                        ? null
                        : () async {
                            final name = _nameCtrl.text.trim();
                            if (name.isEmpty) return;
                            final cat = PropertyRoomCategory(
                              categoryId:
                                  'cat-${DateTime.now().millisecondsSinceEpoch}',
                              name: name,
                              capacity: 0,
                              baseRateInr: 0,
                              isAc: false,
                            );
                            setState(() => _isSavingCategory = true);
                            bool saved = true;
                            if (widget.onCategoryAdded != null) {
                              final result = await widget.onCategoryAdded!(cat);
                              saved = result ?? true;
                            }
                            if (!mounted) return;
                            setState(() {
                              _isSavingCategory = false;
                              if (saved) {
                                _categories.add(cat);
                                _nameCtrl.clear();
                              }
                            });
                          },
                  ),
                ] else ...[
                  AppButton(
                    label: 'Add Room / Bed Inventory',
                    leadingIcon: CupertinoIcons.bed_double_fill,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenRooms();
                    },
                  ),
                  const SizedBox(height: DesignSpacing.s12),
                  AppButton(
                    label: 'Manage Staff Team',
                    variant: AppButtonVariant.secondary,
                    leadingIcon: CupertinoIcons.person_2_fill,
                    expand: true,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenStaff();
                    },
                  ),
                ],
              ],
            ),
          ),
        ),

        if (_tabIndex == 0 && !widget.floorsLocked) ...[
          const SizedBox(height: 14),
          AppButton(
            label: 'Save $_floorCount Floors',
            expand: true,
            onPressed: () {
              widget.onFloorsSaved?.call(List<String>.from(_floors));
              Navigator.of(context).pop();
            },
          ),
        ],
      ],
    );
  }
}
