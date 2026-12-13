import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/features/sebha/data/models/sebha_snapshot_model.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'package:sebha/features/sebha/domain/entities/dhikr.dart';
import 'package:sebha/features/sebha/domain/entities/dhikr_entry.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_library.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/presentation/screens/adhkar_manager_screen.dart';
import 'package:sebha/core/constants/app_strings.dart';
import 'package:sebha/features/reminders/presentation/screens/reminders_sheet.dart';
import 'package:sebha/features/sebha/presentation/screens/sebha_screen.dart';
import 'package:sebha/features/sections/data/repositories/adhkar_content_repository_impl.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';
import 'package:sebha/features/sections/presentation/screens/category_screen.dart';
import 'package:sebha/features/sections/presentation/screens/sections_screen.dart';

import '../widget/pump_app.dart';

/// Renders the screen to PNG so the strand and the settings screen can be
/// looked at, not just tested.
///
/// Skipped in a normal run, because a golden is a picture of one machine's
/// rasteriser. Generate or refresh them with:
///
///     SEBHA_GOLDENS=1 flutter test --update-goldens test/golden
final bool _enabled = Platform.environment['SEBHA_GOLDENS'] == '1';

Future<void> _loadFonts() async {
  final FontLoader cairo = FontLoader('Cairo');
  for (final String weight in <String>[
    'Cairo-Light',
    'Cairo-Regular',
    'Cairo-Medium',
    'Cairo-SemiBold',
    'Cairo-Bold',
  ]) {
    cairo.addFont(rootBundle.load('assets/fonts/$weight.ttf'));
  }
  await cairo.load();

  final FontLoader amiri = FontLoader('Amiri')
    ..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'))
    ..addFont(rootBundle.load('assets/fonts/Amiri-Bold.ttf'));
  await amiri.load();
}

/// A record with the seven shipped adhkar and one of his own at the end, so a
/// screenshot shows the list full and scrolled.
String _eightAdhkar() {
  final DhikrRepositoryImpl dhikrs = DhikrRepositoryImpl();
  final SebhaLibrary library = SebhaLibrary.fromCatalog(dhikrs.all).add(
    DhikrEntry(
      dhikr: const Dhikr(
        id: 'custom-1',
        name: 'حولقة',
        text: 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
        unit: 'حولقة',
        isCustom: true,
      ),
      count: 7,
    ),
  );
  final SebhaState state = SebhaState(
    library: library,
    dhikrId: 'tasbih',
    counts: const <String, int>{'tasbih': 8, 'custom-1': 3},
    muted: false,
  );
  return jsonEncode(SebhaSnapshotModel.fromState(state).toJson());
}

Future<void> _openManager(WidgetTester tester, Size size) async {
  await pumpSebhaApp(
    tester,
    size: size,
    stored: <String, String>{'sebha.v1': _eightAdhkar()},
  );
  await openTasbih(tester);
  await tester.tap(pickerButton());
  await tester.pumpAndSettle();
  await tester.tap(find.text('تخصيص الأذكار'));
  await tester.pumpAndSettle();
}

/// The real sections, so a screenshot shows the text the app ships.
List<AdhkarCategory>? _categories;

Future<void> _loadSections() async {
  _categories = await AdhkarContentRepositoryImpl().categories();
}

