import 'package:flutter/material.dart';
import '../../../../core/design_system/foundation/colors/semantic_colors.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../domain/entities/staff_permission.dart';

class StaffPermissionItemWidget extends StatefulWidget {
  final StaffPermission permission;
  final void Function(int menuId, String toggleType, bool value) onToggle;
  final bool isReadOnly;
  final bool isFirst;
  final bool isLast;

  const StaffPermissionItemWidget({
    super.key,
    required this.permission,
    required this.onToggle,
    this.isReadOnly = false,
    this.isFirst = false,
    this.isLast = false,
  });

  @override
  State<StaffPermissionItemWidget> createState() =>
      _StaffPermissionItemWidgetState();
}

class _StaffPermissionItemWidgetState extends State<StaffPermissionItemWidget> {
  bool _isExpanded = false;

  IconData _resolveIcon(StaffPermission item) {
    final key = item.menuKey.trim().toLowerCase();
    final name = item.menuName.trim().toLowerCase();
    if (key == 'assets.rooms' || name == 'rooms' || item.menuId == 6) {
      return Icons.meeting_room_outlined;
    }
    if (key == 'assets.meals' || name == 'meals' || item.menuId == 9) {
      return Icons.restaurant_menu_rounded;
    }
    if (key == 'assets.occupants' || name == 'occupants' || item.menuId == 8) {
      return Icons.people_outline_rounded;
    }
    if (key == 'assets.payments' || name == 'payments' || item.menuId == 3) {
      return Icons.account_balance_wallet_outlined;
    }
    if (key == 'booking' || name == 'booking' || item.menuId == 2) {
      return Icons.event_note_outlined;
    }
    if (key == 'reports' || name == 'reports' || item.menuId == 4) {
      return Icons.analytics_outlined;
    }
    return Icons.tune_rounded;
  }

  String _resolveDisplayTitle(StaffPermission item) {
    final key = item.menuKey.trim().toLowerCase();
    final name = item.menuName.trim().toLowerCase();
    if (key == 'assets.rooms' || name == 'rooms' || item.menuId == 6) {
      return 'Rooms';
    }
    if (key == 'assets.meals' || name == 'meals' || item.menuId == 9) {
      return 'Meals';
    }
    if (key == 'assets.occupants' || name == 'occupants' || item.menuId == 8) {
      return 'Occupants';
    }
    if (key == 'assets.payments' || name == 'payments' || item.menuId == 3) {
      return 'Payments';
    }
    if (key == 'booking' || name == 'booking' || item.menuId == 2) {
      return 'Booking';
    }
    if (key == 'reports' || name == 'reports' || item.menuId == 4) {
      return 'Reports';
    }
    return item.menuName;
  }

  String _resolveSubtitle(StaffPermission item) {
    final key = item.menuKey.trim().toLowerCase();
    final name = item.menuName.trim().toLowerCase();
    if (key == 'assets.rooms' || name == 'rooms' || item.menuId == 6) {
      return 'Room inventory, status and housekeeping access';
    }
    if (key == 'assets.meals' || name == 'meals' || item.menuId == 9) {
      return 'Meal plans, dining orders and kitchen logs';
    }
    if (key == 'assets.occupants' || name == 'occupants' || item.menuId == 8) {
      return 'Resident directory and guest profiles';
    }
    if (key == 'assets.payments' || name == 'payments' || item.menuId == 3) {
      return 'Payment collection, receipts and billing logs';
    }
    if (key == 'booking' || name == 'booking' || item.menuId == 2) {
      return 'Create reservations and manage booking lists';
    }
    if (key == 'reports' || name == 'reports' || item.menuId == 4) {
      return 'Operational, guest and financial report access';
    }
    return 'Manage module access permissions';
  }

  int _enabledFlagCount(StaffPermission item) {
    int count = 0;
    if (item.canView) count++;
    if (item.canAdd) count++;
    if (item.canEdit) count++;
    if (item.canDelete) count++;
    return count;
  }

  String _resolveSummaryLabel(StaffPermission item) {
    if (item.children.isNotEmpty) {
      final totalFlags = item.children.length * 4;
      final enabledFlags = item.children.fold<int>(
        0,
        (sum, c) => sum + _enabledFlagCount(c),
      );
      if (enabledFlags == 0) return 'No Access';
      if (enabledFlags == totalFlags) return 'Full Access';
      return '$enabledFlags/$totalFlags Active';
    }
    final count = _enabledFlagCount(item);
    if (count == 0) return 'No Access';
    if (count == 4) return 'Full Access';
    if (count == 1 && item.canView) return 'View Only';
    return '$count/4 Active';
  }

  bool _hasAnyAccess(StaffPermission item) {
    if (item.children.isNotEmpty) {
      return item.children.any((c) => _enabledFlagCount(c) > 0);
    }
    return _enabledFlagCount(item) > 0;
  }

