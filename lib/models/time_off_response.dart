class TimeOffResponse {
  const TimeOffResponse({required this.success, required this.message});

  factory TimeOffResponse.fromJson(Map<String, dynamic> json) {
    return TimeOffResponse(
      success: json['success'] as bool? ?? false,
      message: json['message'] as String? ?? '',
    );
  }

  final bool success;
  final String message;
}

