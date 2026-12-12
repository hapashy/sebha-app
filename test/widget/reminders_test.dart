import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/core/constants/app_strings.dart';
import 'package:sebha/core/storage/key_value_store.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';

import 'pump_app.dart';

/// The notification settings: one master switch, the five prayers, the offset,
/// the two adhkar reminders and the place.
void main() {
  Future<void> openReminders(WidgetTester tester) async {
    await tester.tap(find.text(AppStrings.reminders));
    await tester.pumpAndSettle();
  }

  testWidgets('seven reminders, a master switch and a place, all off',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openReminders(tester);

    expect(find.text(AppStrings.notifications), findsOneWidget);
    expect(find.text(AppStrings.notificationsMaster), findsOneWidget);
    for (final PrayerId prayer in PrayerId.ordered) {
      expect(find.text(prayer.arabicName), findsOneWidget);
    }
    expect(find.text(AppStrings.morningReminder), findsOneWidget);
    expect(find.text(AppStrings.eveningReminder), findsOneWidget);
    expect(find.text('جدة'), findsOneWidget);
    // The master is on, the seven reminders are not.
    expect(find.text(AppStrings.reminderOn), findsOneWidget);
    expect(find.text(AppStrings.reminderOff), findsNWidgets(7));
  });

  testWidgets('turning a prayer on schedules it and saves it',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    final InMemoryKeyValueStore store =
        await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text(AppStrings.reminderOff).first); // fajr
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.reminderOn), findsNWidgets(2));
    expect(scheduler.applied, isNotEmpty);
    expect(scheduler.applied.first.categoryId, PrayerId.fajr.categoryId);
    final String stored = (await store.readString('sebha.v1'))!;
    expect(stored, contains('"fajr":true'));
    expect(stored, contains('"notifications"'));
  });

  testWidgets('the master switch off empties the queue and says why',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text(AppStrings.reminderOn)); // the master
    await tester.pumpAndSettle();

    expect(scheduler.cancelAllCalls, greaterThan(0));
    expect(scheduler.applied, isEmpty);
    expect(find.text(AppStrings.notificationsOffHint), findsOneWidget);
  });

  testWidgets('the offset after the prayer can be moved', (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    expect(find.text(AppStrings.offsetMinutes(10)), findsOneWidget);

    await tester.ensureVisible(find.text('+'));
    await tester.tap(find.text('+'));
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.offsetMinutes(15)), findsOneWidget);

    await tester.tap(find.text('−'));
    await tester.pumpAndSettle();
    expect(find.text(AppStrings.offsetMinutes(10)), findsOneWidget);
  });

  testWidgets('a refused permission is said plainly, and nothing is scheduled',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler =
        FakeReminderScheduler(permission: false);
    await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text(AppStrings.reminderOff).first);
    await tester.pumpAndSettle();

    expect(scheduler.permissionAsked, 1);
    expect(scheduler.applied, isEmpty);
    expect(find.textContaining('الصلاحية مرفوضة'), findsOneWidget);
  });

  testWidgets('turning an adhkar reminder on keeps the other one alone',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    final InMemoryKeyValueStore store =
        await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    final Finder eveningToggle =
        find.text(AppStrings.reminderOff).last; // the evening row
    await tester.ensureVisible(eveningToggle);
    await tester.tap(eveningToggle);
    await tester.pumpAndSettle();

    expect(scheduler.applied, isNotEmpty);
    expect(scheduler.applied.every((n) => n.categoryId == 'evening'), isTrue);
    final String stored = (await store.readString('sebha.v1'))!;
    expect(stored, contains('"evening":{"enabled":true'));
    expect(stored, contains('"morning":{"enabled":false'));
  });

  testWidgets('the settings survive a restart', (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openReminders(tester);
    await tester.tap(find.text(AppStrings.reminderOff).first);
    await tester.pumpAndSettle();

    await pumpSebhaApp(tester, store: store);
    await openReminders(tester);

    expect(find.text(AppStrings.reminderOn), findsNWidgets(2));
  });

  testWidgets('a tap on a notification opens the section it was about',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    await pumpSebhaApp(tester, scheduler: scheduler);

    scheduler.tap('morning');
    await tester.pumpAndSettle();

    // The morning section's first item is on screen, which only happens on the
    // section screen.
    expect(find.textContaining('البند 1'), findsWidgets);
  });

  testWidgets('a launch from a notification opens the section too',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler =
        FakeReminderScheduler()..launchCategory = 'morning';
    await pumpSebhaApp(tester, scheduler: scheduler);
    await tester.pumpAndSettle();

    expect(find.textContaining('البند 1'), findsWidgets);
  });
}