  String _resolveChildDisplayTitle(StaffPermission child) {
    final key = child.menuKey.trim().toLowerCase();
    final name = child.menuName.trim().toLowerCase();
    if (key == 'booking.create' || name == 'addbooking' || child.menuId == 10) {
      return 'Add Booking';
    }
    if (key == 'booking.list' || name == 'listbooking' || child.menuId == 11) {
      return 'List Booking';
    }
    return child.menuName;
  }

  String _resolveChildSubtitle(StaffPermission child) {
    final key = child.menuKey.trim().toLowerCase();
    final name = child.menuName.trim().toLowerCase();
    if (key == 'booking.create' || name == 'addbooking' || child.menuId == 10) {
      return 'Create new reservations (${child.menuName})';
    }
    if (key == 'booking.list' || name == 'listbooking' || child.menuId == 11) {
      return 'View and manage booking records (${child.menuName})';
    }
    return child.menuKey;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final item = widget.permission;
    final icon = _resolveIcon(item);
    final title = _resolveDisplayTitle(item);
    final subtitle = _resolveSubtitle(item);
    final summaryLabel = _resolveSummaryLabel(item);
    final hasAccess = _hasAnyAccess(item);

    final borderRadius = BorderRadius.vertical(
      top: widget.isFirst ? const Radius.circular(20) : Radius.zero,
      bottom: widget.isLast ? const Radius.circular(20) : Radius.zero,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: borderRadius,
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.brandPrimary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    alignment: Alignment.center,
                    child: Icon(icon, color: colors.brandPrimary, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: TextStyle(
                            color: colors.textPrimary,
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: colors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: hasAccess
                          ? colors.brandPrimary.withValues(alpha: 0.14)
                          : colors.background,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: hasAccess
                            ? colors.brandPrimary.withValues(alpha: 0.35)
                            : colors.border,
                      ),
                    ),
                    child: Text(
                      summaryLabel,
                      style: TextStyle(
                        color: hasAccess
                            ? colors.brandPrimary
                            : colors.textMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: colors.textMuted,
                    size: 22,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isExpanded)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
            decoration: BoxDecoration(
              color: colors.background.withValues(alpha: 0.45),
              borderRadius: widget.isLast
                  ? const BorderRadius.vertical(bottom: Radius.circular(20))
                  : BorderRadius.zero,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Divider(height: 1, color: colors.border),
                const SizedBox(height: 12),
                if (item.children.isNotEmpty)
                  ...List.generate(item.children.length, (index) {
                    final child = item.children[index];
                    return Padding(
                      padding: EdgeInsets.only(
                        bottom: index < item.children.length - 1 ? 14 : 0,
                      ),
                      child: _buildBookingSubSection(child, colors),
                    );
                  })
                else
                  _buildPermissionSwitchesGrid(item, colors),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildBookingSubSection(StaffPermission child, SemanticColors colors) {
    final childTitle = _resolveChildDisplayTitle(child);
    final childSubtitle = _resolveChildSubtitle(child);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            childTitle,
            style: TextStyle(
              color: colors.textPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            childSubtitle,
            style: TextStyle(color: colors.textMuted, fontSize: 11),
          ),
          const SizedBox(height: 10),
          _buildPermissionSwitchesGrid(child, colors),
        ],
      ),
    );
  }

  Widget _buildPermissionSwitchesGrid(
    StaffPermission target,
    SemanticColors colors,
  ) {
    return Column(
      children: [
        _buildSwitchRow(
          label: 'View',
          description: 'View records and details',
          value: target.canView,
          onChanged: (val) => widget.onToggle(target.menuId, 'view', val),
          colors: colors,
        ),
        Divider(height: 1, color: colors.border.withValues(alpha: 0.6)),
        _buildSwitchRow(
          label: 'Add',
          description: 'Create new entries',
          value: target.canAdd,
          onChanged: (val) => widget.onToggle(target.menuId, 'add', val),
          colors: colors,
        ),
        Divider(height: 1, color: colors.border.withValues(alpha: 0.6)),
        _buildSwitchRow(
          label: 'Edit',
          description: 'Update existing records',
          value: target.canEdit,
          onChanged: (val) => widget.onToggle(target.menuId, 'edit', val),
          colors: colors,
        ),
        Divider(height: 1, color: colors.border.withValues(alpha: 0.6)),
        _buildSwitchRow(
          label: 'Delete',
          description: 'Remove records',
          value: target.canDelete,
          onChanged: (val) => widget.onToggle(target.menuId, 'delete', val),
          colors: colors,
        ),
      ],
    );
  }

  Widget _buildSwitchRow({
    required String label,
    required String description,
    required bool value,
    required ValueChanged<bool> onChanged,
    required SemanticColors colors,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  description,
                  style: TextStyle(color: colors.textSecondary, fontSize: 11),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: widget.isReadOnly ? null : onChanged,
            activeThumbColor: Colors.white,
            activeTrackColor: colors.brandPrimary,
          ),
        ],
      ),
    );
  }
}
