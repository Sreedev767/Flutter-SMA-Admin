import 'package:flutter/material.dart';
import '../../../../../core/theme/dashboard_design_tokens.dart';
import '../../../../../core/theme/dashboard_theme_extension.dart';
import '../../../domain/entities/attendance_info.dart';

class AttendanceCard extends StatelessWidget {
  final AttendanceInfo attendance;
  final VoidCallback? onMarkAttendance;

  const AttendanceCard({
    super.key,
    required this.attendance,
    this.onMarkAttendance,
  });

  @override
  Widget build(BuildContext context) {
    final theme = context.dashboardTheme;
    final bool isCheckedIn = attendance.status == AttendanceStatus.checkedIn;
    final bool isCompleted = attendance.status == AttendanceStatus.completed;

    final String buttonLabel = isCompleted
        ? 'Completed'
        : (isCheckedIn ? 'Check Out' : 'Check In');

    final Color statusColor = isCompleted
        ? const Color(0xFF10B981)
        : (isCheckedIn ? const Color(0xFFFF9800) : theme.accentRed);

    return Container(
      height: 76,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x44FFFFFF), Color(0x22FFFFFF)],
        ),
        border: Border.all(
          color: theme.glassBorder,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          // Shift Icon Container
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: DashboardColors.kpiIconBg,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 8,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: const Icon(
              Icons.fingerprint_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Shift & Status Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    Text(
                      attendance.shiftName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'SF Pro',
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: statusColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: statusColor, width: 0.8),
                      ),
                      child: Text(
                        isCompleted
                            ? 'Completed'
                            : (isCheckedIn ? 'Checked In' : 'Not Checked'),
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  attendance.shiftTimeRange,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          // Mark Attendance Action Button
          ElevatedButton(
            onPressed: isCompleted ? null : onMarkAttendance,
            style: ElevatedButton.styleFrom(
              backgroundColor: isCompleted
                  ? Colors.white.withValues(alpha: 0.12)
                  : (isCheckedIn ? const Color(0xFFEF4444) : const Color(0xFF10B981)),
              foregroundColor: Colors.white,
              disabledForegroundColor: Colors.white70,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: isCompleted ? 0 : 4,
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
