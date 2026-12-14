import 'package:flutter/material.dart';
import '../../../../core/design_system/components/states/app_states.dart';

/// Legacy ReportEmptyState adapter delegating to AppEmptyState.
class ReportEmptyState extends StatelessWidget {
  final VoidCallback? onRetry;

  const ReportEmptyState({
    super.key,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return AppEmptyState(
      title: 'No Data Found',
      description: 'There are no records matching your selected date range or search query.',
      icon: Icons.find_in_page_outlined,
      onActionTap: onRetry,
      actionLabel: 'Refresh',
    );
  }
}
