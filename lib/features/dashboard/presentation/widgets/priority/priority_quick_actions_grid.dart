import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/security/permissions/permission_gate.dart';

class PriorityQuickActionSpec {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String route;
  final String menuKey;
  final bool isPrimaryHero;

  const PriorityQuickActionSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
    required this.route,
    required this.menuKey,
    this.isPrimaryHero = false,
  });
}

/// Priority 1: Editorial 2x2 Squircle Quick Actions Grid matching the DormIn v2 Home UI.
/// Card 1 is the Crimson Primary CTA ("New Booking"), followed by crisp white operational cards.
/// Each tile is wrapped in `PermissionGate` so Staff only see permitted actions.
class PriorityQuickActionsGrid extends StatelessWidget {
  final ValueChanged<String> onNavigate;

  const PriorityQuickActionsGrid({super.key, required this.onNavigate});

  static const List<PriorityQuickActionSpec> _actions = [
    PriorityQuickActionSpec(
      id: 'new_booking',
      title: 'New Booking',
      subtitle: 'Reserve bed or unit',
      icon: CupertinoIcons.calendar_badge_plus,
      accent: AppColors.brandRose,
      route: '/bookings?action=new',
      menuKey: 'booking',
      isPrimaryHero: true,
    ),
    PriorityQuickActionSpec(
      id: 'housekeeping',
      title: 'Housekeeping',
      subtitle: 'Rooms & turnover',
      icon: CupertinoIcons.wrench,
      accent: Color(0xFFD97706),
      route: '/operations?tab=housekeeping',
      menuKey: 'assets.rooms',
    ),
    PriorityQuickActionSpec(
      id: 'collect_rent',
      title: 'Collect Rent',
      subtitle: 'Record fee payment',
      icon: CupertinoIcons.doc_text,
      accent: Color(0xFF059669),
      route: '/finance',
      menuKey: 'assets.payments',
    ),
    PriorityQuickActionSpec(
      id: 'residents',
      title: 'Residents',
      subtitle: 'Active stays & KYC',
      icon: CupertinoIcons.person_2,
      accent: Color(0xFF2563EB),
      route: '/residents',
      menuKey: 'assets.occupants',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const _SectionLabel(title: 'Quick Actions'),
            Text(
              'Swipe down to reload',
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w500,
                color: secondaryText,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 680 ? 4 : 2;
            final itemWidth =
                (constraints.maxWidth - (12.0 * (cols - 1))) / cols;
            return Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _actions.map((action) {
                return PermissionGate(
                  menuKey: action.menuKey,
                  hideWhenLocked: true,
                  loadingFallback: const SizedBox.shrink(),
                  child: SizedBox(
                    width: itemWidth,
                    child: _TactileActionTile(
                      spec: action,
                      onTap: () => onNavigate(action.route),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }
}

class _TactileActionTile extends StatefulWidget {
  final PriorityQuickActionSpec spec;
  final VoidCallback onTap;

  const _TactileActionTile({required this.spec, required this.onTap});

  @override
  State<_TactileActionTile> createState() => _TactileActionTileState();
}

class _TactileActionTileState extends State<_TactileActionTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isHero = widget.spec.isPrimaryHero;
    final primaryText = isHero
        ? Colors.white
        : (isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary);
    final secondaryText = isHero
        ? Colors.white.withValues(alpha: 0.86)
        : (isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary);
    final arrowColor = isHero
        ? Colors.white.withValues(alpha: 0.90)
        : (isDark ? AppColors.darkTextSecondary : const Color(0xFF94A3B8));

    return AnimatedScale(
      scale: _pressed ? 0.96 : 1.0,
      duration: const Duration(milliseconds: 110),
      curve: Curves.easeOutCubic,
      child: GestureDetector(
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        onTap: () {
          HapticFeedback.lightImpact();
          widget.onTap();
        },
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            gradient: isHero
                ? const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
                  )
                : null,
            color: isHero
                ? null
                : (isDark ? AppColors.darkSurface : Colors.white),
            borderRadius: BorderRadius.circular(20),
            border: isHero
                ? null
                : Border.all(
                    color: isDark
                        ? AppColors.darkSeparator
                        : const Color(0xFFE2E8F0).withValues(alpha: 0.8),
                  ),
            boxShadow: [
              BoxShadow(
                color: isHero
                    ? const Color(0xFFE11D48).withValues(alpha: 0.28)
                    : Colors.black.withValues(alpha: isDark ? 0.22 : 0.04),
                blurRadius: isHero ? 16 : 10,
                offset: Offset(0, isHero ? 8 : 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: isHero
                          ? Colors.white.withValues(alpha: 0.18)
                          : widget.spec.accent.withValues(
                              alpha: isDark ? 0.22 : 0.11,
                            ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.spec.icon,
                      size: 18,
                      color: isHero ? Colors.white : widget.spec.accent,
                    ),
                  ),
                  Icon(
                    CupertinoIcons.arrow_up_right,
                    size: 16,
                    color: arrowColor,
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                widget.spec.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                widget.spec.subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: TextStyle(
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary,
      ),
    );
  }
}
