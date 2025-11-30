import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api_client.dart';
import '../core/api_exception.dart';
import '../models/attendance_record.dart';
import '../models/employee.dart';
import '../models/employee_balance.dart';
import '../models/login_response.dart';
import '../models/monthly_summary.dart';
import '../models/session.dart';
import '../models/time_off_response.dart';

class AppState extends ChangeNotifier {
  AppState(this._apiClient, this._prefs) {
    _restoreSession();
  }

  static const _kAccessToken = 'accessToken';
  static const _kRefreshToken = 'refreshToken';
  static const _kExpiresAt = 'expiresAt';
  static const _kUsername = 'username';
  static const _kRole = 'role';
  static const _kEmployeeId = 'employeeId';

  final ApiClient _apiClient;
  final SharedPreferences _prefs;

  LoginResponse? _session;
  bool _isBusy = false;
  String? _statusMessage;
  EmployeeBalance? _latestBalance;
  MonthlySummary? _latestSummary;
  List<AttendanceRecord> _attendanceRecords = const [];

  LoginResponse? get session => _session;
  bool get isAuthenticated => _session?.accessToken.isNotEmpty == true;
  bool get isBusy => _isBusy;
  String? get statusMessage => _statusMessage;
  EmployeeBalance? get latestBalance => _latestBalance;
  MonthlySummary? get latestSummary => _latestSummary;
  List<AttendanceRecord> get attendanceRecords => _attendanceRecords;
  int? get employeeId => _session?.employeeId ?? _prefs.getInt(_kEmployeeId);

  Future<String?> login(String username, String password) async {
    return _runGuarded(() async {
      final response =
          await _apiClient.login(username: username, password: password);
      _session = response;
      await _persistSession(response);
      _statusMessage = 'تم تسجيل الدخول بنجاح';
      notifyListeners();
    });
  }

  Future<void> logout() async {
    _session = null;
    _latestBalance = null;
    _latestSummary = null;
    _attendanceRecords = const [];
    await _prefs.remove(_kAccessToken);
    await _prefs.remove(_kRefreshToken);
    await _prefs.remove(_kExpiresAt);
    await _prefs.remove(_kUsername);
    await _prefs.remove(_kRole);
    notifyListeners();
  }

  Future<String?> setEmployeeId(int value) async {
    await _prefs.setInt(_kEmployeeId, value);
    _statusMessage = 'تم حفظ معرف الموظف';
    notifyListeners();
    return null;
  }

  Future<AttendanceRecord?> checkIn({
    required String workDate,
    required String checkInTime,
    required int timeOffMinutesUsed,
    String? notes,
  }) async {
    AttendanceRecord? record;
    final error = await _runGuarded(() async {
      record = await _apiClient.checkIn(
        token: _tokenOrThrow(),
        workDate: workDate,
        checkInTime: checkInTime,
        timeOffMinutesUsed: timeOffMinutesUsed,
        notes: notes,
      );
      _statusMessage =
          'تم تسجيل دخول ${record!.workDate} عند ${record!.checkIn}';
    });

    if (error != null) {
      throw ApiException(error);
    }
    return record;
  }

  Future<AttendanceRecord?> checkOut({
    required String workDate,
    required String checkOutTime,
    String? notes,
  }) async {
    AttendanceRecord? record;
    final error = await _runGuarded(() async {
      record = await _apiClient.checkOut(
        token: _tokenOrThrow(),
        workDate: workDate,
        checkOutTime: checkOutTime,
        notes: notes,
      );
      _statusMessage =
          'تم تسجيل خروج ${record!.workDate} عند ${record!.checkOut}';
    });

    if (error != null) {
      throw ApiException(error);
    }
    return record;
  }

  Future<TimeOffResponse?> addTimeOff({
    required String timeOffDate,
    required int minutesUsed,
    required String reason,
  }) async {
    TimeOffResponse? response;
    final error = await _runGuarded(() async {
      response = await _apiClient.addTimeOff(
        token: _tokenOrThrow(),
        timeOffDate: timeOffDate,
        minutesUsed: minutesUsed,
        reason: reason,
      );
      _statusMessage = response?.message;
    });

    if (error != null) {
      throw ApiException(error);
    }
    return response;
  }

