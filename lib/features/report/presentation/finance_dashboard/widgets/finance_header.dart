import 'package:flutter/material.dart';

import '../../../../../core/design/design.dart';
import '../../../domain/filters/report_filter.dart';
import '../../widgets/date_range_picker_bottom_sheet.dart';

class FinanceHeader extends StatelessWidget {
  final String propertyName;
  final ReportFilter filter;
  final void Function(DateTime? from, DateTime? to, DateRangePreset? preset)
  onDateRangeChanged;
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
    final c = context.designColors;
    final t = context.designText;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        DesignSpacing.s20,
        DesignSpacing.s12,
        DesignSpacing.s16,
        DesignSpacing.s12,
      ),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(bottom: BorderSide(color: c.divider)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Finance',
                    style: t.titleLarge.copyWith(color: c.textPrimary),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    propertyName.isNotEmpty
                        ? propertyName
                        : 'Property Financial Analytics',
                    style: t.caption.copyWith(color: c.textSecondary),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Filter icon button
              Semantics(
                button: true,
                label: 'Filter date range',
                child: IconButton(
                  key: const Key('finance_filter_button'),
                  tooltip: 'Filter date range',
                  constraints: const BoxConstraints(
                    minWidth: DesignSpacing.minTouchTarget,
                    minHeight: DesignSpacing.minTouchTarget,
                  ),
                  onPressed: () {
                    DateRangePickerBottomSheet.show(
                      context,
                      initialFilter: filter,
                      onConfirm: onDateRangeChanged,
                    );
                  },
                  icon: Icon(
                    Icons.filter_list_rounded,
                    color: c.textPrimary,
                    size: 22,
                  ),
                ),
              ),
              // Recent transactions icon button
              Semantics(
                button: true,
                label: 'Transaction history',
                child: IconButton(
                  key: const Key('finance_recent_transactions_button'),
                  tooltip: 'Transaction history',
                  constraints: const BoxConstraints(
                    minWidth: DesignSpacing.minTouchTarget,
                    minHeight: DesignSpacing.minTouchTarget,
                  ),
                  onPressed: onRecentTransactions,
                  icon: Icon(
                    Icons.history_rounded,
                    color: c.textPrimary,
                    size: 22,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
