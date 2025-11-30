class Session {
  Session({
    required this.id,
    required this.employeeId,
    required this.employeeName,
    required this.loginTime,
    this.logoutTime,
    this.ipAddress,
    this.userAgent,
    required this.isActive,
  });

  factory Session.fromJson(Map<String, dynamic> json) => Session(
        id: json['id'] as int,
        employeeId: json['employeeId'] as int,
        employeeName: json['employeeName'] as String,
        loginTime: json['loginTime'] as String,
        logoutTime: json['logoutTime'] as String?,
        ipAddress: json['ipAddress'] as String?,
        userAgent: json['userAgent'] as String?,
        isActive: json['isActive'] as bool,
      );

  final int id;
  final int employeeId;
  final String employeeName;
  final String loginTime;
  final String? logoutTime;
  final String? ipAddress;
  final String? userAgent;
  final bool isActive;

  Map<String, dynamic> toJson() => {
        'id': id,
        'employeeId': employeeId,
        'employeeName': employeeName,
        'loginTime': loginTime,
        'logoutTime': logoutTime,
        'ipAddress': ipAddress,
        'userAgent': userAgent,
        'isActive': isActive,
      };
}

