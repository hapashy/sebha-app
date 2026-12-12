import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/place.dart';
import 'package:sebha/features/reminders/domain/entities/planned_notification.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/reminders/domain/usecases/save_reminder_settings.dart';
import 'package:sebha/features/reminders/domain/usecases/sync_reminders.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';

import 'fakes.dart';
import 'reminder_fakes.dart';

/// The reminder records, and the two use cases that save them and hand them to
/// the device.
void main() {
  DateTime zone(DateTime day, int hour, int minute) =>
      DateTime(day.year, day.month, day.day, hour, minute);

  group('Reminders', () {
    test('a fresh record has both adhkar reminders off', () {
      final Reminders reminders = Reminders.initial();

      expect(reminders.slots, hasLength(2));
      expect(reminders.slots.every((ReminderSlot slot) => !slot.enabled), isTrue);
      expect(reminders.morning.time, '06:00');
      expect(reminders.evening.time, '18:00');
    });

    test('the shape it keeps is the one the record reads', () {
      final Reminders reminders = Reminders.initial().withSlot(
        const ReminderSlot(
          id: 'morning',
          enabled: true,
          hour: 5,
          minute: 30,
          categoryId: 'morning',
        ),
      );

      expect(Reminders.parse(reminders.toJson()), reminders);
    });

    test('a half-written slot keeps its default rather than switching on', () {
      final Reminders reminders = Reminders.parse(<String, Object?>{
        'morning': <String, Object?>{'enabled': true},
        'evening': <String, Object?>{'enabled': true, 'time': '25:00'},
      });

      expect(reminders.morning, Reminders.initial().morning);
      expect(reminders.evening, Reminders.initial().evening);
    });
  });

  group('NotificationSettings', () {
    test('a fresh record has the master on and every reminder off', () {
      const NotificationSettings settings = NotificationSettings();

      expect(settings.enabled, isTrue);
      expect(settings.enabledCount, 0);
      expect(settings.prayerOffsetMinutes, 10);
      expect(settings.place, Place.jeddah);
      for (final PrayerId prayer in PrayerId.ordered) {
        expect(settings.prayerEnabled(prayer), isFalse);
      }
    });

    test('the shape it keeps is the one the record reads', () {
      final NotificationSettings settings = const NotificationSettings()
          .withPrayer(PrayerId.fajr, true)
          .withPrayer(PrayerId.isha, true)
          .copyWith(prayerOffsetMinutes: 25, place: const Place(
            id: 'makkah',
            name: 'مكة المكرمة',
            latitude: 21.3891,
            longitude: 39.8579,
          ));

      final NotificationSettings read = NotificationSettings.parse(settings.toJson());

      expect(read, settings);
      expect(read.prayerEnabled(PrayerId.fajr), isTrue);
      expect(read.prayerEnabled(PrayerId.dhuhr), isFalse);
      expect(read.prayerOffsetMinutes, 25);
      expect(read.place.name, 'مكة المكرمة');
    });

    test('a record with no notifications starts with everything off', () {
      expect(NotificationSettings.parse(null), const NotificationSettings());
    });

    test('an offset outside the range is brought back into it', () {
      expect(
        NotificationSettings.parse(<String, Object?>{'offset': 900})
            .prayerOffsetMinutes,
        NotificationSettings.maxOffsetMinutes,
      );
      expect(
        NotificationSettings.parse(<String, Object?>{'offset': -4})
            .prayerOffsetMinutes,
        NotificationSettings.minOffsetMinutes,
      );
    });

    test('a broken place falls back to Jeddah', () {
      final NotificationSettings settings = NotificationSettings.parse(
        <String, Object?>{
          'place': <String, Object?>{'id': 'nowhere', 'lat': 500, 'lon': 0},
        },
      );

      expect(settings.place, Place.jeddah);
    });

    test('a prayer missing from the record is off', () {
      final NotificationSettings settings = NotificationSettings.parse(
        <String, Object?>{
          'prayers': <String, Object?>{'fajr': true},
        },
      );

      expect(settings.prayerEnabled(PrayerId.fajr), isTrue);
      expect(settings.prayerEnabled(PrayerId.maghrib), isFalse);
    });
  });

  group('SyncReminders', () {
    late FakeReminderScheduler scheduler;
    late FakePrayerTimeSource prayers;
    late SyncReminders sync;

    setUp(() {
      scheduler = FakeReminderScheduler();
      prayers = FakePrayerTimeSource();
      sync = SyncReminders(scheduler, prayers, zone);
    });

    test('nothing switched on empties the queue', () async {
      final ReminderSyncResult result = await sync(stateWith());

      expect(result.scheduled, 0);
      expect(result.permissionDenied, isFalse);
      expect(scheduler.cancelAllCalls, 1);
      expect(scheduler.applied, isEmpty);
    });

    test('a prayer that is on is handed to the system', () async {
      final SebhaState state = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      final ReminderSyncResult result = await sync(state);

      expect(result.scheduled, greaterThan(0));
      expect(scheduler.applied, hasLength(result.scheduled));
      expect(result.nextAt, scheduler.applied.first.at);
      expect(scheduler.applied.first.categoryId, PrayerId.fajr.categoryId);
    });

    test('a refused permission schedules nothing and says so', () async {
      scheduler.permission = false;
      final SebhaState state = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      final ReminderSyncResult result = await sync(state, ask: true);

      expect(result.scheduled, 0);
      expect(result.permissionDenied, isTrue);
      expect(scheduler.applied, isEmpty);
    });

    test('a plain sync never asks, but still respects a refusal', () async {
      scheduler.permission = false;
      final SebhaState state = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      final ReminderSyncResult result = await sync(state);

      expect(scheduler.permissionAsked, 0);
      expect(result.permissionDenied, isTrue);
    });

    test('syncing twice replaces the queue rather than adding to it', () async {
      final SebhaState state = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      await sync(state);
      final int first = scheduler.applied.length;
      await sync(state);

      expect(scheduler.applyCalls, 2);
      expect(scheduler.applied, hasLength(first));
    });
  });

  group('SaveReminderSettings', () {
    late FakeSebhaRepository repository;
    late FakeReminderScheduler scheduler;
    late SaveReminderSettings save;

    setUp(() {
      repository = FakeSebhaRepository();
      scheduler = FakeReminderScheduler();
      save = SaveReminderSettings(
        repository,
        SyncReminders(scheduler, FakePrayerTimeSource(), zone),
      );
    });

    test('turning a prayer on is saved and asks for permission', () async {
      final ReminderSaveResult? result = await save(
        stateWith(),
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      expect(result, isNotNull);
      expect(repository.saveCount, 1);
      expect(repository.saved!.notifications.prayerEnabled(PrayerId.fajr), isTrue);
      expect(scheduler.permissionAsked, 1);
      expect(scheduler.applied, isNotEmpty);
    });

    test('turning the last one off does not ask anything', () async {
      final SebhaState on = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
      );

      final ReminderSaveResult? result = await save(
        on,
        notifications: const NotificationSettings(),
      );

      expect(result!.scheduled, 0);
      expect(scheduler.permissionAsked, 0);
      expect(scheduler.cancelAllCalls, 1);
      expect(repository.saved!.notifications.enabledCount, 0);
    });

    test('the master switch off clears the queue without asking', () async {
      final SebhaState on = stateWith(
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.fajr, true),
        reminders: Reminders.initial().withSlot(const ReminderSlot(
          id: 'evening',
          enabled: true,
          hour: 19,
          minute: 0,
          categoryId: 'evening',
        )),
      );

      final ReminderSaveResult? result = await save(
        on,
        notifications: on.notifications.copyWith(enabled: false),
      );

      expect(result!.scheduled, 0);
      expect(scheduler.cancelAllCalls, 1);
      expect(scheduler.permissionAsked, 0);
    });

    test('choosing what is already chosen does nothing', () async {
      final SebhaState state = stateWith();

      expect(await save(state, notifications: state.notifications), isNull);
      expect(repository.saveCount, 0);
      expect(scheduler.cancelAllCalls, 0);
    });

    test('moving an adhkar time reschedules it', () async {
      final SebhaState state = stateWith(
        reminders: Reminders.initial().withSlot(const ReminderSlot(
          id: 'morning',
          enabled: true,
          hour: 5,
          minute: 40,
          categoryId: 'morning',
        )),
      );

      final ReminderSaveResult? result = await save(
        state,
        adhkar: state.reminders.withSlot(const ReminderSlot(
          id: 'morning',
          enabled: true,
          hour: 7,
          minute: 15,
          categoryId: 'morning',
        )),
      );

      expect(result!.state.reminders.morning.time, '07:15');
      final PlannedNotification first = scheduler.applied.first;
      expect(first.at.hour, 7);
      expect(first.at.minute, 15);
      expect(first.categoryId, 'morning');
    });

    test('a refused permission keeps the choice and reports the refusal',
        () async {
      scheduler.permission = false;

      final ReminderSaveResult? result = await save(
        stateWith(),
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.isha, true),
      );

      expect(result!.permissionDenied, isTrue);
      expect(result.scheduled, 0);
      // What he chose is his, so it is written either way.
      expect(repository.saved!.notifications.prayerEnabled(PrayerId.isha), isTrue);
    });

    test('the counter and the sections travel with the change', () async {
      final SebhaState start = stateWith(
        counts: <String, int>{'tasbih': 9},
        muted: true,
      );

      final ReminderSaveResult? result = await save(
        start,
        notifications: const NotificationSettings()
            .withPrayer(PrayerId.asr, true),
      );

      expect(result!.state.countFor('tasbih'), 9);
      expect(result.state.muted, isTrue);
      expect(result.state, repository.saved);
    });
  });
}
