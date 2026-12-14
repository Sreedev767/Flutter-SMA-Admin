import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design_system/design_system.dart';
import '../../../../core/security/permissions/permission_gate.dart';
import '../../../../core/security/permissions/user_permissions_model.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';
import 'bed_status_style.dart';

/// Tactile Apple HIG G2 Room / Unit Card.
/// - Hostel / PG: Shows room metadata + interactive grid of G2 Squircle Bed Tiles.
/// - Hotel / Tourist Stay: Renders a clean Whole-Room / Whole-Unit status bar,
///   nightly rate, active guest info, and 1-tap Book CTA.
class RoomFloorCard extends StatelessWidget {
  final RoomItemDto room;
  final PropertyType propertyType;
  final bool isManagementMode;
  final VoidCallback onRoomTap;
  final ValueChanged<BedItemDto> onBedTap;
  final VoidCallback? onAddBedTap;
  final VoidCallback? onBookWholeUnitTap;

  const RoomFloorCard({
    super.key,
    required this.room,
    this.propertyType = PropertyType.hostel,
    this.isManagementMode = false,
    required this.onRoomTap,
    required this.onBedTap,
    this.onAddBedTap,
    this.onBookWholeUnitTap,
  });

  BedStatus _resolveWholeUnitStatus() {
    if (room.beds.isEmpty) return BedStatus.vacant;
    if (room.beds.any((b) => b.status == BedStatus.occupied)) {
      return BedStatus.occupied;
    }
    if (room.beds.any((b) => b.status == BedStatus.notice)) {
      return BedStatus.notice;
    }
    if (room.beds.every((b) => b.status == BedStatus.maintenance)) {
      return BedStatus.maintenance;
    }
    return BedStatus.vacant;
  }

