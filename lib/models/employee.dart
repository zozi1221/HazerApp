class Employee {
  Employee({
    required this.id,
    required this.fullName,
    required this.username,
    required this.jobTitle,
    this.isActive,
    this.role,
    this.monthlyTimeOffBalance,
    this.ninetyMinutesBalance,
  });

  final int id;
  final String fullName;
  final String username;
  final String jobTitle;
  final bool? isActive;
  final String? role;
  final int? monthlyTimeOffBalance;
  final int? ninetyMinutesBalance;

  factory Employee.fromJson(Map<String, dynamic> json) {
    return Employee(
      id: json['id'] as int,
      fullName: json['fullName'] as String,
      username: json['username'] as String,
      jobTitle: json['jobTitle'] as String,
      isActive: json['isActive'] as bool?,
      role: json['role'] as String?,
      monthlyTimeOffBalance: json['monthlyTimeOffBalance'] as int?,
      ninetyMinutesBalance: json['ninetyMinutesBalance'] as int?,
    );
  }
}

class EmployeesResponse {
  EmployeesResponse({
    required this.items,
    required this.pageNumber,
    required this.pageSize,
    required this.totalCount,
    required this.totalPages,
  });

  final List<Employee> items;
  final int pageNumber;
  final int pageSize;
  final int totalCount;
  final int totalPages;

  factory EmployeesResponse.fromJson(Map<String, dynamic> json) {
    return EmployeesResponse(
      items: (json['items'] as List<dynamic>)
          .map((item) => Employee.fromJson(item as Map<String, dynamic>))
          .toList(),
      pageNumber: json['pageNumber'] as int,
      pageSize: json['pageSize'] as int,
      totalCount: json['totalCount'] as int,
      totalPages: json['totalPages'] as int,
    );
  }
}

