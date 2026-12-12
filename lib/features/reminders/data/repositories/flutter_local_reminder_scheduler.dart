import 'dart:async';

import 'package:flutter/services.dart' show PlatformException;
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/planned_notification.dart';
import '../../domain/repositories/reminder_scheduler.dart';
import '../system_zone.dart';

/// The device's own notifications, through `flutter_local_notifications`.
///
/// Each planned notification is one entry in the system's queue at an absolute
/// instant, so a prayer that moves with the sun and an adhkar reminder at a
/// wall clock are the same thing here. The queue is replaced whole on every
/// sync, which is what stops a re-plan from stacking a second copy of anything.
///
/// The zone comes from the device (see [prepareDeviceTimeZone]); without that
/// the times would be UTC and every reminder would land hours off.
class FlutterLocalReminderScheduler implements ReminderScheduler {
  FlutterLocalReminderScheduler({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  final StreamController<String> _taps = StreamController<String>.broadcast();

  bool _ready = false;
  String? _launchCategory;

  static const String channelId = 'sebha_reminders';
  static const AndroidNotificationDetails _android = AndroidNotificationDetails(
    channelId,
    'تذكير الأذكار',
    channelDescription: 'تذكير الصلوات وتذكير الصباح والمساء في الوقت اللي تختاره',
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    category: AndroidNotificationCategory.reminder,
  );
  static const DarwinNotificationDetails _darwin = DarwinNotificationDetails(
    presentAlert: true,
    presentSound: true,
  );

  Future<void> _ensureReady() async {
    if (_ready) return;

    await prepareDeviceTimeZone();
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        final String? payload = response.payload;
        if (payload != null && payload.isNotEmpty && !_taps.isClosed) {
          _taps.add(payload);
        }
      },
    );

    // A tap that started the app is not delivered to the callback above, so it
    // is read once here and handed to the first screen that asks.
    final NotificationAppLaunchDetails? launch =
        await _plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      _launchCategory = launch?.notificationResponse?.payload;
    }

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
      // still fires without it, a few minutes late at worst, so the answer is
      // not treated as a refusal; the screen says which one he has.
      final bool? exact = await android.canScheduleExactNotifications();
      if (exact == false) {
        await android.requestExactAlarmsPermission();
      }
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
  Future<bool> notificationsAllowed() async {
    await _ensureReady();

    final AndroidFlutterLocalNotificationsPlugin? android =
        _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) {
      final bool? enabled = await android.areNotificationsEnabled();
      return enabled ?? true;
    }

    final IOSFlutterLocalNotificationsPlugin? ios =
        _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) {
      final NotificationsEnabledOptions? options = await ios.checkPermissions();
      return options?.isEnabled ?? true;
    }

    return true;
  }

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    await _ensureReady();

    // Read the zone again on every sync: a timezone change or a daylight-saving
    // change has to land in the instants, not wait for the next launch.
    await prepareDeviceTimeZone();

    // Whole queue, every time: no leftovers from an older plan, no duplicates.
    await _plugin.cancelAll();
    for (final PlannedNotification notification in plan) {
      await _put(notification);
    }
  }

  Future<void> _put(PlannedNotification notification) async {
    const NotificationDetails details =
        NotificationDetails(android: _android, iOS: _darwin);
    final tz.TZDateTime at = tz.TZDateTime.from(notification.at, tz.local);

    Future<void> schedule(AndroidScheduleMode mode) => _plugin.zonedSchedule(
          id: notification.id,
          title: notification.title,
          body: notification.body,
          scheduledDate: at,
          notificationDetails: details,
          androidScheduleMode: mode,
          payload: notification.categoryId,
        );

    try {
      await schedule(AndroidScheduleMode.exactAllowWhileIdle);
    } on PlatformException {
      // No exact-alarm permission: an inexact reminder is still a reminder.
      await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
    }
  }

  @override
  Future<void> cancelAll() async {
    await _ensureReady();
    await _plugin.cancelAll();
  }

  @override
  Stream<String> get taps => _taps.stream;

  @override
  Future<String?> takeLaunchCategory() async {
    await _ensureReady();
    final String? category = _launchCategory;
    _launchCategory = null;
    return category;
  }

  /// The zone the queue was built in, for the settings screen to show and for
  /// a test to read.
  String get timeZoneName => currentTimeZoneName;
}
