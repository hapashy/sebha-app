import 'dart:io';

import 'package:flutter/services.dart' show FontLoader, rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/core/theme/app_colors.dart';
import 'package:sebha/features/sections/presentation/widgets/crown_art.dart';

/// A sheet of the crown at the stages of its count, so the drawing can be
/// looked at rather than guessed at.
///
///     SEBHA_GOLDENS=1 flutter test --update-goldens test/golden/crown_art_test.dart
final bool _enabled = Platform.environment['SEBHA_GOLDENS'] == '1';

Future<void> _loadFonts() async {
  final FontLoader cairo = FontLoader('Cairo');
  for (final String weight in <String>['Cairo-Regular', 'Cairo-Medium']) {
    cairo.addFont(rootBundle.load('assets/fonts/$weight.ttf'));
  }
  await cairo.load();
  final FontLoader amiri = FontLoader('Amiri')
    ..addFont(rootBundle.load('assets/fonts/Amiri-Regular.ttf'));
  await amiri.load();
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('the crown at four stages, and the row of seven', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(780, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: ColoredBox(
          color: AppColors.ink,
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: <Widget>[
                    for (final (double p, bool worn) in <(double, bool)>[
                      (0, false),
                      (0.35, false),
                      (0.7, false),
                      (1, true),
                    ])
                      Column(
                        children: <Widget>[
                          CrownArt(
                            stone: CrownTones.of(1),
                            progress: p,
                            worn: worn,
                            size: 150,
                          ),
                          Text(
                            worn ? 'مكتمل' : '${(p * 100).round()}%',
                            style: const TextStyle(
                              fontFamily: 'Cairo',
                              fontSize: 11,
                              color: AppColors.creamFaint,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                const CrownStrip(total: 7, current: 2, wornCount: 2),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    for (int i = 1; i <= 7; i++)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: Column(
                          children: <Widget>[
                            CrownArt(
                              stone: CrownTones.of(i),
                              progress: 1,
                              worn: true,
                              size: 92,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${i + 1}',
                              style: const TextStyle(
                                fontFamily: 'Cairo',
                                fontSize: 11,
                                color: AppColors.creamFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    await expectLater(
      find.byType(Column).first,
      matchesGoldenFile('goldens/crown-sheet.png'),
    );
  }, skip: !_enabled);
}
