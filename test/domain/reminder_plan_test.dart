import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/planned_notification.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_copy.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/reminders/domain/plan/reminder_planner.dart';

import 'reminder_fakes.dart';

/// The plan is a pure function of the settings, the clock and the times, so
/// everything the owner can only prove by waiting is checked here instead: a
/// reboot, a timezone change, a day rolling over, and the same state planned
/// twice.
void main() {
  const ReminderPlanner planner = ReminderPlanner();
  final FakePrayerTimeSource prayers = FakePrayerTimeSource();

  /// Wall clocks in the test process's own zone, which is what the production
  /// one does with the device's.
  DateTime zone(DateTime day, int hour, int minute) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  Reminders adhkar({
    bool morning = false,
    bool evening = false,
    int morningHour = 6,
    int eveningHour = 18,
  }) =>
      Reminders.initial()
          .withSlot(ReminderSlot(
            id: 'morning',
            enabled: morning,
            hour: morningHour,
            minute: 0,
            categoryId: 'morning',
          ))
          .withSlot(ReminderSlot(
            id: 'evening',
            enabled: evening,
            hour: eveningHour,
            minute: 0,
            categoryId: 'evening',
          ));

  NotificationSettings allPrayers({int offset = 10}) =>
      NotificationSettings(
        prayerOffsetMinutes: offset,
        prayers: <PrayerId, bool>{
          for (final PrayerId prayer in PrayerId.ordered) prayer: true,
        },
      );

  List<PlannedNotification> plan({
    required NotificationSettings settings,
    required DateTime now,
    Reminders? reminders,
    ZonedWallClock? wallClock,
    ReminderPlanner withPlanner = planner,
  }) =>
      withPlanner.build(
        settings: settings,
        adhkar: reminders ?? adhkar(),
        now: now,
        prayerTimes: (DateTime day) =>
            prayers.timesFor(day, settings.place),
        zonedWallClock: wallClock ?? zone,
      );

  final DateTime midnight = DateTime(2026, 6, 15);

  test('the master switch off means nothing is queued at all', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers().copyWith(enabled: false),
      now: midnight,
      reminders: adhkar(morning: true, evening: true),
    );

    expect(queue, isEmpty);
  });

  test('all seven, every day of the window', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(),
      now: midnight,
      reminders: adhkar(morning: true, evening: true),
    );

    expect(queue, hasLength(49)); // seven reminders over seven days
    expect(queue.first.at, DateTime(2026, 6, 15, 5, 10)); // fajr + 10
    expect(queue.last.at, DateTime(2026, 6, 21, 20, 10)); // isha + 10
  });

  test('a prayer reminder comes the offset after the prayer', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(offset: 25),
      now: midnight,
    );

    final PlannedNotification fajr = queue.firstWhere(
      (PlannedNotification n) => n.categoryId == PrayerId.fajr.categoryId,
    );
    expect(fajr.at, DateTime(2026, 6, 15, 5, 25));
  });

  test('an offset of zero is the prayer itself', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(offset: 0),
      now: midnight,
    );

    expect(queue.first.at, DateTime(2026, 6, 15, 5, 0));
  });

  test('nothing already past is queued', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(),
      now: DateTime(2026, 6, 15, 13, 0),
      reminders: adhkar(morning: true, evening: true),
    );

    expect(
      queue.every((PlannedNotification n) =>
          n.at.isAfter(DateTime(2026, 6, 15, 13, 0))),
      isTrue,
    );
    // Today keeps only asr, maghrib, isha and the evening adhkar.
    final Iterable<PlannedNotification> today =
        queue.where((PlannedNotification n) => n.at.day == 15);
    expect(today, hasLength(4));
    expect(queue, hasLength(46));
  });

  test('every notification has its own id, so nothing can stack', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(),
      now: midnight,
      reminders: adhkar(morning: true, evening: true),
    );

    final Set<int> ids = queue.map((PlannedNotification n) => n.id).toSet();
    expect(ids, hasLength(queue.length));
  });

  test('two days running never say the same thing', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(),
      now: midnight,
      reminders: adhkar(morning: true, evening: true),
    );

    for (final String reminder in <String>[
      PrayerId.fajr.reminderId,
      PrayerId.dhuhr.reminderId,
      PrayerId.asr.reminderId,
      PrayerId.maghrib.reminderId,
      PrayerId.isha.reminderId,
      'morning',
      'evening',
    ]) {
      final List<String> titles = queue
          .where((PlannedNotification n) => n.reminderId == reminder)
          .map((PlannedNotification n) => n.title)
          .toList();
      expect(titles, hasLength(7), reason: reminder);
      for (int i = 1; i < titles.length; i++) {
        expect(titles[i], isNot(titles[i - 1]),
            reason: '$reminder repeated "${titles[i]}" two days running');
      }
    }
  });

  test('a prayer pool comes round again after its six lines', () {
    final List<PlannedNotification> queue = plan(
      settings: NotificationSettings(
        prayers: <PrayerId, bool>{PrayerId.fajr: true},
      ),
      now: midnight,
    );

    final List<String> titles =
        queue.map((PlannedNotification n) => n.title).toList();
    expect(titles, hasLength(7));
    expect(titles.first, ReminderCopy.forPrayer(PrayerId.fajr, midnight).title);
    expect(titles[6], titles[0]); // the seventh day is the first line again
  });

  test('the adhkar pool has eight lines and the window shows seven of them', () {
    final List<PlannedNotification> queue = plan(
      settings: const NotificationSettings(),
      now: midnight,
      reminders: adhkar(morning: true),
    );

    expect(queue, hasLength(7));
    expect(queue.first.title, ReminderCopy.forMorning(midnight).title);
    expect(queue.map((PlannedNotification n) => n.title).toSet(), hasLength(7));
  });

  test('a day rolling over drops the past and adds the new last day', () {
    final NotificationSettings settings = allPrayers();
    final Reminders reminders = adhkar(morning: true, evening: true);

    final List<PlannedNotification> dayOne =
        plan(settings: settings, now: midnight, reminders: reminders);
    final List<PlannedNotification> dayTwo = plan(
      settings: settings,
      now: DateTime(2026, 6, 16),
      reminders: reminders,
    );

    // Nothing from the day that has gone, nothing lost from the window.
    expect(
      dayTwo.every((PlannedNotification n) => n.at.day >= 16),
      isTrue,
    );
    expect(dayTwo, hasLength(49));
    expect(dayTwo.last.at.day, 22);
    expect(
      dayTwo.where((PlannedNotification n) => n.at.day == 16).length,
      dayOne.where((PlannedNotification n) => n.at.day == 16).length,
    );
  });

  test('the same state planned twice gives the same queue, as after a reboot',
      () {
    final NotificationSettings settings = allPrayers();
    final Reminders reminders = adhkar(morning: true, evening: true);

    final List<PlannedNotification> first =
        plan(settings: settings, now: midnight, reminders: reminders);
    final List<PlannedNotification> second =
        plan(settings: settings, now: midnight, reminders: reminders);

    expect(second, first);
  });

  test('a timezone change moves the instant, not the wall clock', () {
    final DateTime switchAt = DateTime(2026, 3, 29);
    // After the switch the same wall clock is an hour earlier in absolute
    // terms, which is what happens when the clocks go forward.
    DateTime shiftingZone(DateTime day, int hour, int minute) {
      final DateTime wall = DateTime(day.year, day.month, day.day, hour, minute);
      return day.isBefore(switchAt)
          ? wall
          : wall.subtract(const Duration(hours: 1));
    }

    final List<PlannedNotification> queue = plan(
      settings: const NotificationSettings(),
      now: DateTime(2026, 3, 27),
      reminders: adhkar(morning: true),
      wallClock: shiftingZone,
    );

    final List<PlannedNotification> before =
        queue.where((PlannedNotification n) => n.at.isBefore(switchAt)).toList();
    final List<PlannedNotification> after =
        queue.where((PlannedNotification n) => !n.at.isBefore(switchAt)).toList();

    expect(before, isNotEmpty);
    expect(after, isNotEmpty);
    expect(before.first.at.hour, 6);
    expect(after.first.at.hour, 5); // 06:00 in the new zone
  });

  test('a window longer than the planner allows is capped', () {
    final List<PlannedNotification> queue = plan(
      settings: allPrayers(),
      now: midnight,
      withPlanner: const ReminderPlanner(days: 99),
    );

    expect(queue, hasLength(ReminderPlanner.maxDays * 5));
  });
}
