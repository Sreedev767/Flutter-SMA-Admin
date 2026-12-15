import 'package:flutter/cupertino.dart';

import '../../../../core/design/design.dart';

/// Canonical Empty State wrapper for Report screens.
class ReportEmptyState extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback? onRetry;

  const ReportEmptyState({
    super.key,
    this.title = 'No Data Found',
    this.message =
        'There are no records matching your selected date range or search query.',
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(
      icon: CupertinoIcons.doc_text_search,
      title: title,
      message: message,
      actionLabel: onRetry != null ? 'Refresh' : null,
      actionIcon: CupertinoIcons.refresh,
      onAction: onRetry,
    );
  }
}
