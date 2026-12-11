import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/core/storage/key_value_store.dart';
import 'package:sebha/features/sebha/presentation/widgets/app_buttons.dart';
import 'package:sebha/features/sebha/presentation/screens/adhkar_manager_screen.dart';
import 'package:sebha/features/sebha/presentation/widgets/app_icons.dart';

import 'pump_app.dart';

/// The list's settings screen: adding, editing, deleting and restoring.
void main() {
  Future<void> openManager(WidgetTester tester) async {
    await openTasbih(tester);
    await tester.tap(pickerButton());
    await tester.pumpAndSettle();
    await tester.tap(find.text('تخصيص الأذكار'));
    await tester.pumpAndSettle();
  }

  /// The manager's own back button, not the counter's behind it.
  Future<void> leaveManager(WidgetTester tester) async {
    await tester.tap(
      find.descendant(
        of: find.byType(AdhkarManagerScreen),
        matching: find.byType(IconTile),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the list opens with the seven shipped adhkar',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openManager(tester);

    expect(find.text('تخصيص الأذكار'), findsOneWidget);
    expect(find.byType(ReorderableListView), findsOneWidget);
    expect(find.byType(GripIcon), findsNWidgets(7));
    expect(find.text('إضافة ذكر'), findsOneWidget);
    expect(find.text('الأصل'), findsOneWidget);
  });

  testWidgets('a dhikr of the owner’s own is added and becomes the one counted',
      (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openManager(tester);

    await tester.tap(find.text('إضافة ذكر'));
    await tester.pumpAndSettle();

    expect(find.text('ذكر جديد'), findsOneWidget);
    await tester.enterText(find.byType(TextField).at(0), 'حولقة');
    await tester.enterText(
      find.byType(TextField).at(1),
      'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    );
    await tester.enterText(find.byType(TextField).at(2), '7');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.byType(GripIcon), findsNWidgets(8));
    expect(find.text('حولقة'), findsOneWidget);
    expect(find.text('العدد 7 · مخصّص · بدون تسجيل صوتي'), findsOneWidget);

    // It was written down with its own count and no clip.
    final String stored = (await store.readString('sebha.v1'))!;
    expect(stored, contains('"custom":true'));
    expect(stored, contains('"count":7'));
    expect(stored, contains('"audio":null'));

    // Back on the counter, the new dhikr is the one being counted.
    await leaveManager(tester);
    expect(find.text('لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ'), findsOneWidget);
    expect(find.text('/ 7'), findsOneWidget);
  });

  testWidgets('an empty name or a zero count is refused',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openManager(tester);

    await tester.tap(find.text('إضافة ذكر'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField).at(0), 'ذكر');
    await tester.enterText(find.byType(TextField).at(1), 'نص');
    await tester.enterText(find.byType(TextField).at(2), '0');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('العدد لازم يكون رقم أكبر من صفر'), findsOneWidget);
    expect(find.text('ذكر جديد'), findsOneWidget);
  });

  testWidgets('a dhikr is renamed and given a different count',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openManager(tester);

    await tester.tap(find.text('تعديل').first);
    await tester.pumpAndSettle();

    expect(find.text('تعديل الذكر'), findsOneWidget);
    // A shipped dhikr's words are not editable.
    expect(find.byType(TextField), findsNWidgets(2));

    await tester.enterText(find.byType(TextField).at(0), 'تسبيح الصبح');
    await tester.enterText(find.byType(TextField).at(1), '40');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('تسبيح الصبح'), findsOneWidget);
    expect(find.textContaining('العدد 40'), findsOneWidget);

    await leaveManager(tester);
    expect(find.text('/ 40'), findsOneWidget);
  });

  testWidgets('a dhikr the owner added is deleted, and «الأصل» brings the seven back',
      (WidgetTester tester) async {
    await pumpSebhaApp(tester);
    await openManager(tester);

    Future<void> addOwn() async {
      await tester.tap(find.text('إضافة ذكر'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField).at(0), 'حولقة');
      await tester.enterText(
        find.byType(TextField).at(1),
        'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
      );
      await tester.enterText(find.byType(TextField).at(2), '7');
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
    }

    await addOwn();
    expect(find.byType(GripIcon), findsNWidgets(8));
    // Only a dhikr of his own offers a delete.
    expect(find.text('حذف'), findsOneWidget);

    await tester.tap(find.text('حذف'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(GoldButton).last);
    await tester.pumpAndSettle();

    expect(find.byType(GripIcon), findsNWidgets(7));
    expect(find.text('حولقة'), findsNothing);

    // Adding one again and restoring the original list takes it away too.
    await addOwn();
    expect(find.byType(GripIcon), findsNWidgets(8));

    await tester.tap(find.text('الأصل'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(GoldButton).last);
    await tester.pumpAndSettle();

    expect(find.byType(GripIcon), findsNWidgets(7));
    expect(find.text('حولقة'), findsNothing);
    expect(find.text('تسبيح'), findsOneWidget);
  });

  testWidgets('the list survives a restart', (WidgetTester tester) async {
    final InMemoryKeyValueStore store = await pumpSebhaApp(tester);
    await openManager(tester);

    await tester.tap(find.text('إضافة ذكر'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'حولقة');
    await tester.enterText(
      find.byType(TextField).at(1),
      'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
    );
    await tester.enterText(find.byType(TextField).at(2), '7');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    await pumpSebhaApp(tester, store: store);
    await openManager(tester);

    expect(find.byType(GripIcon), findsNWidgets(8));
    expect(find.text('حولقة'), findsOneWidget);
  });
}
