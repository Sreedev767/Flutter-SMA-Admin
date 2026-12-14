import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/design_system/design_system.dart';
import '../../../../../core/security/permissions/user_permissions_model.dart';

/// Minimal Apple HIG Top Header for Priority Dashboard:
/// - Interactive Property Switcher pill opening `showIosG2BottomSheet`
/// - Subtle Role / Subscription badge
/// - Minimal `CupertinoIcons.bell` icon with live alert badge count
class DashboardTopHeader extends StatelessWidget {
  final AccessiblePropertyItem? activeProperty;
  final List<AccessiblePropertyItem> accessibleProperties;
  final UserPermissionsSummary? permissions;
  final int alertCount;
  final ValueChanged<AccessiblePropertyItem> onPropertySelected;
  final VoidCallback onAlertsTap;
  final VoidCallback? onAccountTap;
  final VoidCallback? onManageProperties;
  final PropertySubType? activeSubType;
  final String? userRoleLabel;
  final bool multiPropertyEnabled;

  const DashboardTopHeader({
    super.key,
    required this.activeProperty,
    required this.accessibleProperties,
    required this.permissions,
    required this.alertCount,
    required this.onPropertySelected,
    required this.onAlertsTap,
    this.onAccountTap,
    this.onManageProperties,
    this.activeSubType,
    this.userRoleLabel,
    this.multiPropertyEnabled = false,
  });

  void _openPropertySwitcher(BuildContext context) {
    if (accessibleProperties.isEmpty) return;
    HapticFeedback.selectionClick();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;
    final activeThumbType =
        activeSubType ?? PropertySubType.fromString(activeProperty?.propertyType);

    showIosG2BottomSheet<void>(
      context: context,
      heightFactor: 0.90,
      title: 'Switch Property',
      leading: Property3DThumb.forSubType(
        activeThumbType,
        size: 40,
        radius: 12,
        isSelected: true,
      ),
      builder: (sheetCtx) {
        final canManage =
            (permissions?.isOwner ?? false) && onManageProperties != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: ListView.separated(
                itemCount: accessibleProperties.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (_, index) {
                  final prop = accessibleProperties[index];
                  final isSelected =
                      activeProperty?.propertyId == prop.propertyId;
                  final subType = PropertySubType.fromString(prop.propertyType);
                  return IosG2Card(
                    cornerRadius: AppShapes.tileRadius,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    backgroundColor: isSelected
                        ? (isDark
                              ? AppColors.brandRoseSoftDark
                              : AppColors.brandRoseSoftLight)
                        : (isDark
                              ? AppColors.darkElevatedSurface
                              : AppColors.lightSecondarySurface),
                    borderColor: isSelected
                        ? AppColors.brandRose.withValues(alpha: 0.45)
                        : null,
                    onTap: () {
                      HapticFeedback.lightImpact();
                      Navigator.of(sheetCtx).pop();
                      if (!isSelected) {
                        onPropertySelected(prop);
                      }
                    },
                    child: Row(
                      children: [
                        Property3DThumb.forSubType(
                          subType,
                          size: 48,
                          radius: 12,
                          isSelected: isSelected,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                prop.propertyName.isNotEmpty
                                    ? prop.propertyName
                                    : 'Property #${prop.propertyId}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 15.5,
                                  fontWeight: FontWeight.w600,
                                  color: primaryText,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                [
                                  subType.displayLabel,
                                  if (prop.city?.isNotEmpty == true) prop.city!,
                                ].join(' · '),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            CupertinoIcons.checkmark_circle_fill,
                            color: AppColors.brandRose,
                            size: 20,
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            if (canManage) ...[
              const SizedBox(height: 14),
              IosG2Button(
                label: 'Manage Properties',
                variant: IosG2ButtonVariant.secondary,
                height: 46,
                leadingIcon: CupertinoIcons.slider_horizontal_3,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  onManageProperties?.call();
                },
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkSurface : Colors.white;
    final border = isDark
        ? AppColors.darkSeparator
        : const Color(0xFFE2E8F0);
    final primaryText = isDark
        ? AppColors.darkTextPrimary
        : AppColors.lightTextPrimary;
    final secondaryText = isDark
        ? AppColors.darkTextSecondary
        : AppColors.lightTextSecondary;

    final propertyLabel = (activeProperty?.propertyName.isNotEmpty ?? false)
        ? activeProperty!.propertyName
        : 'DormIn Workspace';
    final subType =
        activeSubType ?? PropertySubType.fromString(activeProperty?.propertyType);
    final roleText = (userRoleLabel?.trim().isNotEmpty ?? false)
        ? userRoleLabel!.trim()
        : ((permissions?.isOwner ?? true) ? 'Admin' : 'Staff');
    final canSwitch = multiPropertyEnabled && accessibleProperties.length > 1;

    return LayoutBuilder(
      builder: (context, constraints) {
        final hPad = constraints.maxWidth > 860
            ? (constraints.maxWidth - 828) / 2
            : 16.0;

        return Container(
          color: surface,
          padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 12),
          child: Row(
            children: [
              // Left identity block: Isometric Image + Property Name + Role.
              // On mobile (`onAccountTap != null`), tapping opens `/account`.
              // On desktop (`>= 840px`, `onAccountTap == null`), the persistent
              // sidebar already holds the Account card, so the header is static.
              Expanded(
                child: onAccountTap != null
                    ? GestureDetector(
                        key: const Key('dashboard_header_account_tap'),
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          HapticFeedback.lightImpact();
                          onAccountTap!.call();
                        },
                        child: Row(
                          children: [
                            Property3DThumb.forSubType(
                              subType,
                              size: 40,
                              radius: 12,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    propertyLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 15.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: -0.35,
                                      color: primaryText,
                                      height: 1.15,
                                    ),
                                  ),
                                  const SizedBox(height: 1.5),
                                  Text(
                                    roleText,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      )
                    : Row(
                        key: const Key('dashboard_header_static_identity'),
                        children: [
                          Property3DThumb.forSubType(
                            subType,
                            size: 40,
                            radius: 12,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  propertyLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.35,
                                    color: primaryText,
                                    height: 1.15,
                                  ),
                                ),
                                const SizedBox(height: 1.5),
                                Text(
                                  roleText,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w600,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),

              if (canSwitch) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _openPropertySwitcher(context),
                  child: Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          CupertinoIcons.arrow_2_squarepath,
                          size: 14,
                          color: secondaryText,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Switch',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: primaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(width: 8),

              // Single Notification Bell -> navigates directly to `/notifications`
              GestureDetector(
                key: const Key('dashboard_notifications_bell'),
                onTap: () {
                  HapticFeedback.lightImpact();
                  onAlertsTap();
                },
                child: Container(
                  height: 40,
                  padding: const EdgeInsets.symmetric(horizontal: 11),
                  decoration: BoxDecoration(
                    color: surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: border),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        CupertinoIcons.bell,
                        size: 17,
                        color: AppColors.brandRose,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        alertCount > 99 ? '99+' : '$alertCount',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: primaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
