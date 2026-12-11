import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_target.dart';
import 'package:sebha/features/sebha/domain/usecases/tap_count.dart';

import 'fakes.dart';

void main() {
  late FakeSebhaRepository repository;
  late TapCount tapCount;

  setUp(() {
    repository = FakeSebhaRepository();
    tapCount = TapCount(repository);
  });

  group('TapCount', () {
    test('counts one bead and saves it', () async {
      final TapCountResult result = await tapCount(stateWith());

      expect(result.state.count, 1);
      expect(result.completedTarget, isFalse);
      expect(result.completedFreeCycle, isFalse);
      expect(repository.saved, isNotNull);
      expect(repository.saved!.count, 1);
      expect(repository.saveCount, 1);
    });

    test('a 33 target completes on the 33rd bead and not before', () async {
      for (int i = 1; i <= 32; i++) {
        final TapCountResult result =
            await tapCount(stateWith(counts: <String, int>{'tasbih': i - 1}));
        expect(result.completedTarget, isFalse, reason: 'tap $i');
        expect(result.state.count, i);
      }

      final TapCountResult last =
          await tapCount(stateWith(counts: <String, int>{'tasbih': 32}));
      expect(last.state.count, 33);
      expect(last.completedTarget, isTrue);
    });

    test('a 99 target completes on the 99th bead', () async {
      final TapCountResult result = await tapCount(stateWith(
        count: 99,
        counts: <String, int>{'tasbih': 98},
      ));

      expect(result.state.count, 99);
      expect(result.completedTarget, isTrue);
    });

    test('a 100 target completes on the 100th bead', () async {
      final TapCountResult result = await tapCount(stateWith(
        count: 100,
        counts: <String, int>{'tasbih': 99},
      ));

      expect(result.state.count, 100);
      expect(result.completedTarget, isTrue);
    });

    test('a count of the owner’s own completes on its own number', () async {
      final TapCountResult result = await tapCount(stateWith(
        count: 7,
        counts: <String, int>{'tasbih': 6},
      ));

      expect(result.state.count, 7);
      expect(result.completedTarget, isTrue);
    });

    test('open counting never completes a target, it closes rounds of 33',
        () async {
      for (int i = 1; i <= 66; i++) {
        final TapCountResult result = await tapCount(stateWith(
          openCounting: true,
          counts: <String, int>{'tasbih': i - 1},
        ));

        expect(result.completedTarget, isFalse);
        expect(result.completedFreeCycle, i % 33 == 0, reason: 'tap $i');
        expect(result.state.count, i);
      }
    });

    test('each dhikr keeps its own count', () async {
      final TapCountResult result =
          await tapCount(stateWith(counts: <String, int>{'tasbih': 4, 'tahmid': 12}));

      expect(result.state.countFor('tasbih'), 5);
      expect(result.state.countFor('tahmid'), 12);
    });

    test('counting saves the whole state, not only the number', () async {
      final SebhaState state = stateWith(
        dhikr: 'salawat',
        count: 99,
        counts: <String, int>{'salawat': 7, 'tasbih': 3},
      );

      final TapCountResult result = await tapCount(state);

      expect(repository.saved!.dhikrId, 'salawat');
      expect(repository.saved!.target, SebhaTarget.fixed99);
      expect(repository.saved!.countFor('tasbih'), 3);
      expect(result.state.countFor('salawat'), 8);
    });
  });
}
