import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../domain/entities/quick_action.dart';

/// Reusable Quick Action Tile matching Figma & Screenshot specs:
/// - Circular icon button with dark translucent background
/// - Supports SVGs and Material icons
/// - Floating red pill badge (#FF383C 'Add Payments' / 'New')
/// - Optional forceWhiteText for red hero strip card
class QuickActionTile extends StatefulWidget {
  final QuickActionItem action;
  final VoidCallback? onTap;
  final bool forceWhiteText;

  const QuickActionTile({
    super.key,
    required this.action,
    this.onTap,
    this.forceWhiteText = false,
  });

  @override
  State<QuickActionTile> createState() => _QuickActionTileState();
}

class _QuickActionTileState extends State<QuickActionTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _pressController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _pressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(
      CurvedAnimation(parent: _pressController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final action = widget.action;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final iconBgColor = action.isDisabled
        ? Colors.transparent
        : (isDark
            ? (_isHovered ? const Color(0xFF1F1F24) : DashboardColors.circleIconBg)
            : (_isHovered ? const Color(0xFFE2E8F0) : const Color(0x1FFFFFFF)));

    final iconColor = action.isNew
        ? const Color(0xFFFF383C)
        : (isDark || widget.forceWhiteText ? const Color(0xFFF2F2F7) : const Color(0xFF0F172A));

    final labelColor = widget.forceWhiteText
        ? Colors.white
        : (action.isDisabled
            ? const Color(0xFF888888)
            : (isDark ? const Color(0xFFD9D9D9) : const Color(0xFF0F172A)));

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: action.isDisabled ? null : (_) => _pressController.forward(),
        onTapUp: action.isDisabled
            ? null
            : (_) {
                _pressController.reverse();
                widget.onTap?.call();
              },
        onTapCancel: action.isDisabled ? null : () => _pressController.reverse(),
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 6),

                  // 58x58 Circle Icon Container with optional red ring border
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: iconBgColor,
                      shape: BoxShape.circle,
                      border: action.isNew
                          ? Border.all(color: const Color(0xFFFF383C), width: 2)
                          : Border.all(
                              color: isDark ? const Color(0xFF2A2A2C) : Colors.white.withValues(alpha: 0.15),
                              width: 1,
                            ),
                    ),
                    child: Center(
                      child: action.assetPath != null
                          ? SvgPicture.asset(
                              action.assetPath!,
                              width: 25,
                              height: 25,
                              colorFilter: ColorFilter.mode(
                                iconColor,
                                BlendMode.srcIn,
                              ),
                              placeholderBuilder: (_) => Icon(
                                action.icon,
                                color: iconColor,
                                size: 25,
                              ),
                            )
                          : (action.isDisabled
                              ? const Icon(
                                  Icons.crop_square_rounded,
                                  color: Color(0xFF666666),
                                  size: 22,
                                )
                              : Icon(
                                  action.icon,
                                  color: iconColor,
                                  size: 25,
                                )),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // Tile Label (White text when forceWhiteText = true)
                  Text(
                    action.title,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: labelColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'SF Pro',
                      height: 1.2,
                    ),
                  ),
                ],
              ),

              // Floating Red Pill Badge (#FF383C 'Add Payments' or 'New')
              if (action.badgeText != null && !action.isDisabled)
                Positioned(
                  top: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF383C),
                      borderRadius: BorderRadius.circular(DashboardRadius.badgePill),
                    ),
                    child: Text(
                      action.badgeText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        fontFamily: 'SF Pro',
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
