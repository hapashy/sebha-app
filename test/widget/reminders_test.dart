import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/core/storage/key_value_store.dart';

import 'pump_app.dart';

/// The reminder settings: two slots, each with its own time and switch.
void main() {
  Future<void> openReminders(WidgetTester tester) async {
    await tester.tap(find.text('التذكير'));
    await tester.pumpAndSettle();
  }

  testWidgets('both reminders are there, off, with their own times',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openReminders(tester);

    expect(find.text('تذكير الصباح'), findsOneWidget);
    expect(find.text('تذكير المساء'), findsOneWidget);
    expect(find.text('06:00'), findsOneWidget);
    expect(find.text('18:00'), findsOneWidget);
    expect(find.text('معطّل'), findsNWidgets(2));
    expect(find.text('مفعّل'), findsNothing);
  });

  testWidgets('turning the morning reminder on schedules it and saves it',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    final InMemoryKeyValueStore store =
        await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text('معطّل').first);
    await tester.pumpAndSettle();

    expect(find.text('مفعّل'), findsOneWidget);
    expect(scheduler.scheduled, hasLength(1));
    expect(scheduler.scheduled.single.id, 'morning');
    expect(scheduler.scheduled.single.time, '06:00');
    expect((await store.readString('sebha.v1'))!, contains('"morning"'));
    expect((await store.readString('sebha.v1'))!, contains('"enabled":true'));
  });

  testWidgets('turning one on leaves the other alone',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text('معطّل').last);
    await tester.pumpAndSettle();

    expect(scheduler.scheduled.single.id, 'evening');
    expect(find.text('مفعّل'), findsOneWidget);
    expect(find.text('معطّل'), findsOneWidget);
  });

  testWidgets('a refused permission is said plainly, and nothing is scheduled',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler =
        FakeReminderScheduler(permission: false);
    await pumpSebhaApp(tester, scheduler: scheduler);
    await openReminders(tester);

    await tester.tap(find.text('معطّل').first);
    await tester.pumpAndSettle();

    expect(scheduler.permissionAsked, 1);
    expect(scheduler.scheduled, isEmpty);
    expect(
      find.textContaining('الصلاحية مرفوضة'),
      findsOneWidget,
    );
    // His choice is still kept, so turning it on again after allowing it works.
    expect(find.text('مفعّل'), findsOneWidget);
  });

  testWidgets('turning a reminder off takes it out of the queue',
      (WidgetTester tester) async {
    final FakeReminderScheduler scheduler = FakeReminderScheduler();
    await pumpSebhaApp(
      tester,
      scheduler: scheduler,
      stored: <String, String>{
        'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
            '"reminders":{"morning":{"enabled":true,"time":"05:40",'
            '"category":"morning"}}}',
      },
    );
    await openReminders(tester);

    expect(find.text('05:40'), findsOneWidget);
    await tester.tap(find.text('مفعّل'));
    await tester.pumpAndSettle();

    expect(scheduler.cancelled, <String>['morning']);
    expect(find.text('معطّل'), findsNWidgets(2));
  });

  testWidgets('the sheet survives a restart', (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openReminders(tester);
    await tester.tap(find.text('معطّل').first);
    await tester.pumpAndSettle();

    await pumpSebhaApp(tester, store: store);
    await openReminders(tester);

    expect(find.text('مفعّل'), findsOneWidget);
  });
}
