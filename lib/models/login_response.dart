class LoginResponse {
  const LoginResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.expiresAt,
    required this.username,
    required this.role,
    this.employeeId,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String? ?? '',
      expiresAt: json['expiresAt'] as String? ?? '',
      username: json['username'] as String? ?? '',
      role: json['role'] as String? ?? '',
      employeeId: json['employeeId'] as int?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt,
      'username': username,
      'role': role,
      if (employeeId != null) 'employeeId': employeeId,
    };
  }

  final String accessToken;
  final String refreshToken;
  final String expiresAt;
  final String username;
  final String role;
  final int? employeeId;
}

