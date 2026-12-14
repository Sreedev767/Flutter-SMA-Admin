import 'package:flutter/material.dart';
import '../../../../core/design_system/foundation/colors/semantic_colors.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';

class StaffStatSummary extends StatelessWidget {
  final String attendance;
  final String lastPay;
  final String tasksDone;

  const StaffStatSummary({
    super.key,
    this.attendance = '--',
    this.lastPay = '--',
    this.tasksDone = '--',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.border,
        ),
      ),
      child: Column(
        children: [
          _buildStatRow('Attendance', attendance, colors),
          const SizedBox(height: 12),
          _buildStatRow('Last Pay', lastPay, colors),
          const SizedBox(height: 12),
          _buildStatRow('Tasks Done', tasksDone, colors),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value, SemanticColors colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: colors.textPrimary,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
