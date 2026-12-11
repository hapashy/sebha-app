import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/core/storage/key_value_store.dart';
import 'package:sebha/features/sebha/presentation/screens/sebha_screen.dart';

import 'pump_app.dart';

/// The whole app, tapped the way a person taps it.
void main() {
  Future<void> tapStage(WidgetTester tester, {int times = 1}) async {
    for (int i = 0; i < times; i++) {
      await tester.tap(find.byType(SebhaScreen));
      await tester.pump();
    }
  }

  testWidgets('opens on the remembered dhikr and count', (WidgetTester tester) async {
    await pumpSebhaApp(tester, stored: <String, String>{
      'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8}}',
    });
    await openTasbih(tester);

    expect(find.text('8'), findsOneWidget);
    expect(find.text('/ 33'), findsOneWidget);
    expect(find.text('سُبْحَانَ اللَّهِ'), findsOneWidget);
    expect(find.text('تسبيح'), findsOneWidget);
    expect(find.text('اضغط في أي مكان للتسبيح'), findsOneWidget);
  });

  testWidgets('a tap counts one bead and writes it down',
      (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tapStage(tester);

    expect(find.text('1'), findsOneWidget);
    expect(await store.readString('sebha.v1'), contains('"tasbih":1'));
  });

  testWidgets('the number follows every tap', (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tapStage(tester, times: 3);

    expect(find.text('3'), findsOneWidget);
    expect(find.text('1'), findsNothing);
  });

  testWidgets('reaching 33 closes the round and a new round starts at zero',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tapStage(tester, times: 33);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('تمّت'), findsOneWidget);
    expect(find.text('دورة جديدة'), findsOneWidget);
    expect(find.text('تسبيحة'), findsOneWidget);

    await tester.tap(find.text('دورة جديدة'));
    await tester.pumpAndSettle();

    expect(find.text('تمّت'), findsNothing);
    expect(find.text('0'), findsOneWidget);
  });

  testWidgets('«استمر» keeps the finished count', (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tapStage(tester, times: 33);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    await tester.tap(find.text('استمر'));
    await tester.pumpAndSettle();

    expect(find.text('تمّت'), findsNothing);
    expect(find.text('33'), findsWidgets);
  });

  testWidgets('the chips switch target, and a running count restarts',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);
    await tapStage(tester, times: 5);

    await tester.tap(find.text('99'));
    await tester.pumpAndSettle();

    expect(find.text('/ 99'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('الهدف 99 — بدأنا من جديد'), findsOneWidget);
  });

  testWidgets('open counting shows the infinity target',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tester.tap(find.text('∞'));
    await tester.pumpAndSettle();

    // The chip and the counter both read the infinity sign.
    expect(find.text('∞'), findsNWidgets(2));
    expect(find.text('الهدف مفتوح'), findsOneWidget);
  });

  testWidgets('the picker switches dhikr and keeps each count',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);
    await tapStage(tester, times: 4);

    await tester.tap(pickerButton());
    await tester.pumpAndSettle();

    expect(find.text('الذكر'), findsOneWidget);
    expect(find.text('الْحَمْدُ لِلَّهِ'), findsOneWidget);

    await tester.tap(find.text('الْحَمْدُ لِلَّهِ'));
    await tester.pumpAndSettle();

    expect(find.text('تحميد'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('الْحَمْدُ لِلَّهِ'), findsOneWidget);

    // Back to the first dhikr: its count is still there.
    await tester.tap(pickerButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('سُبْحَانَ اللَّهِ').last);
    await tester.pumpAndSettle();

    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('muting is remembered', (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tester.tap(muteButton());
    await tester.pumpAndSettle();

    expect(find.text('الصوت مكتوم'), findsOneWidget);
    expect(await store.readString('sebha.muted'), '1');

    await tester.tap(unmuteButton());
    await tester.pumpAndSettle();

    expect(find.text('الصوت مفعّل'), findsOneWidget);
    expect(await store.readString('sebha.muted'), '0');
  });

  testWidgets('resetting offers a way back', (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);
    await tapStage(tester, times: 5);

    await tester.tap(resetButton());
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
    expect(find.text('تم التصفير'), findsOneWidget);

    await tester.tap(find.text('تراجع'));
    await tester.pumpAndSettle();

    expect(find.text('5'), findsOneWidget);
    expect(find.text('اضغط في أي مكان للتسبيح'), findsOneWidget);
  });

  testWidgets('resetting a zero counter says so', (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openTasbih(tester);

    await tester.tap(resetButton());
    await tester.pumpAndSettle();

    expect(find.text('العداد صفر بالفعل'), findsOneWidget);
    expect(find.text('تراجع'), findsNothing);
  });

  testWidgets('the count survives a restart', (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openTasbih(tester);
    await tapStage(tester, times: 3);

    await pumpSebhaApp(tester, store: store);
    await openTasbih(tester);

    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('a 99 strand and a 360 wide screen lay out without overflow',
      (WidgetTester tester) async {
    await pumpSebhaApp(
      tester,
      size: const Size(360, 780),
      stored: <String, String>{
        'sebha.v1':
            '{"dhikr":"subhan","target":99,"counts":{"subhan":41}}',
      },
    );
    await openTasbih(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('41'), findsOneWidget);
    expect(find.text('/ 99'), findsOneWidget);
    expect(find.text('سبحان الله وبحمده'), findsOneWidget);
  });
}
