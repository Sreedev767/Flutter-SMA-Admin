import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/design/design.dart';
import '../../infrastructure/dtos/room_bed_dtos.dart';

/// Shared icon button used in Room Board & Room Management headers.
/// Enforces a `>= 48dp` accessible hit target with hover/focus and semantics.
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
    final c = context.designColors;
    final shape = DesignRadii.chipShape(
      side: BorderSide(color: c.border, width: 1),
    );

    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(
        message: tooltip,
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: DesignSpacing.minTouchTarget,
            minHeight: DesignSpacing.minTouchTarget,
          ),
          child: Center(
            child: DecoratedBox(
              decoration: DesignRadii.decoration(
                color: c.surfaceSecondary,
                radius: DesignRadii.chip,
                borderColor: c.border,
              ),
              child: Material(
                type: MaterialType.transparency,
                shape: shape,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  customBorder: shape,
                  hoverColor: c.interactiveHover,
                  splashColor: c.interactivePressed,
                  onTap: () {
                    HapticFeedback.selectionClick();
                    onTap();
                  },
                  child: SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(icon, size: 18, color: c.textPrimary),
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

/// Shared compact Occupancy Summary Strip for both Board and Management screens.
/// Colors Occupied using canonical `c.statusOccupied` (Indigo/Royal Blue).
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
    final c = context.designColors;
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignSpacing.s8,
        vertical: DesignSpacing.s8,
      ),
      radius: DesignRadii.tile,
      child: Row(
        children: [
          _MetricCell(
            label: 'Total',
            value: total,
            foreground: c.textPrimary,
            selectedBackground: c.surfaceSecondary,
            selectedBorder: c.borderStrong,
            selected: selectedStatus == null,
            onTap: () => onSelectStatus(null),
          ),
          _MetricCell(
            label: vacantLabel,
            value: vacant,
            foreground: c.statusVacant.foreground,
            selectedBackground: c.statusVacant.background,
            selectedBorder: c.statusVacant.border,
            selected: selectedStatus == BedStatus.vacant,
            onTap: () => onSelectStatus(BedStatus.vacant),
          ),
          _MetricCell(
            label: 'Occupied',
            value: occupied,
            foreground: c.statusOccupied.foreground,
            selectedBackground: c.statusOccupied.background,
            selectedBorder: c.statusOccupied.border,
            selected: selectedStatus == BedStatus.occupied,
            onTap: () => onSelectStatus(BedStatus.occupied),
          ),
          _MetricCell(
            label: 'Notice',
            value: notice,
            foreground: c.statusNotice.foreground,
            selectedBackground: c.statusNotice.background,
            selectedBorder: c.statusNotice.border,
            selected: selectedStatus == BedStatus.notice,
            onTap: () => onSelectStatus(BedStatus.notice),
          ),
          _MetricCell(
            label: 'Maint.',
            value: maintenance,
            foreground: c.statusMaintenance.foreground,
            selectedBackground: c.statusMaintenance.background,
            selectedBorder: c.statusMaintenance.border,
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
  final Color foreground;
  final Color selectedBackground;
  final Color selectedBorder;
  final bool selected;
  final VoidCallback onTap;

  const _MetricCell({
    required this.label,
    required this.value,
    required this.foreground,
    required this.selectedBackground,
    required this.selectedBorder,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final shape = DesignRadii.chipShape(
      side: selected
          ? BorderSide(color: selectedBorder, width: 1)
          : BorderSide.none,
    );

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label: $value',
        child: Material(
          type: MaterialType.transparency,
          shape: shape,
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            customBorder: shape,
            hoverColor: c.interactiveHover,
            splashColor: c.interactivePressed,
            onTap: () {
              HapticFeedback.selectionClick();
              onTap();
            },
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: DesignSpacing.minTouchTarget,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignSpacing.s4,
                  vertical: DesignSpacing.s4,
                ),
                decoration: selected
                    ? DesignRadii.decoration(
                        color: selectedBackground,
                        radius: DesignRadii.chip,
                        borderColor: selectedBorder,
                      )
                    : null,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '$value',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.titleSmall
                          .copyWith(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                          )
                          .tabular,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: t.caption.copyWith(
                        color: c.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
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
    final c = context.designColors;
    final t = context.designText;
    final display = count != null ? '$label ($count)' : label;
    final shape = DesignRadii.chipShape(
      side: selected ? BorderSide.none : BorderSide(color: c.border, width: 1),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: display,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: DesignSpacing.minTouchTarget,
        ),
        child: Center(
          child: DecoratedBox(
            decoration: ShapeDecoration(
              gradient: selected ? c.brandGradient : null,
              color: selected ? null : c.surface,
              shape: shape,
            ),
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: shape,
                hoverColor: selected
                    ? c.onBrand.withValues(alpha: 0.12)
                    : c.interactiveHover,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s16,
                    vertical: DesignSpacing.s8,
                  ),
                  child: Text(
                    display,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.labelCompact
                        .copyWith(
                          color: selected ? c.onBrand : c.textPrimary,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w600,
                        )
                        .tabular,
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

/// Shared Bed/Unit status filter pill (`>= 48dp` hit target).
class RoomStatusFilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final Color accent;
  final Color? selectedForeground;
  final Color? selectedBackground;
  final Color? selectedBorder;
  final VoidCallback onTap;

  const RoomStatusFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.accent,
    this.selectedForeground,
    this.selectedBackground,
    this.selectedBorder,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    final bg = selected
        ? (selectedBackground ??
              accent.withValues(alpha: c.isDark ? 0.22 : 0.12))
        : c.surface;
    final borderColor = selected ? (selectedBorder ?? accent) : c.border;
    final textColor = selected ? (selectedForeground ?? accent) : c.textPrimary;
    final shape = DesignRadii.chipShape(
      side: BorderSide(color: borderColor, width: selected ? 1.25 : 1),
    );

    return Semantics(
      button: true,
      selected: selected,
      label: 'Filter by $label',
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: DesignSpacing.minTouchTarget,
        ),
        child: Center(
          child: DecoratedBox(
            decoration: ShapeDecoration(color: bg, shape: shape),
            child: Material(
              type: MaterialType.transparency,
              shape: shape,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                customBorder: shape,
                hoverColor: c.interactiveHover,
                onTap: () {
                  HapticFeedback.selectionClick();
                  onTap();
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignSpacing.s12,
                    vertical: DesignSpacing.s8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: accent,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: DesignSpacing.s8),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelCompact.copyWith(
                          color: textColor,
                          fontWeight: selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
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
