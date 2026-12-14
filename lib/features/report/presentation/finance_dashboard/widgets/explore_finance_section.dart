import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/design_system/foundation/radius/radius_tokens.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../domain/entities/report_registry.dart';
import 'finance_section.dart';

/// Compact list of entry points into the existing detailed finance reports.
/// Shows Revenue Summary, Expense Report, Outstanding Advance, and (Hostel only) Security Deposit.
/// Payment Logs is intentionally removed here and accessed via Recent Transactions in the header.
class ExploreFinanceSection extends StatelessWidget {
  final RoleType role;
  final bool isHostel;

  const ExploreFinanceSection({
    super.key,
    required this.role,
    this.isHostel = false,
  });

  static const _order = [
    ReportType.revenueSummary,
    ReportType.expenseReport,
    ReportType.outstandingAdvance,
    ReportType.securityDepositReport,
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    final reports = _order
        .where((t) {
          if (t == ReportType.securityDepositReport) {
            return isHostel;
          }
          return true;
        })
        .map(ReportRegistry.getByType)
        .where((r) => r.isVisibleFor(role))
        .toList();

    if (reports.isEmpty) return const SizedBox.shrink();

    return FinanceSection(
      title: 'Detailed Reports',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.borderLg,
          border: Border.all(color: colors.border.withValues(alpha: 0.6)),
        ),
        child: Column(
          children: [
            for (var i = 0; i < reports.length; i++) ...[
              InkWell(
                onTap: () => context.push(reports[i].route),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    children: [
                      Icon(reports[i].icon, size: 22, color: colors.textSecondary),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Text(
                          reports[i].title,
                          style: textTheme.bodyLarge?.copyWith(
                            color: colors.textPrimary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: colors.textSecondary),
                    ],
                  ),
                ),
              ),
              if (i < reports.length - 1)
                Divider(height: 1, color: colors.border.withValues(alpha: 0.5)),
            ],
          ],
        ),
      ),
    );
  }
}
