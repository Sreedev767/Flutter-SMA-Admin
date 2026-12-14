import 'package:flutter/material.dart';

import '../../../../core/design_system/design_system.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';

/// Shared icon button used in Room Board & Room Management headers.
class RoomHeaderIconButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const RoomHeaderIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: AppShapes.decoration(
            color: isDark ? AppColors.darkSurface : AppColors.lightSurface,
            radius: 12,
            borderColor: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            borderWidth: 0.8,
          ),
          child: Icon(
            icon,
            size: 18,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
          ),
        ),
      ),
    );
  }
}

/// Shared compact Occupancy Summary Strip for both Board and Management screens.
class RoomOccupancySummaryStrip extends StatelessWidget {
  final int total;
  final int vacant;
  final int occupied;
  final int notice;
  final int maintenance;
  final String vacantLabel;
  final BedStatus? selectedStatus;
  final ValueChanged<BedStatus?> onSelectStatus;

  const RoomOccupancySummaryStrip({
    super.key,
    required this.total,
    required this.vacant,
    required this.occupied,
    required this.notice,
    required this.maintenance,
    this.vacantLabel = 'Vacant',
    required this.selectedStatus,
    required this.onSelectStatus,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IosG2Card(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      cornerRadius: 16,
      child: Row(
        children: [
          _MetricCell(
            label: 'Total',
            value: total,
            color: isDark
                ? AppColors.darkTextPrimary
                : AppColors.lightTextPrimary,
            selected: selectedStatus == null,
            onTap: () => onSelectStatus(null),
          ),
          _MetricCell(
            label: vacantLabel,
            value: vacant,
            color: const Color(0xFF34C759),
            selected: selectedStatus == BedStatus.vacant,
            onTap: () => onSelectStatus(BedStatus.vacant),
          ),
          _MetricCell(
            label: 'Occupied',
            value: occupied,
            color: AppColors.brandRose,
            selected: selectedStatus == BedStatus.occupied,
            onTap: () => onSelectStatus(BedStatus.occupied),
          ),
          _MetricCell(
            label: 'Notice',
            value: notice,
            color: const Color(0xFFFF9F0A),
            selected: selectedStatus == BedStatus.notice,
            onTap: () => onSelectStatus(BedStatus.notice),
          ),
          _MetricCell(
            label: 'Maint.',
            value: maintenance,
            color: const Color(0xFF8E8E93),
            selected: selectedStatus == BedStatus.maintenance,
            onTap: () => onSelectStatus(BedStatus.maintenance),
          ),
        ],
      ),
    );
  }
}

class _MetricCell extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _MetricCell({
    required this.label,
    required this.value,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final sub = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: selected
              ? AppShapes.decoration(
                  color: color.withValues(alpha: isDark ? 0.16 : 0.09),
                  radius: 10,
                )
              : null,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$value',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: color,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: sub,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Shared Floor Pill selector tab. Uses `Container` instead of `AnimatedContainer`
/// to avoid Flutter 3.x `ShapeDecoration` gradient-to-color lerp assertions.
class RoomFloorPillTab extends StatelessWidget {
  final String label;
  final int? count;
  final bool selected;
  final VoidCallback onTap;

  const RoomFloorPillTab({
    super.key,
    required this.label,
    this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? null
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final border = selected
        ? BorderSide.none
        : BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            width: 0.9,
          );
    final fg = selected
        ? Colors.white
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        decoration: ShapeDecoration(
          gradient: selected ? AppColors.brandRoseGradient : null,
          color: bg,
          shape: AppShapes.chip(side: border),
        ),
        child: Text(
          count != null ? '$label ($count)' : label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            color: fg,
          ),
        ),
      ),
    );
  }
}

/// Shared Bed/Unit status filter pill.
class RoomStatusFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final VoidCallback onTap;

  const RoomStatusFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = selected
        ? accent.withValues(alpha: isDark ? 0.22 : 0.13)
        : (isDark ? AppColors.darkSurface : AppColors.lightSurface);
    final borderColor = selected
        ? accent
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6.5),
        decoration: AppShapes.decoration(
          color: bg,
          radius: 11,
          borderColor: borderColor,
          borderWidth: selected ? 1.25 : 0.8,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(color: accent, shape: BoxShape.circle),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected
                    ? accent
                    : (isDark
                        ? AppColors.darkTextPrimary
                        : AppColors.lightTextPrimary),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
