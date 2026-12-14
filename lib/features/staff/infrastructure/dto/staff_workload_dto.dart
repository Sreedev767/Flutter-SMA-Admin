class StaffWorkloadDto {
  final int? cleaningId;
  final int staffId;
  final String fullName;
  final String mobile;
  final int pendingTasks;

  StaffWorkloadDto({
    this.cleaningId,
    required this.staffId,
    required this.fullName,
    required this.mobile,
    required this.pendingTasks,
  });

  factory StaffWorkloadDto.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic val, [int fallback = 0]) {
      if (val == null) return fallback;
      if (val is int) return val;
      if (val is String) return int.tryParse(val) ?? fallback;
      return fallback;
    }

    int? parseNullableInt(dynamic val) {
      if (val == null) return null;
      if (val is int) return val;
      if (val is String) return int.tryParse(val);
      return null;
    }

    return StaffWorkloadDto(
      cleaningId: parseNullableInt(json['CleaningId'] ?? json['cleaningId']),
      staffId: parseInt(json['StaffId'] ?? json['staffId']),
      fullName: json['FullName']?.toString() ?? json['fullName']?.toString() ?? '',
      mobile: json['Mobile']?.toString() ?? json['mobile']?.toString() ?? '',
      pendingTasks: parseInt(json['PendingTasks'] ?? json['pendingTasks']),
    );
  }
}
