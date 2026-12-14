import 'package:flutter/material.dart';
import '../../../../core/design_system/components/feedback/app_badge.dart';
import '../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../domain/entities/account_info.dart';

class WorkspaceCard extends StatelessWidget {
  final AccountInfo accountInfo;

  const WorkspaceCard({
    super.key,
    required this.accountInfo,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.semanticColors;

    final propertyName = accountInfo.propertyName.isNotEmpty
        ? accountInfo.propertyName
        : 'DormIn Workspace';
    final location = [
      accountInfo.address,
      accountInfo.city,
    ].where((s) => s.isNotEmpty).join(', ');

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.borderLg,
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.brandPrimary.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.business_rounded,
                  color: colors.brandPrimary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            propertyName,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: colors.textPrimary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const AppBadge(
                          label: 'Active',
                          variant: AppBadgeVariant.success,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location.isNotEmpty
                          ? location
                          : (accountInfo.propertyId > 0
                                ? 'Property ID: ${accountInfo.propertyId}'
                                : 'No active property selected'),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: colors.divider),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildMetricItem(context, 'Business Unit', 'DormIn'),
              _buildMetricItem(context, 'Subscription Plan', 'Premium Admin'),
              _buildMetricItem(context, 'Role', accountInfo.role.isNotEmpty ? accountInfo.role : 'Admin'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricItem(BuildContext context, String label, String value) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
            color: colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
