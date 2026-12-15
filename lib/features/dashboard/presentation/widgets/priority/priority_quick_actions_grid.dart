import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/design/design.dart';
import '../../../../../core/security/permissions/permission_gate.dart';

enum QuickActionTone { brand, warning, paid, info }

class PriorityQuickActionSpec {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final QuickActionTone tone;
  final String route;
  final String menuKey;
  final bool isPrimaryHero;

  const PriorityQuickActionSpec({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.route,
    required this.menuKey,
    this.isPrimaryHero = false,
  });

  Color resolveAccent(DesignColorTokens c) => switch (tone) {
    QuickActionTone.brand => c.brandPrimary,
    QuickActionTone.warning => c.warning.accent,
    QuickActionTone.paid => c.statusPaid.accent,
    QuickActionTone.info => c.info.accent,
  };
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
      tone: QuickActionTone.brand,
      route: '/bookings?action=new',
      menuKey: 'booking',
      isPrimaryHero: true,
    ),
    PriorityQuickActionSpec(
      id: 'housekeeping',
      title: 'Housekeeping',
      subtitle: 'Rooms & turnover',
      icon: CupertinoIcons.wrench,
      tone: QuickActionTone.warning,
      route: '/operations?tab=housekeeping',
      menuKey: 'assets.rooms',
    ),
    PriorityQuickActionSpec(
      id: 'collect_rent',
      title: 'Collect Rent',
      subtitle: 'Record fee payment',
      icon: CupertinoIcons.doc_text,
      tone: QuickActionTone.paid,
      route: '/finance',
      menuKey: 'assets.payments',
    ),
    PriorityQuickActionSpec(
      id: 'residents',
      title: 'Residents',
      subtitle: 'Active stays & KYC',
      icon: CupertinoIcons.person_2,
      tone: QuickActionTone.info,
      route: '/residents',
      menuKey: 'assets.occupants',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            const Expanded(child: _SectionLabel(title: 'Quick Actions')),
            const SizedBox(width: DesignSpacing.s8),
            Flexible(
              child: Text(
                'Swipe down to reload',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: t.caption.copyWith(
                  fontSize: 11.5,
                  color: c.textSecondary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignSpacing.s12),
        LayoutBuilder(
          builder: (context, constraints) {
            final cols = constraints.maxWidth >= 680 ? 4 : 2;
            final itemWidth =
                (constraints.maxWidth - (DesignSpacing.s12 * (cols - 1))) /
                cols;
            return Wrap(
              spacing: DesignSpacing.s12,
              runSpacing: DesignSpacing.s12,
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
    final c = context.designColors;
    final t = context.designText;
    final isDark = c.isDark;
    final isHero = widget.spec.isPrimaryHero;
    final accent = widget.spec.resolveAccent(c);
    final primaryText = isHero ? c.onBrand : c.textPrimary;
    final secondaryText =
        isHero ? c.onBrand.withValues(alpha: 0.86) : c.textSecondary;
    final arrowColor =
        isHero ? c.onBrand.withValues(alpha: 0.90) : c.textTertiary;

    return Semantics(
      button: true,
      label: '${widget.spec.title}. ${widget.spec.subtitle}',
      child: AnimatedScale(
        scale: _pressed ? 0.96 : 1.0,
        duration: DesignMotion.resolve(context, DesignMotion.instant),
        curve: DesignMotion.standard,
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
              gradient: isHero ? c.brandGradient : null,
              color: isHero ? null : c.surface,
              borderRadius: DesignRadii.cardBorderRadius,
              border: isHero ? null : Border.all(color: c.divider),
              boxShadow: isHero
                  ? DesignElevation.brandGlow(isDark: isDark)
                  : DesignElevation.sm(isDark: isDark),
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
                            ? c.onBrand.withValues(alpha: 0.18)
                            : accent.withValues(alpha: isDark ? 0.22 : 0.11),
                        borderRadius: DesignRadii.chipBorderRadius,
                      ),
                      child: Icon(
                        widget.spec.icon,
                        size: 18,
                        color: isHero ? c.onBrand : accent,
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
                  style: t.bodyStrong.copyWith(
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
                  style: t.caption.copyWith(
                    fontSize: 11.5,
                    color: secondaryText,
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

class _SectionLabel extends StatelessWidget {
  final String title;

  const _SectionLabel({required this.title});

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;
    return Text(
      title,
      style: t.titleSmall.copyWith(
        fontSize: 16.5,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: c.textPrimary,
      ),
    );
  }
}
