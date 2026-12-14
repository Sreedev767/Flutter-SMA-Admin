import 'package:flutter/material.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/widgets/figma_inner_shadow_painter.dart';
import '../../../domain/entities/action_needed_item.dart';

/// Pill Action Needed Card matching Figma specs:
/// - 398x50 pill card, border-radius 50px
/// - 30x30 circle icon (#F97316 for Maintenance, #34C759 for Financial)
/// - Title 13-14px Hanken Grotesk #FFFFFF, Subtitle 10-12px #9CA3AF
/// - Right 24x24 Arrow Button
class ActionNeededCard extends StatefulWidget {
  final ActionNeededItem item;
  final VoidCallback? onTap;

  const ActionNeededCard({
    super.key,
    required this.item,
    this.onTap,
  });

  @override
  State<ActionNeededCard> createState() => _ActionNeededCardState();
}

class _ActionNeededCardState extends State<ActionNeededCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final Color badgeColor = item.isMaintenance
        ? DashboardColors.orangeBadge
        : DashboardColors.greenBadge;

    final cardBg = isDark
        ? (_isHovered ? const Color(0xFF242428) : DashboardColors.cardDark)
        : (_isHovered ? const Color(0xFFF1F5F9) : Colors.white);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: onTap,
        child: CustomPaint(
          painter: FigmaInnerShadowPainter(
            borderRadius: DashboardRadius.actionPillCards,
            backgroundColor: cardBg,
            isDarkMode: isDark,
          ),
          child: Container(
            width: double.infinity,
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Left: 30x30 Badge Icon + Title/Subtitle
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: badgeColor,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      item.isMaintenance
                          ? Icons.settings_rounded
                          : Icons.account_balance_wallet_rounded,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          color: titleColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'Hanken Grotesk',
                        ),
                      ),
                      Text(
                        item.subtitle,
                        style: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 10,
                          fontWeight: FontWeight.w400,
                          fontFamily: 'Hanken Grotesk',
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              // Right: 20x20 #FF383C Arrow Button or Chevron
              Container(
                width: 24,
                height: 24,
                decoration: const BoxDecoration(
                  color: DashboardColors.primaryAccent,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: Colors.black,
                  size: 14,
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  VoidCallback? get onTap => widget.onTap;
}