  Future<EmployeeBalance?> fetchBalance() async {
    EmployeeBalance? balance;
    final error = await _runGuarded(() async {
      balance = await _apiClient.getBalance(_tokenOrThrow());
      _latestBalance = balance;
    });

    if (error != null) {
      throw ApiException(error);
    }
    return balance;
  }

  Future<List<AttendanceRecord>> fetchAttendance({
    required int year,
    required int month,
    bool includeLocked = false,
  }) async {
    List<AttendanceRecord> records = const [];
    final error = await _runGuarded(() async {
      final id = employeeId;
      if (id == null) {
        throw ApiException('يرجى تحديد معرف الموظف أولاً');
      }

      records = await _apiClient.getAttendance(
        token: _tokenOrThrow(),
        employeeId: id,
        year: year,
        month: month,
        includeLocked: includeLocked,
      );
      _attendanceRecords = records;
    });

    if (error != null) {
      throw ApiException(error);
    }
    return records;
  }

  Future<MonthlySummary?> fetchSummary({
    required int year,
    required int month,
  }) async {
    MonthlySummary? summary;
    final error = await _runGuarded(() async {
      final id = employeeId;
      if (id == null) {
        throw ApiException('يرجى تحديد معرف الموظف أولاً');
      }

      summary = await _apiClient.getSummary(
        token: _tokenOrThrow(),
        employeeId: id,
        year: year,
        month: month,
      );
      _latestSummary = summary;
    });

    if (error != null) {
      throw ApiException(error);
    }
    return summary;
  }

  Future<EmployeesResponse?> fetchEmployees({
    int pageNumber = 1,
    int pageSize = 20,
  }) async {
    EmployeesResponse? response;
    final error = await _runGuarded(() async {
      response = await _apiClient.getEmployees(
        token: _tokenOrThrow(),
        pageNumber: pageNumber,
        pageSize: pageSize,
      );
    });

    if (error != null) {
      throw ApiException(error);
    }
    return response;
  }

  Future<List<Session>> fetchSessions({required int days}) async {
    List<Session> sessions = [];
    final error = await _runGuarded(() async {
      sessions = await _apiClient.getSessions(
        token: _tokenOrThrow(),
        days: days,
      );
    });

    if (error != null) {
      throw ApiException(error);
    }
    return sessions;
  }

  Future<String?> _runGuarded(Future<void> Function() task) async {
    try {
      _setBusy(true);
      await task();
      return null;
    } on ApiException catch (error) {
      _statusMessage = error.message;
      return error.message;
    } catch (_) {
      const fallback = 'حدث خطأ غير متوقع، حاول مرة أخرى';
      _statusMessage = fallback;
      return fallback;
    } finally {
      _setBusy(false);
    }
  }

  void _setBusy(bool value) {
    if (_isBusy == value) {
      return;
    }
    _isBusy = value;
    notifyListeners();
  }

  String _tokenOrThrow() {
    final token = _session?.accessToken ?? _prefs.getString(_kAccessToken);
    if (token == null || token.isEmpty) {
      throw ApiException('انتهت جلسة الدخول، يرجى تسجيل الدخول مرة أخرى');
    }
    return token;
  }

  Future<void> _persistSession(LoginResponse response) async {
    await _prefs.setString(_kAccessToken, response.accessToken);
    await _prefs.setString(_kRefreshToken, response.refreshToken);
    await _prefs.setString(_kExpiresAt, response.expiresAt);
    await _prefs.setString(_kUsername, response.username);
    await _prefs.setString(_kRole, response.role);
    if (response.employeeId != null) {
      await _prefs.setInt(_kEmployeeId, response.employeeId!);
    }
  }

  void _restoreSession() {
    final token = _prefs.getString(_kAccessToken);
    if (token == null || token.isEmpty) {
      return;
    }
    _session = LoginResponse(
      accessToken: token,
      refreshToken: _prefs.getString(_kRefreshToken) ?? '',
      expiresAt: _prefs.getString(_kExpiresAt) ?? '',
      username: _prefs.getString(_kUsername) ?? '',
      role: _prefs.getString(_kRole) ?? '',
      employeeId: _prefs.getInt(_kEmployeeId),
    );
    notifyListeners();
  }
}

