import 'package:flutter/material.dart';
import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../domain/entities/quick_action.dart';
import '../quick_actions/quick_action_tile.dart';

/// 4-Button Hero Quick Actions Strip Card placed inside the Red Hero Section
/// directly below KPI Cards:
/// - Dark translucent glass container (NO white background!)
/// - White text labels for action titles
/// - Dark translucent circular icon buttons
class HeroQuickActionsBar extends StatelessWidget {
  final List<QuickActionItem> actions;
  final RoleType? role;
  final ValueChanged<QuickActionItem>? onActionTap;

  const HeroQuickActionsBar({
    super.key,
    required this.actions,
    this.role,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final filtered = role == null
        ? actions
        : actions
              .where(
                (a) => a.allowedRoles.isEmpty || a.allowedRoles.contains(role),
              )
              .toList();
    final displayActions = filtered.take(4).toList();
    if (displayActions.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0x3A29293A), // Translucent dark glass fill
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: displayActions.map((action) {
          return Expanded(
            child: QuickActionTile(
              action: action,
              onTap: () => onActionTap?.call(action),
              forceWhiteText: true, // Forces white text on red hero card
            ),
          );
        }).toList(),
      ),
    );
  }
}
