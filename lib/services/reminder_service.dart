
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Daily attendance reminders for Pacemaker Hub volunteers.
class ReminderService {
  ReminderService._();

  static final ReminderService instance = ReminderService._();

  // Daily reminder times: Nairobi time.
  static const int checkInHour = 8;
  static const int checkInMinute = 0;
  static const int checkOutHour = 17;
  static const int checkOutMinute = 0;

  static const bool weekdaysOnly = false;

  static const int _checkInId = 1000;
  static const int _checkOutId = 2000;
  static const int _testId = 3000;

  final FlutterLocalNotificationsPlugin _plugin =
  FlutterLocalNotificationsPlugin();

  final NotificationDetails _details = NotificationDetails(
    android: const AndroidNotificationDetails(
      'attendance_reminders',
      'Attendance reminders',
      channelDescription: 'Daily check-in and check-out reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  bool _initialised = false;

  Future<void> _init() async {
    if (_initialised) return;

    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Africa/Nairobi'));

    await _plugin.initialize(
      settings: InitializationSettings(
        android: const AndroidInitializationSettings(
          '@mipmap/ic_launcher',
        ),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
    );

    _initialised = true;
  }

  Future<void> _askPermission() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await _plugin
        .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
  }

  /// Schedules the daily reminders and a temporary test notification.
  Future<void> scheduleDailyReminders() async {
    if (kIsWeb) return;

    await _init();
    await _askPermission();

    await _scheduleKind(
      baseId: _checkInId,
      hour: checkInHour,
      minute: checkInMinute,
      title: 'Time to check in',
      body: 'Good morning! Open Pacemaker Hub and tap Check In.',
    );

    await _scheduleKind(
      baseId: _checkOutId,
      hour: checkOutHour,
      minute: checkOutMinute,
      title: 'Time to check out',
      body: 'Before you leave, open Pacemaker Hub and tap Check Out.',
    );

    // TEMPORARY TEST: notification approximately one minute from now.
    final testTime = tz.TZDateTime.now(tz.local).add(
      const Duration(minutes: 1),
    );

    await _plugin.zonedSchedule(
      id: _testId,
      title: 'Pacemaker Hub notification test',
      body: 'Success! Your phone can display Pacemaker Hub notifications.',
      scheduledDate: testTime,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'attendance_reminders',
          'Attendance reminders',
          channelDescription: 'Daily check-in and check-out reminders',
          importance: Importance.high,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    debugPrint('TEST NOTIFICATION scheduled for: $testTime');
  }

  /// Cancels all scheduled notifications.
  Future<void> cancelReminders() async {
    if (kIsWeb) return;

    await _init();
    await _plugin.cancelAll();
  }

  /// Displays all notifications currently scheduled on the device.
  Future<void> checkScheduledReminders() async {
    if (kIsWeb) return;

    await _init();

    final pending = await _plugin.pendingNotificationRequests();

    debugPrint('========== PACEMAKER HUB REMINDERS ==========');
    debugPrint('Total scheduled reminders: ${pending.length}');

    for (final reminder in pending) {
      debugPrint('Reminder ID: ${reminder.id}');
      debugPrint('Title: ${reminder.title}');
      debugPrint('Message: ${reminder.body}');
    }

    debugPrint('=============================================');
  }

  Future<void> _scheduleKind({
    required int baseId,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async {
    if (weekdaysOnly) {
      for (var day = DateTime.monday;
      day <= DateTime.friday;
      day++) {
        await _schedule(
          id: baseId + day,
          when: _nextInstance(hour, minute, weekday: day),
          repeat: DateTimeComponents.dayOfWeekAndTime,
          title: title,
          body: body,
        );
      }
    } else {
      await _schedule(
        id: baseId,
        when: _nextInstance(hour, minute),
        repeat: DateTimeComponents.time,
        title: title,
        body: body,
      );
    }
  }

  Future<void> _schedule({
    required int id,
    required tz.TZDateTime when,
    required DateTimeComponents repeat,
    required String title,
    required String body,
  }) {
    return _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: when,
      notificationDetails: _details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: repeat,
    );
  }

  /// Calculates the next scheduled time in Nairobi.
  tz.TZDateTime _nextInstance(
      int hour,
      int minute, {
        int? weekday,
      }) {
    final now = tz.TZDateTime.now(tz.local);

    var when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );

    while (when.isBefore(now) ||
        (weekday != null && when.weekday != weekday)) {
      when = when.add(const Duration(days: 1));
    }

    return when;
  }
}
