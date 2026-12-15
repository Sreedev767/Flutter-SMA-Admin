import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

import '../../../../../core/adaptive/domain/entities/property_feature_config.dart';
import '../../../../../core/design/design.dart';
import '../../../../../core/design_system/design_system.dart' show Property3DThumb;
import '../../../../../core/security/permissions/user_permissions_model.dart';

/// Minimal Apple HIG Top Header for Priority Dashboard:
/// - Interactive Property Switcher pill opening `showDesignBottomSheet`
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
    final activeThumbType =
        activeSubType ?? PropertySubType.fromString(activeProperty?.propertyType);
    final canManage =
        (permissions?.isOwner ?? false) && onManageProperties != null;

    showDesignBottomSheet<void>(
      context: context,
      maxHeightFactor: 0.90,
      expandToMaxHeight: true,
      scrollable: false,
      title: 'Switch Property',
      leading: Property3DThumb.forSubType(
        activeThumbType,
        size: 40,
        radius: DesignRadii.chip,
        isSelected: true,
      ),
      bodyBuilder: (sheetCtx) {
        final c = sheetCtx.designColors;
        final t = sheetCtx.designText;
        return ListView.separated(
          itemCount: accessibleProperties.length,
          separatorBuilder: (_, _) => const SizedBox(height: DesignSpacing.s12),
          itemBuilder: (_, index) {
            final prop = accessibleProperties[index];
            final isSelected = activeProperty?.propertyId == prop.propertyId;
            final subType = PropertySubType.fromString(prop.propertyType);
            return AppCard(
              radius: DesignRadii.tile,
              padding: const EdgeInsets.symmetric(
                horizontal: DesignSpacing.s16,
                vertical: DesignSpacing.s12,
              ),
              backgroundColor:
                  isSelected ? c.brandContainer : c.surfaceSecondary,
              borderColor: isSelected ? c.brandBorder : c.divider,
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
                    radius: DesignRadii.chip,
                    isSelected: isSelected,
                  ),
                  const SizedBox(width: DesignSpacing.s12),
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
                          style: t.bodyStrong.copyWith(
                            fontSize: 15.5,
                            color: c.textPrimary,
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
                          style: t.caption.copyWith(color: c.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  if (isSelected)
                    Icon(
                      CupertinoIcons.checkmark_circle_fill,
                      color: c.brandPrimary,
                      size: 20,
                    ),
                ],
              ),
            );
          },
        );
      },
      footerBuilder: canManage
          ? (sheetCtx) => AppButton(
                label: 'Manage Properties',
                variant: AppButtonVariant.secondary,
                leadingIcon: CupertinoIcons.slider_horizontal_3,
                expand: true,
                onPressed: () {
                  Navigator.of(sheetCtx).pop();
                  onManageProperties?.call();
                },
              )
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.designColors;
    final t = context.designText;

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
            : DesignSpacing.s16;

        final identityRow = Row(
          children: [
            Property3DThumb.forSubType(
              subType,
              size: 40,
              radius: DesignRadii.chip,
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
                    style: t.bodyStrong.copyWith(
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.35,
                      color: c.textPrimary,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 1.5),
                  Text(
                    roleText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: t.caption.copyWith(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: c.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );

        return Container(
          color: c.surface,
          padding: EdgeInsets.fromLTRB(hPad, 10, hPad, 12),
          child: Row(
            children: [
              // Left identity block: Isometric Image + Property Name + Role.
              // On mobile (`onAccountTap != null`), tapping opens `/account`.
              // On desktop (`>= 840px`, `onAccountTap == null`), the persistent
              // sidebar already holds the Account card, so the header is static.
              Expanded(
                child: onAccountTap != null
                    ? Semantics(
                        button: true,
                        label: '$propertyLabel, $roleText. Open Account',
                        child: GestureDetector(
                          key: const Key('dashboard_header_account_tap'),
                          behavior: HitTestBehavior.opaque,
                          onTap: () {
                            HapticFeedback.lightImpact();
                            onAccountTap!.call();
                          },
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(
                              minHeight: DesignSpacing.minTouchTarget,
                            ),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: identityRow,
                            ),
                          ),
                        ),
                      )
                    : KeyedSubtree(
                        key: const Key('dashboard_header_static_identity'),
                        child: identityRow,
                      ),
              ),

              if (canSwitch) ...[
                const SizedBox(width: DesignSpacing.s8),
                Semantics(
                  button: true,
                  label: 'Switch Property',
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => _openPropertySwitcher(context),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: DesignSpacing.minTouchTarget,
                      ),
                      child: Center(
                        child: Container(
                          height: 38,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          decoration: BoxDecoration(
                            color: c.surface,
                            borderRadius: BorderRadius.circular(13),
                            border: Border.all(color: c.divider),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                CupertinoIcons.arrow_2_squarepath,
                                size: 14,
                                color: c.textSecondary,
                              ),
                              const SizedBox(width: DesignSpacing.s4),
                              Text(
                                'Switch',
                                style: t.caption.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: c.textPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(width: DesignSpacing.s8),

              // Single Notification Bell -> navigates directly to `/notifications`
              Semantics(
                button: true,
                label: 'Notifications ($alertCount)',
                child: GestureDetector(
                  key: const Key('dashboard_notifications_bell'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    onAlertsTap();
                  },
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: DesignSpacing.minTouchTarget,
                      minWidth: DesignSpacing.minTouchTarget,
                    ),
                    child: Center(
                      child: Container(
                        height: 40,
                        padding: const EdgeInsets.symmetric(horizontal: 11),
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: DesignRadii.tileBorderRadius,
                          border: Border.all(color: c.divider),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              CupertinoIcons.bell,
                              size: 17,
                              color: c.brandPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              alertCount > 99 ? '99+' : '$alertCount',
                              style: t.caption.copyWith(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ).tabular,
                            ),
                          ],
                        ),
                      ),
                    ),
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
