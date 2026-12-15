import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/adaptive/domain/entities/adaptive_enums.dart';
import '../../../../../core/design/design.dart';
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
    final c = context.designColors;
    final t = context.designText;

    final reports = _order
        .where((type) {
          if (type == ReportType.securityDepositReport) {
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
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: DesignSpacing.s16),
        child: Column(
          children: [
            for (var i = 0; i < reports.length; i++) ...[
              Semantics(
                button: true,
                label: reports[i].title,
                child: InkWell(
                  onTap: () => context.push(reports[i].route),
                  hoverColor: c.interactiveHover,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Row(
                      children: [
                        Icon(reports[i].icon, size: 22, color: c.textSecondary),
                        const SizedBox(width: DesignSpacing.s16),
                        Expanded(
                          child: Text(
                            reports[i].title,
                            style: t.bodyLarge.copyWith(
                              color: c.textPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          color: c.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (i < reports.length - 1) Divider(height: 1, color: c.divider),
            ],
          ],
        ),
      ),
    );
  }
}
