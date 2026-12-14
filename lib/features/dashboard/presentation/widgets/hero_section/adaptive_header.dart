import 'package:flutter/material.dart';
import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/adaptive/domain/policies/permission_policy.dart';
import '../../../../../core/theme/dashboard_theme_extension.dart';

class AdaptiveHeader extends StatelessWidget {
  final String initials;
  final String propertyName;
  final RoleType role;
  final String greeting;
  final int notificationCount;
  final VoidCallback? onAvatarTap;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onPropertyTap;

  const AdaptiveHeader({
    super.key,
    required this.initials,
    required this.propertyName,
    required this.role,
    required this.greeting,
    this.notificationCount = 3,
    this.onAvatarTap,
    this.onNotificationTap,
    this.onPropertyTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.dashboardTheme;
    final bool isAdminOrManager = PermissionPolicy.isManagementRole(role);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Left: Avatar + (Property Title Dropdown for Admin vs Greeting for Staff)
          Row(
            children: [
              GestureDetector(
                onTap: onAvatarTap,
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: const Color(0xFFC6C6C8),
                      width: 1,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      initials,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (isAdminOrManager)
                InkWell(
                  onTap: onPropertyTap,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          propertyName,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: Color(0xFF9CA3AF),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Text(
                    greeting,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'Hanken Grotesk',
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
            ],
          ),

          // Right: Notification Bell Button
          GestureDetector(
            onTap: onNotificationTap,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                    border: Border.all(color: theme.glassBorder, width: 1),
                  ),
                  child: const Icon(
                    Icons.notifications_none_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                ),
                if (notificationCount > 0)
                  Positioned(
                    top: 2,
                    right: 2,
                    child: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
