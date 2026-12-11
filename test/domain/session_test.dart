import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_item.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';
import 'package:sebha/features/sections/domain/usecases/move_session.dart';
import 'package:sebha/features/sections/domain/usecases/reset_session.dart';
import 'package:sebha/features/sections/domain/usecases/tap_session.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';

import 'fakes.dart';

void main() {
  late FakeSebhaRepository repository;

  setUp(() {
    repository = FakeSebhaRepository();
  });

  AdhkarItem item(int order, int count) => AdhkarItem(
        id: 'item-$order',
        order: order,
        text: 'نص البند $order',
        count: count,
        source: 'حصن المسلم — البند $order',
      );

  AdhkarCategory section(List<int> counts, {String id = 'morning'}) =>
      AdhkarCategory(
        id: id,
        name: 'أذكار الصباح',
        items: <AdhkarItem>[
          for (int i = 0; i < counts.length; i++) item(i + 1, counts[i]),
        ],
      );

  SessionProgress progressOf(SebhaState state, String id) =>
      state.sessions[id]!;

  group('TapSession', () {
    test('one tap writes the count and saves the record', () async {
      final AdhkarCategory morning = section(<int>[3, 1]);
      final TapSessionResult result =
          await TapSession(repository)(stateWith(), morning);

      expect(result.itemCompleted, isFalse);
      expect(result.sessionCompleted, isFalse);
      expect(progressOf(result.state, 'morning').index, 0);
      expect(progressOf(result.state, 'morning').count, 1);
      expect(repository.saveCount, 1);
      expect(repository.saved!.sessions['morning']!.count, 1);
    });

    test('the item moves on when it reaches its own number', () async {
      final AdhkarCategory morning = section(<int>[3, 1]);
      SebhaState state = stateWith();

      state = (await TapSession(repository)(state, morning)).state;
      state = (await TapSession(repository)(state, morning)).state;
      final TapSessionResult third =
          await TapSession(repository)(state, morning);

      expect(third.itemCompleted, isTrue);
      expect(third.sessionCompleted, isFalse);
      // The next item starts at zero, not at the number just finished.
      expect(progressOf(third.state, 'morning').index, 1);
      expect(progressOf(third.state, 'morning').count, 0);
    });

    test('the last item leaves the section finished, not wrapped round',
        () async {
      final AdhkarCategory morning = section(<int>[1]);
      final TapSessionResult result =
          await TapSession(repository)(stateWith(), morning);

      expect(result.itemCompleted, isTrue);
      expect(result.sessionCompleted, isTrue);
      expect(progressOf(result.state, 'morning').index, 1);
      expect(progressOf(result.state, 'morning').isDone(morning), isTrue);
    });

    test('a finished section does not count any further', () async {
      final AdhkarCategory morning = section(<int>[1]);
      final SebhaState done = stateWith(sessions: <String, SessionProgress>{
        'morning': const SessionProgress(
          categoryId: 'morning',
          index: 1,
          count: 0,
        ),
      });

      final TapSessionResult result =
          await TapSession(repository)(done, morning);

      expect(result.itemCompleted, isFalse);
      expect(result.sessionCompleted, isTrue);
      expect(result.state, done);
      expect(repository.saveCount, 0);
    });

    test('one section moves without touching the other', () async {
      final AdhkarCategory morning = section(<int>[3]);
      final SebhaState start =
          stateWith(sessions: <String, SessionProgress>{
        'evening': const SessionProgress(
          categoryId: 'evening',
          index: 0,
          count: 1,
        ),
      });

      final TapSessionResult result =
          await TapSession(repository)(start, morning);

      expect(progressOf(result.state, 'morning').count, 1);
      expect(progressOf(result.state, 'evening').count, 1);
      // The counter's own counts are untouched.
      expect(result.state.counts, start.counts);
    });

    test('the counter state travels with the section progress', () async {
      final AdhkarCategory morning = section(<int>[3]);
      final SebhaState start =
          stateWith(counts: <String, int>{'tasbih': 12}, muted: true);

      final TapSessionResult result =
          await TapSession(repository)(start, morning);

      expect(result.state.countFor('tasbih'), 12);
      expect(result.state.muted, isTrue);
      expect(result.state.dhikrId, start.dhikrId);
    });
  });

  group('MoveSession', () {
    test('skips to another item and starts its count at zero', () async {
      final AdhkarCategory morning = section(<int>[3, 3, 3]);
      final SebhaState start =
          stateWith(sessions: <String, SessionProgress>{
        'morning': const SessionProgress(
          categoryId: 'morning',
          index: 0,
          count: 2,
        ),
      });

      final SebhaState? next =
          await MoveSession(repository)(start, morning, 2);

      expect(progressOf(next!, 'morning').index, 2);
      expect(progressOf(next, 'morning').count, 0);
    });

    test('refuses an index outside the section', () async {
      final AdhkarCategory morning = section(<int>[3]);

      expect(await MoveSession(repository)(stateWith(), morning, 1), isNull);
      expect(await MoveSession(repository)(stateWith(), morning, -1), isNull);
      expect(repository.saveCount, 0);
    });

    test('does nothing when it is already there and at zero', () async {
      final AdhkarCategory morning = section(<int>[3, 3]);
      final SebhaState start =
          stateWith(sessions: <String, SessionProgress>{
        'morning': const SessionProgress(
          categoryId: 'morning',
          index: 1,
          count: 0,
        ),
      });

      expect(await MoveSession(repository)(start, morning, 1), isNull);
      expect(repository.saveCount, 0);
    });
  });

  group('ResetSession', () {
    test('starts the section over from its first item', () async {
      final AdhkarCategory morning = section(<int>[3, 3]);
      final SebhaState start =
          stateWith(sessions: <String, SessionProgress>{
        'morning': const SessionProgress(
          categoryId: 'morning',
          index: 1,
          count: 2,
        ),
      });

      final SebhaState? next = await ResetSession(repository)(start, morning);

      expect(progressOf(next!, 'morning'), SessionProgress.start('morning'));
    });

    test('a finished section starts again', () async {
      final AdhkarCategory morning = section(<int>[1]);
      final SebhaState done =
          stateWith(sessions: <String, SessionProgress>{
        'morning': const SessionProgress(
          categoryId: 'morning',
          index: 1,
          count: 0,
        ),
      });

      final SebhaState? next = await ResetSession(repository)(done, morning);

      expect(progressOf(next!, 'morning').isDone(morning), isFalse);
      expect(progressOf(next, 'morning').index, 0);
    });

    test('does nothing when the section is already at its start', () async {
      final AdhkarCategory morning = section(<int>[1]);

      expect(await ResetSession(repository)(stateWith(), morning), isNull);
      expect(repository.saveCount, 0);
    });
  });

  group('SessionProgress', () {
    test('reads and writes the shape the record keeps', () {
      const SessionProgress progress = SessionProgress(
        categoryId: 'morning',
        index: 3,
        count: 5,
      );

      expect(progress.toJson(), <String, Object?>{'index': 3, 'count': 5});
      expect(
        SessionProgress.tryParse('morning', <String, Object?>{
          'index': 3,
          'count': 5,
        }),
        progress,
      );
    });

    test('a stored count that is not usable falls back to zero', () {
      final SessionProgress? progress = SessionProgress.tryParse(
        'morning',
        <String, Object?>{'index': '2', 'count': 'nope'},
      );

      expect(progress!.index, 2);
      expect(progress.count, 0);
    });

    test('an entry with no usable index is dropped', () {
      expect(SessionProgress.tryParse('morning', null), isNull);
      expect(SessionProgress.tryParse('morning', <String, Object?>{}), isNull);
      expect(
        SessionProgress.tryParse('morning', <String, Object?>{'index': -1}),
        isNull,
      );
      expect(SessionProgress.tryParse('morning', 'x'), isNull);
    });

    test('the items finished are the ones before the current one', () {
      final AdhkarCategory morning = section(<int>[1, 1, 1]);

      expect(SessionProgress.start('morning').doneCount(morning), 0);
      expect(
        const SessionProgress(categoryId: 'morning', index: 2, count: 1)
            .doneCount(morning),
        2,
      );
      expect(
        const SessionProgress(categoryId: 'morning', index: 9, count: 0)
            .doneCount(morning),
        3,
      );
    });
  });
}
