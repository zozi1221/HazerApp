import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../app/app_state.dart';
import '../core/api_exception.dart';
import '../models/employee_balance.dart';
import '../models/session.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _workDateCtrl = TextEditingController();
  final _checkInTimeCtrl = TextEditingController();
  final _timeOffMinutesCtrl = TextEditingController(text: '0');
  final _notesCtrl = TextEditingController();

  final _checkOutDateCtrl = TextEditingController();
  final _checkOutTimeCtrl = TextEditingController();
  final _checkOutNotesCtrl = TextEditingController();

  final _timeOffDateCtrl = TextEditingController();
  final _timeOffMinutesUsedCtrl = TextEditingController(text: '0');
  final _timeOffReasonCtrl = TextEditingController();

  final _dateFormatter = DateFormat('yyyy-MM-dd');
  final _timeFormatter = DateFormat('HH:mm');

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _workDateCtrl.text = _dateFormatter.format(now);
    _checkInTimeCtrl.text = _timeFormatter.format(now);
    _checkOutDateCtrl.text = _dateFormatter.format(now);
    _checkOutTimeCtrl.text = '14:00';
    _timeOffDateCtrl.text = _dateFormatter.format(now);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<AppState>().fetchBalance();
    });
  }

  @override
  void dispose() {
    _workDateCtrl.dispose();
    _checkInTimeCtrl.dispose();
    _timeOffMinutesCtrl.dispose();
    _notesCtrl.dispose();
    _checkOutDateCtrl.dispose();
    _checkOutTimeCtrl.dispose();
    _checkOutNotesCtrl.dispose();
    _timeOffDateCtrl.dispose();
    _timeOffMinutesUsedCtrl.dispose();
    _timeOffReasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: appState.isBusy
                ? null
                : () => _showProfileDialog(context, appState),
            icon: const Icon(Icons.person),
            tooltip: 'الملف الشخصي',
          ),
          IconButton(
            onPressed: appState.isBusy
                ? null
                : () => _showSessionsDialog(context, appState),
            icon: const Icon(Icons.calendar_today),
            tooltip: 'عرض الأيام التي أخذ بها زمنية',
          ),
          IconButton(
            onPressed: appState.isBusy ? null : () => appState.logout(),
            icon: const Icon(Icons.logout),
            tooltip: 'تسجيل الخروج',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          if (!appState.isAuthenticated) {
            return;
          }
          await appState.fetchBalance();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildBalanceCard(appState),
              const SizedBox(height: 16),
              _buildCheckInCard(appState),
              const SizedBox(height: 16),
              _buildTimeOffCard(appState),
              const SizedBox(height: 16),
              _buildCheckOutCard(appState),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBalanceCard(AppState appState) {
    final balance = appState.latestBalance;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (balance == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24.0),
                  child: CircularProgressIndicator(),
                ),
              )
            else
              _BalanceDetails(balance: balance),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckInCard(AppState appState) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: appState.isBusy ? null : () => _showCheckInDialog(context, appState),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF116EE3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.login,
                  color: Color(0xFF116EE3),
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'وقت الدخول',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'اضغط لتسجيل دخول الدوام',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 20,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeOffCard(AppState appState) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: appState.isBusy ? null : () => _showTimeOffDialog(context, appState),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.access_time,
                  color: Colors.amber,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'طلب زمنية',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'اضغط لإضافة زمنية',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 20,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCheckOutCard(AppState appState) {
    return Card(
      color: Colors.white,
      child: InkWell(
        onTap: appState.isBusy ? null : () => _showCheckOutDialog(context, appState),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.logout,
                  color: Colors.red,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'وقت الخروج',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'اضغط لتسجيل خروج الدوام',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios,
                size: 20,
                color: Colors.black54,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showCheckInDialog(BuildContext context, AppState appState) async {
    // إعادة تعيين الحقول للقيم الحالية
    final now = DateTime.now();
    _workDateCtrl.text = _dateFormatter.format(now);
    _checkInTimeCtrl.text = _timeFormatter.format(now);
    _timeOffMinutesCtrl.text = '0';
    _notesCtrl.clear();

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل دخول الدوام'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _workDateCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'تاريخ العمل',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => _pickDateInDialog(_workDateCtrl, dialogContext),
                          icon: const Icon(Icons.calendar_month),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _checkInTimeCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'وقت الدخول',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => _pickTimeInDialog(_checkInTimeCtrl, dialogContext),
                          icon: const Icon(Icons.access_time),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _timeOffMinutesCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الزمنية المستخدمة (دقائق)',
                  border: OutlineInputBorder(),
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: appState.isBusy
                ? null
                : () => _handleCheckInFromDialog(dialogContext, appState),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF116EE3),
              foregroundColor: Colors.white,
            ),
            child: appState.isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('تسجيل الدخول'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDateInDialog(
      TextEditingController controller, BuildContext dialogContext) async {
    final initialDate = _dateFormatter.parse(controller.text);
    final date = await showDatePicker(
      context: dialogContext,
      firstDate: DateTime(DateTime.now().year - 1),
      lastDate: DateTime(DateTime.now().year + 1),
      initialDate: initialDate,
    );
    if (date != null) {
      controller.text = _dateFormatter.format(date);
    }
  }

  Future<void> _pickTimeInDialog(
      TextEditingController controller, BuildContext dialogContext) async {
    final parts = controller.text.split(':');
    final initialTime = TimeOfDay(
      hour: int.tryParse(parts.first) ?? 7,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
    final time = await showTimePicker(
      context: dialogContext,
      initialTime: initialTime,
    );
    if (time != null) {
      controller.text =
          '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _handleCheckInFromDialog(
      BuildContext dialogContext, AppState appState) async {
    final minutes = int.tryParse(_timeOffMinutesCtrl.text) ?? 0;
    try {
      final record = await appState.checkIn(
        workDate: _workDateCtrl.text,
        checkInTime: _checkInTimeCtrl.text,
        timeOffMinutesUsed: minutes,
        notes: _notesCtrl.text.isEmpty ? null : _notesCtrl.text,
      );
      if (record != null) {
        if (!dialogContext.mounted) return;
        Navigator.of(dialogContext).pop();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تسجيل الدخول بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        // تحديث الرصيد بعد تسجيل الدخول
        await appState.fetchBalance();
      }
    } on ApiException catch (error) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }


  Future<void> _showProfileDialog(
      BuildContext context, AppState appState) async {
    if (!mounted) return;
    final messenger = ScaffoldMessenger.of(context);

    try {
      final response = await appState.fetchEmployees();
      if (!mounted || response == null || response.items.isEmpty) {
        if (mounted) {
          messenger.showSnackBar(
            const SnackBar(content: Text('لم يتم العثور على معلومات الموظف')),
          );
        }
        return;
      }

      // نأخذ أول موظف من القائمة (يمكن تعديله لاحقاً)
      final employee = response.items.first;

      if (!mounted) return;

      if (!context.mounted) return;
      await showDialog(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('الملف الشخصي'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileInfoRow(label: 'الاسم الكامل', value: employee.fullName),
              const SizedBox(height: 12),
              _ProfileInfoRow(label: 'اسم المستخدم', value: employee.username),
              const SizedBox(height: 12),
              _ProfileInfoRow(label: 'المسمى الوظيفي', value: employee.jobTitle),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text(error.message)),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(content: Text('حدث خطأ: $e')),
      );
    }
  }

  Future<void> _showCheckOutDialog(BuildContext context, AppState appState) async {
    // إعادة تعيين الحقول للقيم الحالية
    final now = DateTime.now();
    _checkOutDateCtrl.text = _dateFormatter.format(now);
    _checkOutTimeCtrl.text = _timeFormatter.format(now);
    _checkOutNotesCtrl.clear();

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل خروج الدوام'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _checkOutDateCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'تاريخ العمل',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => _pickDateInDialog(_checkOutDateCtrl, dialogContext),
                          icon: const Icon(Icons.calendar_month),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _checkOutTimeCtrl,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: 'وقت الخروج',
                        border: const OutlineInputBorder(),
                        suffixIcon: IconButton(
                          onPressed: () => _pickTimeInDialog(_checkOutTimeCtrl, dialogContext),
                          icon: const Icon(Icons.access_time),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _checkOutNotesCtrl,
                decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: appState.isBusy
                ? null
                : () => _handleCheckOutFromDialog(dialogContext, appState),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: appState.isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCheckOutFromDialog(
      BuildContext dialogContext, AppState appState) async {
    try {
      final record = await appState.checkOut(
        workDate: _checkOutDateCtrl.text,
        checkOutTime: _checkOutTimeCtrl.text,
        notes: _checkOutNotesCtrl.text.isEmpty ? null : _checkOutNotesCtrl.text,
      );
      if (record != null) {
        if (!dialogContext.mounted) return;
        Navigator.of(dialogContext).pop();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم تسجيل الخروج بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        // تحديث الرصيد بعد تسجيل الخروج
        await appState.fetchBalance();
      }
    } on ApiException catch (error) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showTimeOffDialog(BuildContext context, AppState appState) async {
    // إعادة تعيين الحقول للقيم الحالية
    final now = DateTime.now();
    _timeOffDateCtrl.text = _dateFormatter.format(now);
    _timeOffMinutesUsedCtrl.text = '0';
    _timeOffReasonCtrl.clear();

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('طلب زمنية'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _timeOffDateCtrl,
                readOnly: true,
                decoration: InputDecoration(
                  labelText: 'تاريخ الزمنية',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    onPressed: () => _pickDateInDialog(_timeOffDateCtrl, dialogContext),
                    icon: const Icon(Icons.calendar_month),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _timeOffMinutesUsedCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'الدقائق المستخدمة',
                  border: OutlineInputBorder(),
                  hintText: '0',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _timeOffReasonCtrl,
                decoration: const InputDecoration(
                  labelText: 'السبب',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: appState.isBusy
                ? null
                : () => _handleTimeOffFromDialog(dialogContext, appState),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amber,
              foregroundColor: Colors.white,
            ),
            child: appState.isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('إضافة زمنية'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleTimeOffFromDialog(
      BuildContext dialogContext, AppState appState) async {
    final minutes = int.tryParse(_timeOffMinutesUsedCtrl.text) ?? 0;
    if (_timeOffReasonCtrl.text.isEmpty) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        const SnackBar(
          content: Text('يرجى إدخال سبب الزمنية'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    try {
      final response = await appState.addTimeOff(
        timeOffDate: _timeOffDateCtrl.text,
        minutesUsed: minutes,
        reason: _timeOffReasonCtrl.text,
      );
      if (response != null) {
        if (!dialogContext.mounted) return;
        Navigator.of(dialogContext).pop();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم إضافة الزمنية بنجاح'),
            backgroundColor: Colors.green,
          ),
        );
        // تحديث الرصيد بعد إضافة الزمنية
        await appState.fetchBalance();
      }
    } on ApiException catch (error) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _showSessionsDialog(BuildContext context, AppState appState) async {
    final daysController = TextEditingController(text: '30');

    if (!context.mounted) return;
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('عرض الأيام التي أخذ بها زمنية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('ادخل اليوم'),
            const SizedBox(height: 12),
            TextField(
              controller: daysController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'عدد الأيام',
                border: OutlineInputBorder(),
                hintText: '30',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: appState.isBusy
                ? null
                : () => _handleFetchSessions(dialogContext, appState, daysController),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
            ),
            child: appState.isBusy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('عرض'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleFetchSessions(
      BuildContext dialogContext, AppState appState, TextEditingController daysController) async {
    final days = int.tryParse(daysController.text) ?? 30;
    try {
      final sessions = await appState.fetchSessions(days: days);
      if (!dialogContext.mounted) return;
      Navigator.of(dialogContext).pop();

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (resultContext) => AlertDialog(
          title: Text('الجلسات (آخر $days يوم)'),
          content: SizedBox(
            width: double.maxFinite,
            height: 400,
            child: sessions.isEmpty
                ? const Center(child: Text('لا توجد جلسات'))
                : ListView.builder(
                    shrinkWrap: true,
                    itemCount: sessions.length,
                    itemBuilder: (context, index) {
                      final session = sessions[index];
                      return _SessionCard(session: session);
                    },
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(resultContext).pop(),
              child: const Text('إغلاق'),
            ),
          ],
        ),
      );
    } on ApiException catch (error) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text(error.message),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      if (!dialogContext.mounted) return;
      ScaffoldMessenger.of(dialogContext).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({required this.session});

  final Session session;

  String _formatDateTime(String? dateTime) {
    if (dateTime == null || dateTime.isEmpty) return 'غير متوفر';
    try {
      final dt = DateTime.parse(dateTime);
      final dateFormat = DateFormat('yyyy-MM-dd HH:mm', 'ar');
      return dateFormat.format(dt);
    } catch (e) {
      return dateTime;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SessionInfoRow(
              label: 'وقت الدخول:',
              value: _formatDateTime(session.loginTime),
            ),
            if (session.logoutTime != null) ...[
              const SizedBox(height: 8),
              _SessionInfoRow(
                label: 'وقت الخروج:',
                value: _formatDateTime(session.logoutTime),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionInfoRow extends StatelessWidget {
  const _SessionInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black54,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  const _ProfileInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 100,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class _BalanceDetails extends StatelessWidget {
  const _BalanceDetails({required this.balance});

  final EmployeeBalance balance;

  static const _bgTop = Color(0xFF849be9);
  static const _bgMiddle = Color(0xFF5665ce);
  static const _bgBottom = Color(0xFF2e33b1);

  @override
  Widget build(BuildContext context) {
    final totalMinutes =
        balance.monthlyTimeOffBalance + balance.ninetyMinutesBalance;
    final totalHours = totalMinutes ~/ 60;
    final totalRemainingMinutes = totalMinutes % 60;

    String minuteText(int value) => value.toString().padLeft(2, '0');

    return Container(
      width: double.infinity,
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [_bgTop, _bgMiddle, _bgBottom],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -30,
            top: -20,
            child: Container(
              width: 130,
              height: 130,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.25),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: 16,
            top: 16,
            child: CircleAvatar(
              radius: 26,
              backgroundColor: Colors.pinkAccent.shade100,
              child: const Icon(Icons.person, color: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 110,
                  height: 110,
                  decoration: const BoxDecoration(
                    color: _bgBottom,
                    shape: BoxShape.circle,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '$totalHours:${minuteText(totalRemainingMinutes)}',
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'ساعات',
                        style: Theme.of(context)
                            .textTheme
                            .titleMedium
                            ?.copyWith(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'الرصيد الكلي',
                        style: Theme.of(context)
                            .textTheme
                            .headlineSmall
                            ?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      const SizedBox(height: 12),
                      _BalanceValueRow(
                        label: 'رصيد الزمنيات',
                        value: '${balance.monthlyTimeOffBalance} دقيقة',
                      ),
                      _BalanceValueRow(
                        label: 'رصيد الـ90 دقيقة',
                        value: '${balance.ninetyMinutesBalance} دقيقة',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceValueRow extends StatelessWidget {
  const _BalanceValueRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.white70),
          ),
          Text(
            value,
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}

