import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../../core/constants/app_strings.dart';
import '../../domain/entities/reminder_slot.dart';
import '../../domain/repositories/reminder_scheduler.dart';

/// The device's own notifications, through `flutter_local_notifications`.
///
/// Each slot is one repeating daily notification at the owner's wall-clock
/// time. The app asks for permission when a reminder is turned on and reports
/// the answer, so a reminder that the system will not show is never presented
/// as set.
class FlutterLocalReminderScheduler implements ReminderScheduler {
  FlutterLocalReminderScheduler([FlutterLocalNotificationsPlugin? plugin])
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _ready = false;

  static const String _channelId = 'sebha_reminders';
  static const AndroidNotificationDetails _android = AndroidNotificationDetails(
    _channelId,
    'تذكير الأذكار',
    channelDescription: 'تذكير الصباح وتذكير المساء في الوقت اللي تختاره',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
  );
  static const DarwinNotificationDetails _darwin = DarwinNotificationDetails();

  /// A stable id per slot, so scheduling again replaces the old reminder.
  static int idFor(String slotId) => switch (slotId) {
        'morning' => 1101,
        'evening' => 1102,
        _ => 1199,
      };

  Future<void> _ensureReady() async {
    if (_ready) return;
    tz_data.initializeTimeZones();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
    );
    _ready = true;
  }

  @override
  Future<bool> ensurePermission() async {
    await _ensureReady();

    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final bool? granted = await android.requestNotificationsPermission();
      if (granted == false) return false;
      // Exact alarms are a separate switch on Android 12 and up. The reminder
      // still fires without it, just not to the minute.
      final bool? exact = await android.canScheduleExactNotifications();
      if (exact == false) await android.requestExactAlarmsPermission();
      return true;
    }

    final IOSFlutterLocalNotificationsPlugin? ios =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final bool? granted = await ios.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
      return granted ?? true;
    }

    return true;
  }

  @override
  Future<void> schedule(ReminderSlot slot) async {
    await _ensureReady();

    final bool morning = slot.id == 'morning';
    final NotificationDetails details =
        const NotificationDetails(android: _android, iOS: _darwin);

    Future<void> put(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: idFor(slot.id),
          title: morning
              ? AppStrings.morningReminder
              : AppStrings.eveningReminder,
          body: AppStrings.reminderBody,
          scheduledDate: _nextAt(slot.hour, slot.minute),
          notificationDetails: details,
          androidScheduleMode: mode,
          matchDateTimeComponents: DateTimeComponents.time,
          payload: slot.categoryId,
        );

    try {
      await put(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException {
      // No exact-alarm permission: an inexact reminder is still a reminder.
      await put(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  @override
  Future<void> cancel(String slotId) async {
    await _ensureReady();
    await _plugin.cancel(id: idFor(slotId));
  }

  /// The next time the clock reads [hour]:[minute], today or tomorrow.
  tz.TZDateTime _nextAt(int hour, int minute) {
    final tz.TZDateTime now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime next = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (!next.isAfter(now)) next = next.add(const Duration(days: 1));
    return next;
  }
}
