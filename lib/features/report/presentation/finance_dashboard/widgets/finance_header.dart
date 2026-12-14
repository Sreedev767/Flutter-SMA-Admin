import 'package:flutter/material.dart';
import '../../../../../core/design_system/theme/app_theme_extension.dart';
import '../../../domain/filters/report_filter.dart';
import '../../widgets/date_range_picker_bottom_sheet.dart';

class FinanceHeader extends StatelessWidget {
  final String propertyName;
  final ReportFilter filter;
  final void Function(DateTime? from, DateTime? to, DateRangePreset? preset) onDateRangeChanged;
  final VoidCallback onRecentTransactions;

  const FinanceHeader({
    super.key,
    required this.propertyName,
    required this.filter,
    required this.onDateRangeChanged,
    required this.onRecentTransactions,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 16, 14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.border.withValues(alpha: 0.6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Finance',
                  style: textTheme.headlineMedium?.copyWith(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.bold,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  propertyName.isNotEmpty ? propertyName : 'Property Financial Analytics',
                  style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Filter icon button
              IconButton(
                key: const Key('finance_filter_button'),
                tooltip: 'Filter date range',
                onPressed: () {
                  DateRangePickerBottomSheet.show(
                    context,
                    initialFilter: filter,
                    onConfirm: onDateRangeChanged,
                  );
                },
                icon: Icon(Icons.filter_list_rounded, color: colors.textPrimary, size: 22),
              ),
              // Recent transactions icon button
              IconButton(
                key: const Key('finance_recent_transactions_button'),
                tooltip: 'Transaction history',
                onPressed: onRecentTransactions,
                icon: Icon(Icons.history_rounded, color: colors.textPrimary, size: 22),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
