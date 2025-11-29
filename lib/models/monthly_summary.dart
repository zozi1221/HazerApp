class MonthlySummary {
  const MonthlySummary({
    required this.employeeId,
    required this.employeeName,
    required this.year,
    required this.month,
    required this.totalTimeOffMinutesUsed,
    required this.totalDelayMinutes,
    required this.ninetyMinutesConsumed,
    required this.remainingTimeOffMinutes,
    required this.remainingNinetyMinutes,
    required this.totalOvertimeMinutes,
    required this.calculatedAt,
  });

  factory MonthlySummary.fromJson(Map<String, dynamic> json) {
    return MonthlySummary(
      employeeId: json['employeeId'] as int? ?? 0,
      employeeName: json['employeeName'] as String? ?? '',
      year: json['year'] as int? ?? 0,
      month: json['month'] as int? ?? 0,
      totalTimeOffMinutesUsed: json['totalTimeOffMinutesUsed'] as int? ?? 0,
      totalDelayMinutes: json['totalDelayMinutes'] as int? ?? 0,
      ninetyMinutesConsumed: json['ninetyMinutesConsumed'] as int? ?? 0,
      remainingTimeOffMinutes:
          json['remainingTimeOffMinutes'] as int? ?? 0,
      remainingNinetyMinutes:
          json['remainingNinetyMinutes'] as int? ?? 0,
      totalOvertimeMinutes: json['totalOvertimeMinutes'] as int? ?? 0,
      calculatedAt: json['calculatedAt'] as String? ?? '',
    );
  }

  final int employeeId;
  final String employeeName;
  final int year;
  final int month;
  final int totalTimeOffMinutesUsed;
  final int totalDelayMinutes;
  final int ninetyMinutesConsumed;
  final int remainingTimeOffMinutes;
  final int remainingNinetyMinutes;
  final int totalOvertimeMinutes;
  final String calculatedAt;
}