  String? _activeGuestName() {
    for (final b in room.beds) {
      if (b.occupantName != null && b.occupantName!.trim().isNotEmpty) {
        return b.occupantName!.trim();
      }
    }
    return null;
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
    final divider = isDark
        ? AppColors.darkSeparator
        : AppColors.lightGroupedSeparator;

    final totalBeds = room.beds.length;
    final occupiedTotal = room.occupiedCount + room.noticeCount;
    final isBedLevel = propertyType.usesBedLevelOccupancy;
    final wholeUnitStatus = _resolveWholeUnitStatus();
    final wholeUnitStyle = BedStatusStyle.of(wholeUnitStatus, isDark: isDark);
    final unitPrefix = propertyType == PropertyType.stay ? 'Unit' : 'Room';
    final rateSuffix = propertyType.usesMonthlyRentFlow ? '/mo' : '/night';

    return IosG2Card(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tappable Room / Unit Header -> navigates to /rooms/:roomId
          InkWell(
            onTap: () {
              HapticFeedback.selectionClick();
              onRoomTap();
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: AppShapes.decoration(
                      color: isDark
                          ? AppColors.darkElevatedSurface
                          : AppColors.lightBackground,
                      radius: 13,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      room.roomNumber,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                        color: primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                '$unitPrefix ${room.roomNumber}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: primaryText,
                                ),
                              ),
                            ),
                            if (room.isAc) ...[
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: AppShapes.decoration(
                                  color: AppColors.appleBlue.withValues(
                                    alpha: isDark ? 0.22 : 0.12,
                                  ),
                                  radius: 6,
                                ),
                                child: const Text(
                                  'AC',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.appleBlue,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          [
                            room.roomTypeName,
                            room.floorName,
                            if (room.monthlyRent > 0)
                              '${formatInr(room.monthlyRent)}$rateSuffix',
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 12.5, color: secondaryText),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (isBedLevel)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: AppShapes.decoration(
                        color: isDark
                            ? AppColors.darkElevatedSurface
                            : AppColors.lightBackground,
                        radius: 10,
                      ),
                      child: Text(
                        '$occupiedTotal/$totalBeds',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    )
                  else
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: AppShapes.decoration(
                        color: wholeUnitStyle.surfaceTint,
                        radius: 10,
                        borderColor: wholeUnitStyle.borderTint,
                      ),
                      child: Text(
                        wholeUnitStatus == BedStatus.vacant
                            ? 'Available'
                            : wholeUnitStatus.label,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                          color: wholeUnitStyle.accent,
                        ),
                      ),
                    ),
                  const SizedBox(width: 4),
                  Icon(
                    CupertinoIcons.chevron_right,
                    size: 16,
                    color: secondaryText,
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 0.5, thickness: 0.5, color: divider),
          ),

          // Archetype-Adaptive Body: Whole-Room/Unit Board (Hotel/Stay) vs Bed Grid (Hostel/PG)
          if (!isBedLevel)
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        wholeUnitStatus == BedStatus.occupied &&
                                _activeGuestName() != null
                            ? 'Guest: ${_activeGuestName()!}'
                            : (room.capacity > 0
                                  ? 'Up to ${room.capacity} guests · ${propertyType == PropertyType.stay ? 'Whole Stay Unit' : 'Whole Room'}'
                                  : (propertyType == PropertyType.stay
                                        ? 'Whole Stay Unit'
                                        : 'Whole Room')),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: wholeUnitStatus == BedStatus.occupied
                              ? primaryText
                              : secondaryText,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        room.monthlyRent > 0
                            ? '${formatInr(room.monthlyRent)} per night'
                            : 'Configure nightly tariff in unit details',
                        style: TextStyle(
                          fontSize: 12,
                          color: secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                if (wholeUnitStatus == BedStatus.vacant &&
                    onBookWholeUnitTap != null)
                  PermissionGate(
                    menuKey: 'booking',
                    action: PermissionActionType.create,
                    hideWhenLocked: true,
                    child: GestureDetector(
                      key: Key('book_whole_unit_${room.roomId}'),
                      onTap: () {
                        HapticFeedback.lightImpact();
                        onBookWholeUnitTap!();
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 13,
                          vertical: 8,
                        ),
                        decoration: ShapeDecoration(
                          gradient: AppColors.brandRoseGradient,
                          shape: AppShapes.chip(),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              CupertinoIcons.calendar_badge_plus,
                              size: 14,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              propertyType == PropertyType.stay
                                  ? 'Book Stay'
                                  : 'Book Room',
                              style: const TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  GestureDetector(
                    onTap: onRoomTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: AppShapes.decoration(
                        color: isDark
                            ? AppColors.darkElevatedSurface
                            : AppColors.lightBackground,
                        radius: 10,
                      ),
                      child: Text(
                        'Manage',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          else if (room.beds.isEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'No beds configured in this room yet.',
                    style: TextStyle(fontSize: 13, color: secondaryText),
                  ),
                ),
                if (isManagementMode && onAddBedTap != null)
                  PermissionGate(
                    menuKey: 'assets.rooms',
                    action: PermissionActionType.create,
                    hideWhenLocked: true,
                    child: _AddBedMiniChip(onTap: onAddBedTap!),
                  ),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 500
                    ? 4
                    : (constraints.maxWidth >= 320 ? 3 : 2);
                const spacing = 10.0;
                final tileWidth =
                    (constraints.maxWidth - (spacing * (columns - 1))) /
                    columns;

                return Wrap(
                  spacing: spacing,
                  runSpacing: spacing,
                  children: [
                    for (final bed in room.beds)
                      SizedBox(
                        width: tileWidth,
                        child: BedSquircleTile(
                          bed: bed,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onBedTap(bed);
                          },
                        ),
                      ),
                    if (isManagementMode && onAddBedTap != null)
                      PermissionGate(
                        menuKey: 'assets.rooms',
                        action: PermissionActionType.create,
                        hideWhenLocked: true,
                        child: SizedBox(
                          width: tileWidth,
                          child: _AddBedTile(onTap: onAddBedTap!),
                        ),
                      ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class BedSquircleTile extends StatefulWidget {
  final BedItemDto bed;
  final VoidCallback onTap;

  const BedSquircleTile({super.key, required this.bed, required this.onTap});

  @override
  State<BedSquircleTile> createState() => _BedSquircleTileState();
}

class _BedSquircleTileState extends State<BedSquircleTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final style = BedStatusStyle.of(widget.bed.status, isDark: isDark);
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final shape = AppShapes.button(
      side: BorderSide(color: style.borderTint, width: 1.1),
    );

    final subtitle = switch (widget.bed.status) {
      BedStatus.vacant =>
        widget.bed.monthlyRent > 0 ? formatInr(widget.bed.monthlyRent) : 'Vacant',
      BedStatus.occupied =>
        widget.bed.occupantName?.isNotEmpty == true
            ? widget.bed.occupantName!
            : 'Occupied',
      BedStatus.notice =>
        widget.bed.vacateDate?.isNotEmpty == true
            ? widget.bed.vacateDate!
            : 'On Notice',
      BedStatus.maintenance => 'Maintenance',
    };

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 100),
      curve: Curves.easeOutCubic,
      child: DecoratedBox(
        decoration: ShapeDecoration(color: style.surfaceTint, shape: shape),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            onHighlightChanged: (h) {
              if (_pressed != h) setState(() => _pressed = h);
            },
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      if (widget.bed.status == BedStatus.maintenance)
                        Icon(
                          CupertinoIcons.wrench,
                          size: 13,
                          color: style.accent,
                        )
                      else if (widget.bed.status == BedStatus.notice)
                        Icon(
                          CupertinoIcons.clock,
                          size: 13,
                          color: style.accent,
                        )
                      else
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: style.accent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.bed.bedNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                            color: primaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (widget.bed.status == BedStatus.occupied &&
                          widget.bed.occupantInitials.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 1.5,
                          ),
                          decoration: AppShapes.decoration(
                            color: style.accent.withValues(
                              alpha: isDark ? 0.28 : 0.16,
                            ),
                            radius: 5,
                          ),
                          child: Text(
                            widget.bed.occupantInitials,
                            style: TextStyle(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                              color: style.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 5),
                      ],
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: widget.bed.status == BedStatus.vacant
                                ? style.accent
                                : secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AddBedTile extends StatelessWidget {
  final VoidCallback onTap;

  const _AddBedTile({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final bg = isDark
        ? AppColors.darkElevatedSurface.withValues(alpha: 0.6)
        : AppColors.lightBackground;
    final fg = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final shape = AppShapes.button(
      side: BorderSide(color: border, width: 1),
    );

    return DecoratedBox(
      decoration: ShapeDecoration(color: bg, shape: shape),
      child: Material(
        type: MaterialType.transparency,
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          customBorder: shape,
          onTap: () {
            HapticFeedback.lightImpact();
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 15),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.plus, size: 14, color: fg),
                const SizedBox(width: 4),
                Text(
                  'Bed',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AddBedMiniChip extends StatelessWidget {
  final VoidCallback onTap;

  const _AddBedMiniChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: AppShapes.decoration(
          color: AppColors.brandRose.withValues(alpha: 0.12),
          radius: 10,
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(CupertinoIcons.plus, size: 14, color: AppColors.brandRose),
            SizedBox(width: 4),
            Text(
              'Add Bed',
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.brandRose,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