void main() {
  setUpAll(() async {
    await _loadFonts();
    await _loadSections();
  });

  testWidgets(
    '390 wide, 33 stones, eight counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8}}',
        },
      );
      await openTasbih(tester);
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-390-33.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    '390 wide, 99 stones, forty one counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tahlil","target":99,"counts":{"tahlil":41}}',
        },
      );
      await openTasbih(tester);
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-390-99.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    '360 wide, 33 stones, eight counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(360, 780),
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8}}',
        },
      );
      await openTasbih(tester);
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-360-33.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    '360 wide, 99 stones, forty one counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(360, 780),
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tahlil","target":99,"counts":{"tahlil":41}}',
        },
      );
      await openTasbih(tester);
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-360-99.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the picker, open',
    (WidgetTester tester) async {
      await pumpSebhaApp(tester, size: const Size(390, 844));
      await openTasbih(tester);
      await tester.tap(pickerButton());
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-picker.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the completion card',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        stored: <String, String>{
          'sebha.v1':
              '{"dhikr":"salawat","target":33,"counts":{"salawat":32}}',
        },
      );
      await openTasbih(tester);
      await tester.tap(find.byType(SebhaScreen));
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(SebhaScreen),
        matchesGoldenFile('goldens/sebha-completion.png'),
      );
    },
    skip: !_enabled,
  );

  // What the app opens on, and a section being read.

  testWidgets(
    'the sections at 390',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
      );
      await expectLater(
        find.byType(SectionsScreen),
        matchesGoldenFile('goldens/sebha-sections-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the sections at 360',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(360, 780),
        categories: _categories,
      );
      await expectLater(
        find.byType(SectionsScreen),
        matchesGoldenFile('goldens/sebha-sections-360.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the morning section at 390, first item',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
      );
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-morning-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the morning section at 390, the seven-times item part counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
              '"sessions":{"morning":{"index":8,"count":2}}}',
        },
      );
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-morning-item9-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the morning section at 360, the hundred-times item',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(360, 780),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
              '"sessions":{"morning":{"index":16,"count":41}}}',
        },
      );
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-morning-360.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the evening section at 390, its own wording',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
              '"sessions":{"evening":{"index":6,"count":0}}}',
        },
      );
      await tester.tap(find.text('أذكار المساء'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-evening-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'a finished section',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
              '"sessions":{"morning":{"index":24,"count":0}}}',
        },
      );
      await tester.tap(find.text('أذكار الصباح'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-morning-done-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the reminder settings, the morning one on',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1': '{"dhikr":"tasbih","target":33,"counts":{},'
              '"reminders":{"morning":{"enabled":true,"time":"05:40",'
              '"category":"morning"},"evening":{"enabled":false,'
              '"time":"19:15","category":"evening"}}}',
        },
      );
      await tester.tap(find.text('التذكير'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/sebha-reminders-390.png'),
      );
    },
    skip: !_enabled,
  );

  // The settings screen, at both widths, at the top of the list and scrolled to
  // the end, with eight adhkar so the list fills the space it is given.

  testWidgets(
    'the list settings at 390, eight adhkar, top of the list',
    (WidgetTester tester) async {
      await _openManager(tester, const Size(390, 844));
      await expectLater(
        find.byType(AdhkarManagerScreen),
        matchesGoldenFile('goldens/sebha-manager-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the list settings at 390, scrolled to the last row',
    (WidgetTester tester) async {
      await _openManager(tester, const Size(390, 844));
      await tester.drag(
        find.byType(ReorderableListView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(AdhkarManagerScreen),
        matchesGoldenFile('goldens/sebha-manager-390-bottom.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the list settings at 360, eight adhkar, top of the list',
    (WidgetTester tester) async {
      await _openManager(tester, const Size(360, 780));
      await expectLater(
        find.byType(AdhkarManagerScreen),
        matchesGoldenFile('goldens/sebha-manager-360.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the list settings at 360, scrolled to the last row',
    (WidgetTester tester) async {
      await _openManager(tester, const Size(360, 780));
      await tester.drag(
        find.byType(ReorderableListView),
        const Offset(0, -600),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(AdhkarManagerScreen),
        matchesGoldenFile('goldens/sebha-manager-360-bottom.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the notification settings at 390',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
      );
      await tester.tap(find.text(AppStrings.reminders));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(RemindersSheet),
        matchesGoldenFile('goldens/sebha-reminders-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the add form',
    (WidgetTester tester) async {
      await _openManager(tester, const Size(390, 844));
      await tester.tap(find.text('إضافة ذكر'));
      await tester.pumpAndSettle();
      // The form is its own route, so the whole app is what gets rendered.
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/sebha-add-form.png'),
      );
    },
    skip: !_enabled,
  );

  // «التيجان السبعة»: the card on the sections screen, a crown being said, and
  // the seven worn.

  testWidgets(
    'the crowns, first crown',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
      );
      await tester.tap(find.text('التيجان السبعة'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-crowns-390.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the crowns, fourth crown, two counted',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1':
              '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8},'
                  '"sessions":{"crowns":{"index":3,"count":2}}}',
        },
      );
      await tester.tap(find.text('التيجان السبعة'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-crowns-390-fourth.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the crowns, all seven worn',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(390, 844),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1':
              '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8},'
                  '"sessions":{"crowns":{"index":7,"count":0}}}',
        },
      );
      await tester.tap(find.text('التيجان السبعة'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-crowns-390-done.png'),
      );
    },
    skip: !_enabled,
  );

  testWidgets(
    'the crowns at 360, the longest crown',
    (WidgetTester tester) async {
      await pumpSebhaApp(
        tester,
        size: const Size(360, 780),
        categories: _categories,
        stored: <String, String>{
          'sebha.v1':
              '{"dhikr":"tasbih","target":33,"counts":{"tasbih":8},'
                  '"sessions":{"crowns":{"index":3,"count":0}}}',
        },
      );
      await tester.tap(find.text('التيجان السبعة'));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(CategoryScreen),
        matchesGoldenFile('goldens/sebha-crowns-360-long.png'),
      );
    },
    skip: !_enabled,
  );
}
