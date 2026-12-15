import 'package:flutter/material.dart';

import '../../../../core/design/design.dart';

/// Canonical Error State wrapper for Report screens.
class ReportErrorState extends StatelessWidget {
  final String errorMessage;
  final VoidCallback? onRetry;

  const ReportErrorState({
    super.key,
    required this.errorMessage,
    this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return ErrorState(
      title: 'Could not load report',
      message: errorMessage,
      retryLabel: 'Try Again',
      onRetry: onRetry,
    );
  }
}
