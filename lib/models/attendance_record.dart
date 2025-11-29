class AttendanceRecord {
  const AttendanceRecord({
    required this.id,
    required this.workDate,
    required this.checkIn,
    required this.checkOut,
    required this.timeOffMinutesUsed,
    required this.delayMinutes,
    required this.overtimeMinutes,
    required this.ninetyMinutesDeducted,
    required this.isLocked,
    this.notes,
  });

  factory AttendanceRecord.fromJson(Map<String, dynamic> json) {
    return AttendanceRecord(
      id: json['id'] as int,
      workDate: json['workDate'] as String? ?? '',
      checkIn: json['checkIn'] as String? ?? '',
      checkOut: json['checkOut'] as String? ?? '',
      timeOffMinutesUsed: json['timeOffMinutesUsed'] as int? ?? 0,
      delayMinutes: json['delayMinutes'] as int? ?? 0,
      overtimeMinutes: json['overtimeMinutes'] as int? ?? 0,
      ninetyMinutesDeducted: json['ninetyMinutesDeducted'] as int? ?? 0,
      notes: json['notes'] as String?,
      isLocked: json['isLocked'] as bool? ?? false,
    );
  }

  final int id;
  final String workDate;
  final String checkIn;
  final String checkOut;
  final int timeOffMinutesUsed;
  final int delayMinutes;
  final int overtimeMinutes;
  final int ninetyMinutesDeducted;
  final bool isLocked;
  final String? notes;
}

