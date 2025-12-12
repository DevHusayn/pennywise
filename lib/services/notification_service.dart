import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:hive/hive.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;
import '../data/models/debt_model.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized) return;

    // Initialize timezone data
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );

    // Request permissions for Android 13+
    await _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    _initialized = true;
  }

  void _onNotificationTapped(NotificationResponse response) {
    // Handle notification tap - could navigate to specific debt
  }

  // ============ DEBT REMINDERS ============

  Future<void> scheduleDebtReminder(DebtModel debt) async {
    if (debt.isPaid) return;

    final dueDate = debt.dueDate;
    final now = DateTime.now();

    // Schedule notification 1 day before due date
    final oneDayBefore = dueDate.subtract(const Duration(days: 1));
    if (oneDayBefore.isAfter(now)) {
      await _scheduleNotification(
        id: debt.id.hashCode,
        title: debt.isOwedToMe
            ? 'Debt Collection Reminder'
            : 'Debt Payment Reminder',
        body: debt.isOwedToMe
            ? '${debt.personName} owes you ₦${debt.amount.toStringAsFixed(2)} tomorrow'
            : 'You owe ${debt.personName} ₦${debt.amount.toStringAsFixed(2)} tomorrow',
        scheduledDate: oneDayBefore,
      );
    }

    // Schedule notification on due date
    if (dueDate.isAfter(now)) {
      await _scheduleNotification(
        id: debt.id.hashCode + 1,
        title: debt.isOwedToMe
            ? 'Debt Collection Due Today'
            : 'Debt Payment Due Today',
        body: debt.isOwedToMe
            ? '${debt.personName} owes you ₦${debt.amount.toStringAsFixed(2)} today'
            : 'You owe ${debt.personName} ₦${debt.amount.toStringAsFixed(2)} today',
        scheduledDate: dueDate,
      );
    }

    // Schedule notification for overdue (1 day after due date)
    final oneDayAfter = dueDate.add(const Duration(days: 1));
    if (oneDayAfter.isAfter(now)) {
      await _scheduleNotification(
        id: debt.id.hashCode + 2,
        title: debt.isOwedToMe ? 'Debt Overdue' : 'Payment Overdue',
        body: debt.isOwedToMe
            ? '${debt.personName}\'s debt of ₦${debt.amount.toStringAsFixed(2)} is overdue'
            : 'Your payment of ₦${debt.amount.toStringAsFixed(2)} to ${debt.personName} is overdue',
        scheduledDate: oneDayAfter,
      );
    }
  }

  Future<void> _scheduleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
  }) async {
    final scheduledTz = tz.TZDateTime.from(scheduledDate, tz.local);

    await _notifications.zonedSchedule(
      id,
      title,
      body,
      scheduledTz,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'debt_reminders',
          'Debt Reminders',
          channelDescription: 'Notifications for debt payment reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  Future<void> cancelDebtReminder(String debtId) async {
    await _notifications.cancel(debtId.hashCode);
    await _notifications.cancel(debtId.hashCode + 1);
    await _notifications.cancel(debtId.hashCode + 2);
  }

  Future<void> scheduleAllDebtReminders(String userId) async {
    final box = Hive.box<DebtModel>('debts');
    final userDebts =
        box.values.where((d) => d.userId == userId && !d.isPaid).toList();

    for (final debt in userDebts) {
      await scheduleDebtReminder(debt);
    }
  }

  // ============ RECURRING TRANSACTION REMINDERS ============

  Future<void> showRecurringProcessedNotification(int count) async {
    await _notifications.show(
      999,
      'Recurring Transactions Processed',
      '$count recurring transaction${count > 1 ? 's' : ''} have been added',
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'recurring_transactions',
          'Recurring Transactions',
          channelDescription:
              'Notifications for processed recurring transactions',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }

  // ============ BUDGET ALERTS ============

  Future<void> showBudgetAlert(
      String category, double spent, double limit) async {
    final percentage = (spent / limit * 100).toInt();
    String title = 'Budget Alert';
    String body = '';

    if (percentage >= 100) {
      title = '🚨 Budget Exceeded!';
      body =
          'Your $category budget has been exceeded by ₦${(spent - limit).toStringAsFixed(2)}';
    } else if (percentage >= 90) {
      title = '⚠️ Budget Warning';
      body = 'You\'ve used $percentage% of your $category budget';
    } else if (percentage >= 80) {
      title = 'Budget Notice';
      body = 'You\'ve used $percentage% of your $category budget';
    }

    if (body.isNotEmpty) {
      await _notifications.show(
        category.hashCode,
        title,
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'budget_alerts',
            'Budget Alerts',
            channelDescription: 'Notifications for budget spending alerts',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    await _notifications.cancelAll();
  }
}
