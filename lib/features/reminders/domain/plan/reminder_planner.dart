import '../entities/notification_settings.dart';
import '../entities/planned_notification.dart';
import '../entities/prayer_id.dart';
import '../entities/reminder_copy.dart';
import '../entities/reminders.dart';

/// Builds a zoned instant from a calendar day and a wall clock.
///
/// The production one is the device's own timezone, which knows about daylight
/// saving; a test hands in a plain or a deliberately shifting one, which is how
/// a time change is checked without a phone.
typedef ZonedWallClock = DateTime Function(DateTime day, int hour, int minute);

/// The prayer times of a calendar day, as instants.
typedef PrayerTimesForDay = Map<PrayerId, DateTime> Function(DateTime day);

/// Decides every notification the app should have queued, and nothing else.
///
/// It is a pure function of the settings, the clock and the prayer times, so
/// the whole schedule can be checked without a device: a reboot, a timezone
/// change, a daylight-saving change and a plain re-run are all just calls with
/// different arguments.
///
/// The window is a rolling [days] ahead, because the copy takes turns and a
/// single repeating entry can only ever say one thing. Every app open rebuilds
/// it, so a day that has passed is dropped and a new one is added.
class ReminderPlanner {
  const ReminderPlanner({this.days = defaultDays});

  static const int defaultDays = 7;
  static const int maxDays = 14;

  final int days;

  /// Every notification the owner's settings ask for, soonest first.
  ///
  /// Nothing in the past, nothing twice, and nothing at all when the master
  /// switch is off.
  List<PlannedNotification> build({
    required NotificationSettings settings,
    required Reminders adhkar,
    required DateTime now,
    required PrayerTimesForDay prayerTimes,
    required ZonedWallClock zonedWallClock,
  }) {
    if (!settings.enabled) return const <PlannedNotification>[];

    final int window = days.clamp(1, maxDays);
    final List<PlannedNotification> plan = <PlannedNotification>[];

    for (int i = 0; i < window; i++) {
      final DateTime day = DateTime(now.year, now.month, now.day + i);

      for (final PrayerId prayer in PrayerId.ordered) {
        if (!settings.prayerEnabled(prayer)) continue;
        final DateTime? prayerAt = prayerTimes(day)[prayer];
        if (prayerAt == null) continue;
        final DateTime at =
            prayerAt.add(Duration(minutes: settings.prayerOffsetMinutes));
        if (!at.isAfter(now)) continue;

        final ReminderLine line = ReminderCopy.forPrayer(prayer, day);
        plan.add(PlannedNotification(
          id: _idFor(prayer, i),
          at: at,
          categoryId: prayer.categoryId,
          reminderId: prayer.reminderId,
          title: line.title,
          body: line.body,
        ));
      }

      for (final _AdhkarKind kind in _AdhkarKind.values) {
        final bool on = switch (kind) {
          _AdhkarKind.morning => adhkar.morning.enabled,
          _AdhkarKind.evening => adhkar.evening.enabled,
        };
        if (!on) continue;
        final int hour =
            kind == _AdhkarKind.morning ? adhkar.morning.hour : adhkar.evening.hour;
        final int minute = kind == _AdhkarKind.morning
            ? adhkar.morning.minute
            : adhkar.evening.minute;
        final DateTime at = zonedWallClock(day, hour, minute);
        if (!at.isAfter(now)) continue;
        final ReminderLine line = kind == _AdhkarKind.morning
            ? ReminderCopy.forMorning(day)
            : ReminderCopy.forEvening(day);
        final String id =
            kind == _AdhkarKind.morning ? 'morning' : 'evening';
        plan.add(PlannedNotification(
          id: _idFor(kind, i),
          at: at,
          categoryId: id,
          reminderId: id,
          title: line.title,
          body: line.body,
        ));
      }
    }

    plan.sort((PlannedNotification a, PlannedNotification b) =>
        a.at.compareTo(b.at));
    return plan;
  }

  /// A stable id per reminder and day, so two reminders never share one and
  /// re-planning the same day replaces its notification instead of adding it.
  static int _idFor(Object slot, int dayIndex) => _base(slot) * 100 + dayIndex;

  static int _base(Object slot) => switch (slot) {
        PrayerId.fajr => 1,
        PrayerId.dhuhr => 2,
        PrayerId.asr => 3,
        PrayerId.maghrib => 4,
        PrayerId.isha => 5,
        _AdhkarKind.morning => 6,
        _AdhkarKind.evening => 7,
        _ => 9,
      };
}

enum _AdhkarKind { morning, evening }
