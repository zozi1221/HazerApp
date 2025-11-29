class EmployeeBalance {
  const EmployeeBalance({
    required this.employeeId,
    required this.employeeName,
    required this.monthlyTimeOffBalance,
    required this.ninetyMinutesBalance,
    required this.year,
    required this.month,
    required this.totalTimeOffUsed,
    required this.remainingTimeOffMinutes,
  });

  factory EmployeeBalance.fromJson(Map<String, dynamic> json) {
    return EmployeeBalance(
      employeeId: json['employeeId'] as int? ?? 0,
      employeeName: json['employeeName'] as String? ?? '',
      monthlyTimeOffBalance: json['monthlyTimeOffBalance'] as int? ?? 0,
      ninetyMinutesBalance: json['ninetyMinutesBalance'] as int? ?? 0,
      year: json['year'] as int? ?? 0,
      month: json['month'] as int? ?? 0,
      totalTimeOffUsed: json['totalTimeOffUsed'] as int? ?? 0,
      remainingTimeOffMinutes:
          json['remainingTimeOffMinutes'] as int? ?? 0,
    );
  }

  final int employeeId;
  final String employeeName;
  final int monthlyTimeOffBalance;
  final int ninetyMinutesBalance;
  final int year;
  final int month;
  final int totalTimeOffUsed;
  final int remainingTimeOffMinutes;
}

