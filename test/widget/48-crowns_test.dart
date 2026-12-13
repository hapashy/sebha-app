import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/core/constants/app_strings.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_item.dart';
import 'package:sebha/features/sections/presentation/widgets/crown_art.dart';

import 'pump_app.dart';

/// «التيجان السبعة»: the card on the list, the crown of the item being said,
/// and the seven worn at the end.
void main() {
  AdhkarCategory crowns({List<int> counts = const <int>[2, 1]}) =>
      AdhkarCategory(
        id: AppStrings.crownsId,
        name: AppStrings.sectionCrowns,
        items: <AdhkarItem>[
          for (int i = 0; i < counts.length; i++)
            AdhkarItem(
              id: 'crown-${i + 1}',
              order: i + 1,
              name: 'تاج ${i + 1}',
              text: 'ذكر التاج ${i + 1}',
              count: counts[i],
              source: 'البخاري ٦٤٠٣',
              unit: 'تاج',
            ),
        ],
      );

  Future<void> openCrowns(
    WidgetTester tester, {
    AdhkarCategory? section,
  }) async {
    await pumpSebhaApp(
      tester,
      categories: <AdhkarCategory>[section ?? crowns()],
    );
    await tester.tap(find.text(AppStrings.sectionCrowns));
    await tester.pumpAndSettle();
  }

  testWidgets('the crowns are on the list, with their own mark', (
    WidgetTester tester,
  ) async {
    await pumpSebhaApp(tester, categories: <AdhkarCategory>[crowns()]);

    expect(find.text(AppStrings.sectionCrowns), findsOneWidget);
    expect(find.byType(CrownGlyph), findsOneWidget);
    expect(find.textContaining(AppStrings.sectionCrownsNote), findsOneWidget);
    expect(find.textContaining('0 من 2'), findsOneWidget);
  });

  testWidgets('a crown opens on its own name, its words and its number', (
    WidgetTester tester,
  ) async {
    await openCrowns(tester);

    expect(find.text('تاج 1'), findsOneWidget);
    expect(find.text('ذكر التاج 1'), findsOneWidget);
    expect(find.text('/ 2'), findsOneWidget);
    expect(find.text('1 / 2'), findsOneWidget);
    // The seven sit in a row above the crown; here the fixture has two.
    expect(find.byType(CrownStrip), findsOneWidget);
    expect(find.byType(CrownStage), findsOneWidget);
  });

  testWidgets('counting a crown to its number moves to the next one', (
    WidgetTester tester,
  ) async {
    await openCrowns(tester);

    for (int i = 0; i < 2; i++) {
      await tester.tap(find.text('ذكر التاج 1'));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();

    expect(find.text('تاج 2'), findsOneWidget);
    expect(find.text('2 / 2'), findsOneWidget);
  });

  testWidgets('the last crown leaves the seven worn', (
    WidgetTester tester,
  ) async {
    await openCrowns(tester);

    for (int i = 0; i < 3; i++) {
      await tester.tap(find.textContaining('ذكر التاج'));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await tester.pumpAndSettle();

    expect(find.text(AppStrings.crownWorn), findsOneWidget);
    expect(find.text(AppStrings.crownsDoneTitle), findsOneWidget);
    expect(find.text(AppStrings.startOver), findsOneWidget);
  });

  test('a crown with no count is never counted', () {
    expect(crownFraction(0, 100), 0);
    expect(crownFraction(50, 100), 0.5);
    expect(crownFraction(120, 100), 1);
    expect(crownFraction(1, 0), 0);
  });
}
