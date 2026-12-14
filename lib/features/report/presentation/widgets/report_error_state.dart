import 'package:flutter/material.dart';
import '../../../../core/design_system/components/states/app_states.dart';

/// Legacy ReportErrorState adapter delegating to AppErrorState.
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
    return AppErrorState(
      errorMessage: errorMessage,
      onRetry: onRetry,
    );
  }
}
