import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/design_system/design_system.dart';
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

  showIosG2BottomSheet<void>(
    context: context,
    heightFactor: 0.90,
    title: propertyName.trim().isNotEmpty
        ? propertyName.trim()
        : resolvedSubType.displayLabel,
    leading: Property3DThumb.forSubType(
      resolvedSubType,
      size: 40,
      radius: 12,
      isSelected: true,
    ),
    builder: (sheetCtx) => _PropertySetupHubBody(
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final surfaceCard = isDark
        ? AppColors.darkElevatedSurface
        : const Color(0xFFF8FAFC);
    final borderCol = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Compact Isometric Property Showcase Banner (single clean line)
        Container(
          padding: const EdgeInsets.all(14),
          decoration: AppShapes.decoration(
            color: surfaceCard,
            radius: 18,
            borderColor: borderCol,
          ),
          child: Row(
            children: [
              Property3DThumb.forSubType(
                widget.resolvedSubType,
                size: 68,
                radius: 16,
                isSelected: true,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: AppShapes.decoration(
                        color: AppColors.brandRose.withValues(
                          alpha: isDark ? 0.22 : 0.10,
                        ),
                        radius: 10,
                      ),
                      child: Text(
                        widget.resolvedSubType.displayLabel,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.brandRose,
                        ),
                      ),
                    ),
                    Text(
                      '$_floorCount Floors',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: primaryText,
                      ),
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
        const SizedBox(height: 16),

        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_tabIndex == 0) ...[
                  if (widget.floorsLocked) ...[
                    Container(
                      key: const Key('setup_sheet_floors_locked_banner'),
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: AppShapes.decoration(
                        color: AppColors.appleOrange.withValues(
                          alpha: isDark ? 0.16 : 0.08,
                        ),
                        radius: 14,
                        borderColor: AppColors.appleOrange.withValues(
                          alpha: 0.35,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            CupertinoIcons.lock_fill,
                            size: 16,
                            color: AppColors.appleOrange,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Floors are locked while rooms exist on this property to preserve room-floor links.',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: AppShapes.decoration(
                      color: surfaceCard,
                      radius: 16,
                      borderColor: borderCol,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Building Floors',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: primaryText,
                          ),
                        ),
                        Row(
                          children: [
                            CupertinoButton(
                              padding: const EdgeInsets.all(6),
                              onPressed: (!widget.floorsLocked && _floorCount > 1)
                                  ? () => setState(() {
                                      _floorCount--;
                                      _floors = generateDefaultFloorLabels(
                                        _floorCount,
                                      );
                                    })
                                  : null,
                              child: const Icon(
                                CupertinoIcons.minus_circle,
                              ),
                            ),
                            Text(
                              '$_floorCount',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                color: primaryText,
                              ),
                            ),
                            CupertinoButton(
                              padding: const EdgeInsets.all(6),
                              onPressed:
                                  (!widget.floorsLocked && _floorCount < 12)
                                  ? () => setState(() {
                                      _floorCount++;
                                      _floors = generateDefaultFloorLabels(
                                        _floorCount,
                                      );
                                    })
                                  : null,
                              child: const Icon(
                                CupertinoIcons.plus_circle,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _floors
                        .map(
                          (fl) => Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: AppShapes.decoration(
                              color: isDark
                                  ? AppColors.darkElevatedSurface
                                  : Colors.white,
                              radius: 11,
                              borderColor: borderCol,
                            ),
                            child: Text(
                              fl,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: primaryText,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ] else if (_tabIndex == 1) ...[
                  if (_categories.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        'Add room categories (e.g., 2-Sharing AC, Deluxe Suite).',
                        style: TextStyle(
                          fontSize: 13,
                          color: secondaryText,
                        ),
                      ),
                    )
                  else
                  ..._categories.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: IosG2Card(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 11,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                c.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: primaryText,
                                ),
                              ),
                            ),
                            if (c.baseRateInr > 0)
                              Text(
                                '₹${c.baseRateInr.round()}',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: secondaryText,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  CupertinoTextField(
                    controller: _nameCtrl,
                    placeholder: 'Category Name (e.g., 2-Sharing AC)',
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    style: TextStyle(color: primaryText, fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tariff, AC, and bed count are configured per room when adding rooms.',
                    style: TextStyle(fontSize: 12, color: secondaryText),
                  ),
                  const SizedBox(height: 14),
                  IosG2Button(
                    label: '+ Save Room Category',
                    height: 46,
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
                  IosG2Button(
                    label: 'Add Room / Bed Inventory',
                    leadingIcon: CupertinoIcons.bed_double_fill,
                    height: 48,
                    onPressed: () {
                      Navigator.of(context).pop();
                      widget.onOpenRooms();
                    },
                  ),
                  const SizedBox(height: 12),
                  IosG2Button(
                    label: 'Manage Staff Team',
                    variant: IosG2ButtonVariant.secondary,
                    leadingIcon: CupertinoIcons.person_2_fill,
                    height: 48,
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
          IosG2Button(
            label: 'Save $_floorCount Floors',
            height: 48,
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
