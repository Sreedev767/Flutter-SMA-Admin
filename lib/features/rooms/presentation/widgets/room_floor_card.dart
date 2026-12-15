import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../core/design/design.dart';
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
    final c = context.designColors;
    final t = context.designText;

    final totalBeds = room.beds.length;
    final occupiedTotal = room.occupiedCount + room.noticeCount;
    final isBedLevel = propertyType.usesBedLevelOccupancy;
    final wholeUnitStatus = _resolveWholeUnitStatus();
    final wholeUnitStyle = BedStatusStyle.fromTokens(wholeUnitStatus, c);
    final unitPrefix = propertyType == PropertyType.stay ? 'Unit' : 'Room';
    final rateSuffix = propertyType.usesMonthlyRentFlow ? '/mo' : '/night';

    return AppCard(
      padding: DesignSpacing.insetCard,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Tappable Room / Unit Header -> navigates to /rooms/:roomId
          Semantics(
            button: true,
            label: '$unitPrefix ${room.roomNumber}, ${room.floorName}',
            child: InkWell(
              onTap: () {
                HapticFeedback.selectionClick();
                onRoomTap();
              },
              borderRadius: DesignRadii.chipBorderRadius,
              hoverColor: c.interactiveHover,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: DesignSpacing.s4,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: DesignRadii.decoration(
                          color: c.surfaceSecondary,
                          radius: DesignRadii.tile,
                          borderColor: c.divider,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          room.roomNumber,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.labelCompact
                              .copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w700,
                              )
                              .tabular,
                        ),
                      ),
                      const SizedBox(width: DesignSpacing.s12),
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
                                    style: t.titleSmall.copyWith(
                                      color: c.textPrimary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (room.isAc) ...[
                                  const SizedBox(width: DesignSpacing.s8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: DesignRadii.decoration(
                                      color: c.info.background,
                                      radius: 6,
                                      borderColor: c.info.border,
                                    ),
                                    child: Text(
                                      'AC',
                                      style: t.caption.copyWith(
                                        color: c.info.foreground,
                                        fontWeight: FontWeight.w700,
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
                              style: t.caption
                                  .copyWith(color: c.textSecondary)
                                  .tabular,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: DesignSpacing.s8),
                      if (isBedLevel)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignSpacing.s8,
                            vertical: DesignSpacing.s4,
                          ),
                          decoration: DesignRadii.decoration(
                            color: c.surfaceSecondary,
                            radius: DesignRadii.chip,
                            borderColor: c.divider,
                          ),
                          child: Text(
                            '$occupiedTotal/$totalBeds',
                            style: t.caption
                                .copyWith(
                                  color: c.textPrimary,
                                  fontWeight: FontWeight.w700,
                                )
                                .tabular,
                          ),
                        )
                      else
                        StatusChip(
                          status: wholeUnitStyle.dormInStatus,
                          label: wholeUnitStatus == BedStatus.vacant
                              ? 'Available'
                              : wholeUnitStatus.label,
                          compact: true,
                          showDot: false,
                        ),
                      const SizedBox(width: DesignSpacing.s4),
                      Icon(
                        CupertinoIcons.chevron_right,
                        size: 16,
                        color: c.textSecondary,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(vertical: DesignSpacing.s12),
            child: Divider(height: 1, thickness: 1, color: c.divider),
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
                        style: t.labelCompact.copyWith(
                          color: wholeUnitStatus == BedStatus.occupied
                              ? c.textPrimary
                              : c.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        room.monthlyRent > 0
                            ? '${formatInr(room.monthlyRent)} per night'
                            : 'Configure nightly tariff in unit details',
                        style: t.caption
                            .copyWith(color: c.textSecondary)
                            .tabular,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: DesignSpacing.s12),
                if (wholeUnitStatus == BedStatus.vacant &&
                    onBookWholeUnitTap != null)
                  PermissionGate(
                    menuKey: 'booking',
                    action: PermissionActionType.create,
                    hideWhenLocked: true,
                    child: AppButton(
                      key: Key('book_whole_unit_${room.roomId}'),
                      label: propertyType == PropertyType.stay
                          ? 'Book Stay'
                          : 'Book Room',
                      size: AppButtonSize.compact,
                      leadingIcon: CupertinoIcons.calendar_badge_plus,
                      onPressed: onBookWholeUnitTap,
                    ),
                  )
                else
                  AppButton(
                    label: 'Manage',
                    variant: AppButtonVariant.secondary,
                    size: AppButtonSize.compact,
                    onPressed: onRoomTap,
                  ),
              ],
            )
          else if (room.beds.isEmpty)
            Row(
              children: [
                Expanded(
                  child: Text(
                    'No beds configured in this room yet.',
                    style: t.body.copyWith(color: c.textSecondary),
                  ),
                ),
                if (isManagementMode && onAddBedTap != null)
                  PermissionGate(
                    menuKey: 'assets.rooms',
                    action: PermissionActionType.create,
                    hideWhenLocked: true,
                    child: AppButton(
                      label: 'Add Bed',
                      variant: AppButtonVariant.secondary,
                      size: AppButtonSize.compact,
                      leadingIcon: CupertinoIcons.plus,
                      onPressed: onAddBedTap,
                    ),
                  ),
              ],
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.maxWidth >= 500
                    ? 4
                    : (constraints.maxWidth >= 320 ? 3 : 2);
                const spacing = DesignSpacing.s12;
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
    final c = context.designColors;
    final t = context.designText;
    final style = BedStatusStyle.fromTokens(widget.bed.status, c);

    final shape = DesignRadii.tileShape(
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

    return Semantics(
      button: true,
      label: 'Bed ${widget.bed.bedNumber}, ${style.label}, $subtitle',
      child: AnimatedScale(
        scale: _pressed ? DesignMotion.pressScale : 1.0,
        duration: DesignMotion.resolve(context, DesignMotion.fast),
        curve: DesignMotion.standard,
        child: DecoratedBox(
          decoration: ShapeDecoration(color: style.surfaceTint, shape: shape),
          child: Material(
            type: MaterialType.transparency,
            shape: shape,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              customBorder: shape,
              hoverColor: c.interactiveHover,
              splashColor: c.interactivePressed,
              onHighlightChanged: (h) {
                if (_pressed != h) setState(() => _pressed = h);
              },
              onTap: widget.onTap,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: DesignSpacing.minTouchTarget,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s8,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          if (widget.bed.status == BedStatus.maintenance)
                            Icon(
                              CupertinoIcons.wrench,
                              size: 13,
                              color: style.foreground,
                            )
                          else if (widget.bed.status == BedStatus.notice)
                            Icon(
                              CupertinoIcons.clock,
                              size: 13,
                              color: style.foreground,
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
                          const SizedBox(width: DesignSpacing.s8),
                          Expanded(
                            child: Text(
                              widget.bed.bedNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.labelCompact.copyWith(
                                color: c.textPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignSpacing.s4),
                      Row(
                        children: [
                          if (widget.bed.status == BedStatus.occupied &&
                              widget.bed.occupantInitials.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 5,
                                vertical: 1.5,
                              ),
                              decoration: DesignRadii.decoration(
                                color: style.accent.withValues(
                                  alpha: c.isDark ? 0.28 : 0.14,
                                ),
                                radius: 5,
                              ),
                              child: Text(
                                widget.bed.occupantInitials,
                                style: t.caption.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: style.foreground,
                                ),
                              ),
                            ),
                            const SizedBox(width: DesignSpacing.s4),
                          ],
                          Expanded(
                            child: Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: t.caption
                                  .copyWith(
                                    fontWeight: FontWeight.w600,
                                    color: widget.bed.status == BedStatus.vacant
                                        ? style.foreground
                                        : c.textSecondary,
                                  )
                                  .tabular,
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
    final c = context.designColors;
    final t = context.designText;
    final shape = DesignRadii.tileShape(
      side: BorderSide(color: c.border, width: 1),
    );

    return Semantics(
      button: true,
      label: 'Add bed',
      child: DecoratedBox(
        decoration: ShapeDecoration(color: c.surfaceSecondary, shape: shape),
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            hoverColor: c.interactiveHover,
            onTap: () {
              HapticFeedback.lightImpact();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: DesignSpacing.minTouchTarget,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacing.s12,
                  vertical: DesignSpacing.s12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(CupertinoIcons.plus, size: 14, color: c.textSecondary),
                    const SizedBox(width: DesignSpacing.s4),
                    Text(
                      'Bed',
                      style: t.labelCompact.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
