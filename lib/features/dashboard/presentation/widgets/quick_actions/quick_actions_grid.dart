import 'package:flutter/material.dart';
import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/theme/dashboard_theme_extension.dart';
import '../../../../../core/widgets/figma_inner_shadow_painter.dart';
import '../../../domain/entities/quick_action.dart';
import 'quick_action_tile.dart';

/// Quick Actions Grid Container matching Figma & Screenshot specs:
/// - Header: "Quick Actions"
/// - 4-column layout with 2 rows of 8 action tiles
/// - Inner Shadows: Theme-adaptive 6-layer inner shadow painter with 28px radius
class QuickActionsGrid extends StatelessWidget {
  final List<QuickActionItem> actions;
  final RoleType? role;
  final ValueChanged<QuickActionItem>? onActionTap;

  const QuickActionsGrid({
    super.key,
    required this.actions,
    this.role,
    this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    final visibleActions = role == null
        ? actions
        : actions
              .where(
                (a) => a.allowedRoles.isEmpty || a.allowedRoles.contains(role),
              )
              .toList();
    if (visibleActions.isEmpty) return const SizedBox.shrink();

    final theme = context.dashboardTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? DashboardColors.cardDark : Colors.white;

    return CustomPaint(
      painter: FigmaInnerShadowPainter(
        borderRadius: 28,
        backgroundColor: cardBg,
        isDarkMode: isDark,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Section Heading ("Quick Actions")
            Text(
              'Quick Actions',
              style: TextStyle(
                color: theme.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.bold,
                fontFamily: 'SF Pro',
              ),
            ),
            const SizedBox(height: 2),

            // Grid View (3 Columns, 2 Rows - 6 items)
            GridView.builder(
              padding: const EdgeInsets.only(top: 12),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: visibleActions.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                childAspectRatio: 0.85,
                crossAxisSpacing: 10,
                mainAxisSpacing: 12,
              ),
              itemBuilder: (context, index) {
                final action = visibleActions[index];
                return QuickActionTile(
                  action: action,
                  onTap: () => onActionTap?.call(action),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
