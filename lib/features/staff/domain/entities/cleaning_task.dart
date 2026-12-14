import 'package:equatable/equatable.dart';

class CleaningTask extends Equatable {
  final int cleaningId;
  final int staffId;
  final int roomId;
  final String roomNumber;
  final String staffName;
  final String assignedDate;
  final String? completedDate;
  final String status;
  final String remarks;
  final int propertyId;

  const CleaningTask({
    required this.cleaningId,
    required this.staffId,
    required this.roomId,
    this.roomNumber = '',
    this.staffName = '',
    this.assignedDate = '',
    this.completedDate,
    this.status = 'Pending',
    this.remarks = 'NA',
    this.propertyId = 0,
  });

  bool get isPending => status.toLowerCase() == 'pending';
  bool get isCompleted => status.toLowerCase() == 'completed';
  bool get isCancelled => status.toLowerCase() == 'cancelled';

  DateTime? get parsedAssignedDate => tryParseTaskDate(assignedDate);

  DateTime? get parsedCompletedDate =>
      completedDate == null ? null : tryParseTaskDate(completedDate!);

  /// Parses backend cleaning task dates such as `"2026/05/30 03:38 PM"`
  /// (`yyyy/MM/dd hh:mm a`) as well as standard ISO-8601 strings.
  static DateTime? tryParseTaskDate(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;

    final iso = DateTime.tryParse(trimmed);
    if (iso != null) return iso;

    final normalized = trimmed.replaceAll('/', '-');
    final isoNormalized = DateTime.tryParse(normalized);
    if (isoNormalized != null) return isoNormalized;

    // Match "YYYY-MM-DD hh:mm AM/PM"
    final regex = RegExp(
      r'^(\d{4})-(\d{1,2})-(\d{1,2})(?:\s+(\d{1,2}):(\d{2})(?:\s*(AM|PM|am|pm))?)?$',
    );
    final match = regex.firstMatch(normalized);
    if (match == null) return null;

    final year = int.tryParse(match.group(1) ?? '');
    final month = int.tryParse(match.group(2) ?? '');
    final day = int.tryParse(match.group(3) ?? '');
    if (year == null || month == null || day == null) return null;

    int hour = int.tryParse(match.group(4) ?? '0') ?? 0;
    final minute = int.tryParse(match.group(5) ?? '0') ?? 0;
    final meridiem = match.group(6)?.toUpperCase();

    if (meridiem == 'PM' && hour < 12) {
      hour += 12;
    } else if (meridiem == 'AM' && hour == 12) {
      hour = 0;
    }

    return DateTime(year, month, day, hour, minute);
  }

  @override
  List<Object?> get props => [
    cleaningId,
    staffId,
    roomId,
    roomNumber,
    staffName,
    assignedDate,
    completedDate,
    status,
    remarks,
    propertyId,
  ];
}
