class CleaningTaskDto {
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

  CleaningTaskDto({
    required this.cleaningId,
    required this.staffId,
    required this.roomId,
    required this.roomNumber,
    required this.staffName,
    required this.assignedDate,
    this.completedDate,
    required this.status,
    required this.remarks,
    required this.propertyId,
  });

  factory CleaningTaskDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    return CleaningTaskDto(
      cleaningId: parseInt(json['cleaningId'] ?? json['CleaningId']),
      staffId: parseInt(json['staffId'] ?? json['StaffId'] ?? json['assignedStaffId']),
      roomId: parseInt(json['roomId'] ?? json['RoomId']),
      roomNumber: json['roomNumber']?.toString() ?? json['RoomNumber']?.toString() ?? '',
      staffName: json['staffName']?.toString() ?? json['StaffName']?.toString() ?? '',
      assignedDate: json['assignedDate']?.toString() ?? json['AssignedDate']?.toString() ?? '',
      completedDate: json['completedDate']?.toString() ?? json['CompletedDate']?.toString(),
      status: json['status']?.toString() ?? json['Status']?.toString() ?? 'Pending',
      remarks: json['remarks']?.toString() ?? json['Remarks']?.toString() ?? 'NA',
      propertyId: parseInt(json['propertyId'] ?? json['PropertyId'], 0),
    );
  }
}
