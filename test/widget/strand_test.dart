import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/features/sebha/presentation/strand/strand_view.dart';

/// The strand as a widget: the stones have to follow the count they are given.
void main() {
  Future<void> pumpStrand(WidgetTester tester, int beads, int progress) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: StrandView(beadCount: beads, progress: progress),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a single stone draws without reaching past the strand',
      (WidgetTester tester) async {
    await pumpStrand(tester, 1, 0);
    expect(tester.takeException(), isNull);

    await pumpStrand(tester, 1, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the strand follows a change of count', (WidgetTester tester) async {
    await pumpStrand(tester, 1, 0);
    await pumpStrand(tester, 3, 1);
    expect(tester.takeException(), isNull);

    await pumpStrand(tester, 33, 5);
    expect(tester.takeException(), isNull);

    await pumpStrand(tester, 100, 60);
    expect(tester.takeException(), isNull);
  });
}
