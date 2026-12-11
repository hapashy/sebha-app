import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/core/storage/key_value_store.dart';

import 'pump_app.dart';

/// The sections: what the app opens on, and how one of them is read.
void main() {
  testWidgets('the app opens on the sections', (WidgetTester tester) async {
    await pumpSebhaApp(tester);

    expect(find.text('أذكار الصباح'), findsOneWidget);
    expect(find.text('0 من 2'), findsOneWidget);
    expect(find.text('أذكار المساء'), findsOneWidget);
    expect(find.text('تسبيح'), findsOneWidget);
    expect(find.text('افتح العدّاد'), findsOneWidget);
  });

  testWidgets('a section whose text is not verified says so and does not open',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);

    expect(find.text('النص لسه بيتأكد'), findsOneWidget);

    await tester.tap(find.text('أذكار المساء'));
    await tester.pumpAndSettle();

    // Still on the sections: there is nothing to open yet.
    expect(find.text('أذكار المساء'), findsOneWidget);
    expect(find.text('0 من 2'), findsOneWidget);
  });

  testWidgets('the morning section opens on its first item',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);

    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('أذكار الصباح — البند 1'), findsOneWidget);
    expect(find.text('/ 1'), findsOneWidget);
    expect(find.textContaining('حصن المسلم'), findsOneWidget);
  });

  testWidgets('an item counted to its own number moves the section on',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    // The first item is said once, so one tap finishes it.
    await tester.tap(find.text('1 / 2'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
    // The second item is said three times and starts at zero.
    expect(find.text('/ 3'), findsOneWidget);
  });

  testWidgets('where the owner got to survives a restart',
      (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);

    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1 / 2'));
    await tester.pumpAndSettle();
    await tester.tap(backToSections());
    await tester.pumpAndSettle();

    expect(find.text('1 من 2'), findsOneWidget);

    await pumpSebhaApp(tester, store: store);
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 2'), findsOneWidget);
  });

  testWidgets('the system back and the labelled control go the same way',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);

    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    expect(find.text('1 / 2'), findsOneWidget);

    // The labelled control, one tap.
    await tester.tap(backToSections());
    await tester.pumpAndSettle();
    expect(find.text('0 من 2'), findsOneWidget);

    // And the system's back gesture from the same screen.
    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('0 من 2'), findsOneWidget);
  });

  testWidgets('a finished section offers to start over',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester, stored: <String, String>{
      'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
          '"sessions":{"morning":{"index":2,"count":0}}}',
    });

    expect(find.text('خلصت الأذكار'), findsOneWidget);

    await tester.tap(find.text('أذكار الصباح'));
    await tester.pumpAndSettle();

    expect(find.text('خلصت الأذكار'), findsOneWidget);
    expect(find.text('خلّصت أذكار الصباح كلها.'), findsOneWidget);

    await tester.tap(find.text('ابدأ من جديد'));
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('/ 1'), findsOneWidget);
  });

  testWidgets('the tasbih section opens the counter', (WidgetTester tester) async {
    await pumpSebhaApp(tester);

    await openTasbih(tester);

    expect(find.text('اضغط في أي مكان للتسبيح'), findsOneWidget);
    expect(find.text('/ 33'), findsOneWidget);
  });
}
