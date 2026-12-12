import 'dart:async';

import 'package:sebha/features/reminders/domain/entities/place.dart';
import 'package:sebha/features/reminders/domain/entities/planned_notification.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';
import 'package:sebha/features/reminders/domain/repositories/device_location.dart';
import 'package:sebha/features/reminders/domain/repositories/prayer_time_source.dart';
import 'package:sebha/features/reminders/domain/repositories/reminder_scheduler.dart';

/// A scheduler that records what the app asked the device to do.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permission = true});

  /// Whether the system says yes to notifications.
  bool permission;

  int permissionAsked = 0;
  int cancelAllCalls = 0;
  int applyCalls = 0;

  /// The queue as the app last left it. Replaced whole, like the device's.
  List<PlannedNotification> applied = <PlannedNotification>[];

  final StreamController<String> _taps = StreamController<String>.broadcast();

  /// A tap on a notification while the app runs.
  String? launchCategory;

  @override
  Future<bool> ensurePermission() async {
    permissionAsked++;
    return permission;
  }

  @override
  Future<bool> notificationsAllowed() async => permission;

  @override
  Future<void> apply(List<PlannedNotification> plan) async {
    applyCalls++;
    applied = List<PlannedNotification>.of(plan);
  }

  @override
  Future<void> cancelAll() async {
    cancelAllCalls++;
    applied = <PlannedNotification>[];
  }

  @override
  Stream<String> get taps => _taps.stream;

  void tap(String categoryId) => _taps.add(categoryId);

  @override
  Future<String?> takeLaunchCategory() async {
    final String? category = launchCategory;
    launchCategory = null;
    return category;
  }
}

/// Prayer times that do not move unless a test says so: the five prayers at
/// 05:00, 12:00, 15:00, 18:00 and 20:00 on the day asked for, in the test's own
/// zone, which keeps the arithmetic readable.
class FakePrayerTimeSource implements PrayerTimeSource {
  FakePrayerTimeSource({this.overrides});

  /// Per day overrides, keyed by `2026-06-15`.
  final Map<String, Map<PrayerId, DateTime>>? overrides;

  int calls = 0;

  static const List<int> _hours = <int>[5, 12, 15, 18, 20];

  @override
  Map<PrayerId, DateTime> timesFor(DateTime day, Place place) {
    calls++;
    final String key = '${day.year}-${day.month}-${day.day}';
    final Map<PrayerId, DateTime>? override = overrides?[key];
    if (override != null) return override;

    return <PrayerId, DateTime>{
      for (int i = 0; i < PrayerId.ordered.length; i++)
        PrayerId.ordered[i]:
            DateTime(day.year, day.month, day.day, _hours[i], 0),
    };
  }
}

/// A position, or nothing when the owner refuses.
class FakeDeviceLocation implements DeviceLocation {
  FakeDeviceLocation({this.place});

  Place? place;
  int calls = 0;

  @override
  Future<Place?> current() async {
    calls++;
    return place;
  }
}
