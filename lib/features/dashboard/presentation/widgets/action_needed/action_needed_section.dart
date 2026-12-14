import 'package:flutter/material.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/theme/dashboard_theme_extension.dart';
import '../../../domain/entities/action_needed_item.dart';
import 'action_needed_card.dart';

/// Action Needed Section Container matching Figma specs:
/// - Title "Action Needed" + 20x20 #FF383C count badge (2)
/// - View More link #FF383C
/// - List of pill cards
class ActionNeededSection extends StatelessWidget {
  final List<ActionNeededItem> items;
  final ValueChanged<ActionNeededItem>? onItemTap;
  final VoidCallback? onViewMoreTap;

  const ActionNeededSection({
    super.key,
    required this.items,
    this.onItemTap,
    this.onViewMoreTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.dashboardTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row: Title + Count Badge + View More Link
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  'Action Needed',
                  style: TextStyle(
                    color: theme.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    fontFamily: 'SF Pro',
                  ),
                ),
                const SizedBox(width: 8),
                if (items.isNotEmpty)
                  Container(
                    width: 20,
                    height: 20,
                    decoration: const BoxDecoration(
                      color: DashboardColors.primaryAccent,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '${items.length}',
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Hanken Grotesk',
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            InkWell(
              onTap: onViewMoreTap,
              borderRadius: BorderRadius.circular(4),
              child: const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'View more',
                      style: TextStyle(
                        color: DashboardColors.primaryAccent,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        fontFamily: 'SF Pro',
                      ),
                    ),
                    SizedBox(width: 2),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: DashboardColors.primaryAccent,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        // List of Action Cards
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: items.length,
          separatorBuilder: (context, index) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final item = items[index];
            return ActionNeededCard(
              item: item,
              onTap: () => onItemTap?.call(item),
            );
          },
        ),
      ],
    );
  }
}
