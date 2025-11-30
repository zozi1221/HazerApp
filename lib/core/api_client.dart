import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../models/employee_balance.dart';
import '../models/login_response.dart';
import '../models/monthly_summary.dart';
import '../models/session.dart';
import '../models/time_off_response.dart';
import 'api_exception.dart';
import 'app_config.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<LoginResponse> login({
    required String username,
    required String password,
  }) async {
    final response = await _client.post(
      _uri('/auth/login'),
      headers: _headers(),
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = _parse(response);
    return LoginResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<AttendanceRecord> checkIn({
    required String token,
    required String workDate,
    required String checkInTime,
    required int timeOffMinutesUsed,
    String? notes,
  }) async {
    final response = await _client.post(
      _uri('/api/Attendance/check-in'),
      headers: _headers(token: token),
      body: jsonEncode({
        'workDate': workDate,
        'checkInTime': checkInTime,
        'timeOffMinutesUsed': timeOffMinutesUsed,
        'notes': notes,
      }),
    );

    final data = _parse(response);
    return AttendanceRecord.fromJson(data as Map<String, dynamic>);
  }

  Future<AttendanceRecord> checkOut({
    required String token,
    required String workDate,
    required String checkOutTime,
    String? notes,
  }) async {
    final response = await _client.post(
      _uri('/api/Attendance/check-out'),
      headers: _headers(token: token),
      body: jsonEncode({
        'workDate': workDate,
        'checkOutTime': checkOutTime,
        'notes': notes,
      }),
    );

    final data = _parse(response);
    return AttendanceRecord.fromJson(data as Map<String, dynamic>);
  }

  Future<TimeOffResponse> addTimeOff({
    required String token,
    required String timeOffDate,
    required int minutesUsed,
    required String reason,
  }) async {
    final response = await _client.post(
      _uri('/api/Attendance/time-off'),
      headers: _headers(token: token),
      body: jsonEncode({
        'timeOffDate': timeOffDate,
        'minutesUsed': minutesUsed,
        'reason': reason,
      }),
    );

    final data = _parse(response);
    return TimeOffResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<EmployeeBalance> getBalance(String token) async {
    final response = await _client.get(
      _uri('/api/Employees/me/balance'),
      headers: _headers(token: token),
    );

    final data = _parse(response);
    return EmployeeBalance.fromJson(data as Map<String, dynamic>);
  }

  Future<List<AttendanceRecord>> getAttendance({
    required String token,
    required int employeeId,
    required int year,
    required int month,
    bool includeLocked = false,
  }) async {
    final response = await _client.get(
      _uri(
        '/api/attendance/$employeeId/$year/$month',
        {'includeLocked': includeLocked.toString()},
      ),
      headers: _headers(token: token),
    );

    final data = _parse(response);
    if (data is List) {
      return data
          .map((item) =>
              AttendanceRecord.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw ApiException('Unexpected attendance response format');
  }

  Future<MonthlySummary> getSummary({
    required String token,
    required int employeeId,
    required int year,
    required int month,
  }) async {
    final response = await _client.get(
      _uri('/api/summary/$employeeId/$year/$month'),
      headers: _headers(token: token),
    );

    final data = _parse(response);
    return MonthlySummary.fromJson(data as Map<String, dynamic>);
  }

  Future<EmployeesResponse> getEmployees({
    required String token,
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    final response = await _client.get(
      _uri(
        '/api/Employees',
        {
          'pageNumber': pageNumber.toString(),
          'pageSize': pageSize.toString(),
        },
      ),
      headers: _headers(token: token),
    );

    final data = _parse(response);
    return EmployeesResponse.fromJson(data as Map<String, dynamic>);
  }

  Future<List<Session>> getSessions({
    required String token,
    required int days,
  }) async {
    final response = await _client.get(
      _uri('/auth/sessions', {'days': days.toString()}),
      headers: _headers(token: token),
    );

    final data = _parse(response);
    if (data is List) {
      return data
          .map((e) => Session.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw ApiException('Unexpected sessions response format');
  }

  Uri _uri(String path, [Map<String, String>? query]) {
    final uri = Uri.parse('${AppConfig.baseUrl}$path');
    if (query == null) {
      return uri;
    }
    return uri.replace(queryParameters: query);
  }

  Map<String, String> _headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  dynamic _parse(http.Response response) {
    final status = response.statusCode;
    if (status >= 200 && status < 300) {
      if (response.body.isEmpty) {
        return {};
      }
      return jsonDecode(response.body);
    }

    String message = 'Request failed ($status)';
    if (response.body.isNotEmpty) {
      try {
        final body = jsonDecode(response.body) as Map<String, dynamic>;
        message = body['message'] as String? ??
            body['error'] as String? ??
            message;
      } catch (_) {
        message = response.body;
      }
    }
    throw ApiException(message, statusCode: status);
  }
}

