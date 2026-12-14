import 'package:flutter/material.dart';
import '../../../../core/design_system/foundation/colors/semantic_colors.dart';
import '../../../../core/design_system/theme/app_theme_extension.dart';
import '../../domain/entities/cleaning_task.dart';

class CleaningTaskCard extends StatelessWidget {
  final CleaningTask task;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;

  const CleaningTaskCard({
    super.key,
    required this.task,
    this.onCancel,
    this.onComplete,
  });

  Color _getStatusColor(String status, SemanticColors colors) {
    switch (status.toLowerCase()) {
      case 'completed':
        return colors.brandPrimary;
      case 'cancelled':
        return colors.danger;
      case 'pending':
      default:
        return colors.warning;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.semanticColors;
    final statusColor = _getStatusColor(task.status, colors);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.roomNumber.isNotEmpty
                          ? task.roomNumber
                          : 'Room ${task.roomId}',
                      style: TextStyle(
                        color: colors.textPrimary,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (task.staffName.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        'Assigned to: ${task.staffName}',
                        style: TextStyle(
                          color: colors.textSecondary,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: statusColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      task.status,
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Assigned',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.assignedDate.isNotEmpty ? task.assignedDate : '--',
                      style: TextStyle(color: colors.textPrimary, fontSize: 13),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Completion',
                      style: TextStyle(
                        color: colors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      task.completedDate != null &&
                              task.completedDate!.isNotEmpty
                          ? task.completedDate!
                          : '--',
                      style: TextStyle(color: colors.textPrimary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(color: colors.border),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  'Remarks: ${task.remarks}',
                  style: TextStyle(color: colors.textSecondary, fontSize: 13),
                ),
              ),
              if (task.isPending)
                Row(
                  children: [
                    if (onCancel != null)
                      IconButton(
                        onPressed: onCancel,
                        icon: Icon(
                          Icons.cancel_outlined,
                          color: colors.danger,
                          size: 20,
                        ),
                        tooltip: 'Cancel Task',
                      ),
                    if (onComplete != null)
                      IconButton(
                        onPressed: onComplete,
                        icon: Icon(
                          Icons.check_circle_outline_rounded,
                          color: colors.brandPrimary,
                          size: 20,
                        ),
                        tooltip: 'Complete Task',
                      ),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
