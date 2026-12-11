import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:sebha/features/reminders/domain/usecases/update_reminder.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';

import 'fakes.dart';

/// A scheduler that records what it was asked to do.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permission = true});

  bool permission;
  int permissionAsked = 0;
  final List<ReminderSlot> scheduled = <ReminderSlot>[];
  final List<String> cancelled = <String>[];

  @override
  Future<bool> ensurePermission() async {
    permissionAsked++;
    return permission;
  }

  @override
  Future<void> schedule(ReminderSlot slot) async => scheduled.add(slot);

  @override
  Future<void> cancel(String slotId) async => cancelled.add(slotId);
}

void main() {
  late FakeSebhaRepository repository;
  late FakeReminderScheduler scheduler;

  setUp(() {
    repository = FakeSebhaRepository();
    scheduler = FakeReminderScheduler();
  });

  ReminderSlot morning({
    bool enabled = true,
    int hour = 5,
    int minute = 30,
    String categoryId = 'morning',
  }) =>
      ReminderSlot(
        id: 'morning',
        enabled: enabled,
        hour: hour,
        minute: minute,
        categoryId: categoryId,
      );

  group('Reminders', () {
    test('a fresh record has both reminders off', () {
      final Reminders reminders = Reminders.initial();

      expect(reminders.slots, hasLength(2));
      expect(reminders.slots.every((ReminderSlot slot) => !slot.enabled), isTrue);
      expect(reminders.morning.time, '06:00');
      expect(reminders.evening.time, '18:00');
      expect(reminders.morning.categoryId, 'morning');
      expect(reminders.evening.categoryId, 'evening');
    });

    test('each slot keeps its own time and section', () {
      final Reminders reminders = Reminders.initial()
          .withSlot(morning(hour: 4, minute: 5))
          .withSlot(const ReminderSlot(
            id: 'evening',
            enabled: true,
            hour: 19,
            minute: 45,
            categoryId: 'evening',
          ));

      expect(reminders.morning.time, '04:05');
      expect(reminders.evening.time, '19:45');
      expect(reminders.morning.enabled, isTrue);
      expect(reminders.evening.enabled, isTrue);
    });

    test('the shape it keeps is the one the record reads', () {
      final Reminders reminders = Reminders.initial().withSlot(morning());

      expect(reminders.toJson(), <String, Object?>{
        'morning': <String, Object?>{
          'enabled': true,
          'time': '05:30',
          'category': 'morning',
        },
        'evening': <String, Object?>{
          'enabled': false,
          'time': '18:00',
          'category': 'evening',
        },
      });
      expect(Reminders.parse(reminders.toJson()), reminders);
    });

    test('a record with no reminders starts with both off', () {
      expect(Reminders.parse(null), Reminders.initial());
    });

    test('a half-written slot keeps its default rather than switching on', () {
      final Reminders reminders = Reminders.parse(<String, Object?>{
        'morning': <String, Object?>{'enabled': true},
        'evening': <String, Object?>{'enabled': true, 'time': '25:00'},
      });

      expect(reminders.morning, Reminders.initial().morning);
      expect(reminders.evening, Reminders.initial().evening);
    });

    test('a slot with no category opens its own section', () {
      final Reminders reminders = Reminders.parse(<String, Object?>{
        'evening': <String, Object?>{'enabled': true, 'time': '20:15'},
      });

      expect(reminders.evening.categoryId, 'evening');
      expect(reminders.evening.hour, 20);
      expect(reminders.evening.minute, 15);
      expect(reminders.evening.enabled, isTrue);
    });
  });

  group('UpdateReminder', () {
    test('turning a reminder on writes it and gives it to the system', () async {
      final UpdateReminderResult? result =
          await UpdateReminder(repository, scheduler)(stateWith(), morning());

      expect(result, isNotNull);
      expect(result!.scheduled, isTrue);
      expect(result.permissionDenied, isFalse);
      expect(result.state.reminders.morning.enabled, isTrue);
      expect(result.state.reminders.morning.time, '05:30');
      expect(repository.saved!.reminders.morning.enabled, isTrue);
      expect(scheduler.scheduled, hasLength(1));
      expect(scheduler.scheduled.single.time, '05:30');
    });

    test('a refused permission is reported, and the choice is still kept',
        () async {
      scheduler.permission = false;

      final UpdateReminderResult? result =
          await UpdateReminder(repository, scheduler)(stateWith(), morning());

      expect(result!.scheduled, isFalse);
      expect(result.permissionDenied, isTrue);
      expect(scheduler.scheduled, isEmpty);
      // What the owner chose is his, so it is written either way.
      expect(repository.saved!.reminders.morning.enabled, isTrue);
    });

    test('turning a reminder off takes it out of the system queue', () async {
      final SebhaState on = stateWith(
        reminders: Reminders.initial().withSlot(morning()),
      );

      final UpdateReminderResult? result = await UpdateReminder(
        repository,
        scheduler,
      )(on, morning(enabled: false));

      expect(result!.scheduled, isFalse);
      expect(result.state.reminders.morning.enabled, isFalse);
      expect(scheduler.cancelled, <String>['morning']);
      expect(scheduler.permissionAsked, 0);
    });

    test('moving the time of a reminder already on reschedules it', () async {
      final SebhaState on = stateWith(
        reminders: Reminders.initial().withSlot(morning()),
      );

      final UpdateReminderResult? result = await UpdateReminder(
        repository,
        scheduler,
      )(on, morning(hour: 7, minute: 15));

      expect(result!.state.reminders.morning.time, '07:15');
      expect(scheduler.scheduled.single.time, '07:15');
    });

    test('the evening reminder keeps the morning one as it was', () async {
      final SebhaState on = stateWith(
        reminders: Reminders.initial().withSlot(morning()),
      );

      final UpdateReminderResult? result = await UpdateReminder(
        repository,
        scheduler,
      )(
        on,
        const ReminderSlot(
          id: 'evening',
          enabled: true,
          hour: 19,
          minute: 0,
          categoryId: 'evening',
        ),
      );

      expect(result!.state.reminders.morning, on.reminders.morning);
      expect(result.state.reminders.evening.enabled, isTrue);
      expect(scheduler.scheduled.single.id, 'evening');
    });

    test('a time that is not a real one is refused', () async {
      final UpdateReminder update = UpdateReminder(repository, scheduler);

      expect(await update(stateWith(), morning(hour: 24)), isNull);
      expect(await update(stateWith(), morning(minute: 60)), isNull);
      expect(repository.saveCount, 0);
      expect(scheduler.scheduled, isEmpty);
    });

    test('choosing what is already chosen does nothing', () async {
      final SebhaState on = stateWith(
        reminders: Reminders.initial().withSlot(morning()),
      );

      final UpdateReminderResult? result =
          await UpdateReminder(repository, scheduler)(on, morning());

      expect(result, isNull);
      expect(repository.saveCount, 0);
      expect(scheduler.scheduled, isEmpty);
    });

    test('the counter and the sections travel with the reminder', () async {
      final SebhaState start = stateWith(
        counts: <String, int>{'tasbih': 9},
        muted: true,
      );

      final UpdateReminderResult? result =
          await UpdateReminder(repository, scheduler)(start, morning());

      expect(result!.state.countFor('tasbih'), 9);
      expect(result.state.muted, isTrue);
      expect(result.state, repository.saved);
    });
  });
}
