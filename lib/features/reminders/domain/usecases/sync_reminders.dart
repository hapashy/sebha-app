import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';

import '../entities/planned_notification.dart';
import '../plan/reminder_planner.dart';
import '../repositories/prayer_time_source.dart';
import '../repositories/reminder_scheduler.dart';

/// What one pass over the schedule did.
class ReminderSyncResult {
  const ReminderSyncResult({
    required this.scheduled,
    required this.permissionDenied,
    this.nextAt,
  });

  /// How many notifications the system is now holding.
  final int scheduled;

  /// The owner asked for reminders and the system would not allow them, so the
  /// screen can say so instead of pretending the reminder is set.
  final bool permissionDenied;

  /// The soonest one, for the settings screen.
  final DateTime? nextAt;
}

/// Rebuilds the whole queue from the state the app has.
///
/// This is the one path that talks to the notification system, whether the
/// trigger is the owner changing a switch, the app opening, the app coming back
/// to the foreground, a tap on a notification, a timezone change or a reboot.
/// Running it twice with the same state produces the same queue, so it is
/// always safe to run again.
class SyncReminders {
  const SyncReminders(
    this._scheduler,
    this._prayerTimes,
    this._zonedWallClock, {
    this.planner = const ReminderPlanner(),
  });

  final ReminderScheduler _scheduler;
  final PrayerTimeSource _prayerTimes;
  final ZonedWallClock _zonedWallClock;
  final ReminderPlanner planner;

  /// [ask] is true only when the owner has just turned something on, which is
  /// the moment a permission question makes sense. Every other pass checks the
  /// answer silently.
  Future<ReminderSyncResult> call(
    SebhaState state, {
    DateTime? now,
    bool ask = false,
  }) async {
    final DateTime at = now ?? DateTime.now();
    final List<PlannedNotification> plan = planner.build(
      settings: state.notifications,
      adhkar: state.reminders,
      now: at,
      prayerTimes: (DateTime day) =>
          _prayerTimes.timesFor(day, state.notifications.place),
      zonedWallClock: _zonedWallClock,
    );

    if (plan.isEmpty) {
      await _scheduler.cancelAll();
      return const ReminderSyncResult(scheduled: 0, permissionDenied: false);
    }

    final bool allowed =
        ask ? await _scheduler.ensurePermission() : await _scheduler.notificationsAllowed();
    if (!allowed) {
      return ReminderSyncResult(
        scheduled: 0,
        permissionDenied: true,
        nextAt: plan.first.at,
      );
    }

    await _scheduler.apply(plan);
    return ReminderSyncResult(
      scheduled: plan.length,
      permissionDenied: false,
      nextAt: plan.first.at,
    );
  }
}
