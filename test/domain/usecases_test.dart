import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_target.dart';
import 'package:sebha/features/sebha/domain/usecases/change_target.dart';
import 'package:sebha/features/sebha/domain/usecases/reset_count.dart';
import 'package:sebha/features/sebha/domain/usecases/restore_state.dart';
import 'package:sebha/features/sebha/domain/usecases/select_dhikr.dart';
import 'package:sebha/features/sebha/domain/usecases/set_muted.dart';

import 'fakes.dart';

void main() {
  late FakeSebhaRepository repository;

  setUp(() {
    repository = FakeSebhaRepository();
  });

  group('ResetCount', () {
    test('clears the dhikr being counted and saves it', () async {
      final SebhaState next = await ResetCount(repository)(
        stateWith(counts: <String, int>{'tasbih': 17, 'tahmid': 9}),
      );

      expect(next.count, 0);
      expect(repository.saved!.count, 0);
    });

    test('leaves the other adhkar alone', () async {
      final SebhaState next = await ResetCount(repository)(
        stateWith(counts: <String, int>{'tasbih': 17, 'tahmid': 9}),
      );

      expect(next.countFor('tahmid'), 9);
    });
  });

  group('ChangeTarget', () {
    test('does nothing when the count is already the one in use', () async {
      final ChangeTargetResult? result =
          await ChangeTarget(repository)(stateWith(), SebhaTarget.fixed33);

      expect(result, isNull);
      expect(repository.saveCount, 0);
    });

    test('picking a number writes it into the dhikr on screen', () async {
      final ChangeTargetResult? result =
          await ChangeTarget(repository)(stateWith(), SebhaTarget.fixed99);

      expect(result!.state.library.entryFor('tasbih')!.count, 99);
      expect(result.state.target, SebhaTarget.fixed99);
      // The other dhikr keeps the count it had.
      expect(result.state.library.entryFor('tahmid')!.count, 33);
    });

    test('switching a running count restarts that dhikr', () async {
      final ChangeTargetResult? result = await ChangeTarget(repository)(
        stateWith(counts: <String, int>{'tasbih': 21, 'tahmid': 4}),
        SebhaTarget.fixed99,
      );

      expect(result, isNotNull);
      expect(result!.restarted, isTrue);
      expect(result.state.target, SebhaTarget.fixed99);
      expect(result.state.count, 0);
      expect(result.state.countFor('tahmid'), 4);
    });

    test('the count belongs to the dhikr, not to the app', () async {
      final ChangeTargetResult? result = await ChangeTarget(repository)(
        stateWith(dhikr: 'tahmid'),
        SebhaTarget.fixed100,
      );

      expect(result!.state.target, SebhaTarget.fixed100);
      expect(result.state.library.entryFor('tahmid')!.count, 100);
      // The other dhikr keeps the count it had.
      expect(result.state.library.entryFor('tasbih')!.count, 33);
    });

    test('switching from zero keeps the count at zero and does not restart',
        () async {
      final ChangeTargetResult? result = await ChangeTarget(repository)(
        stateWith(),
        SebhaTarget.fixed100,
      );

      expect(result!.restarted, isFalse);
      expect(result.state.count, 0);
      expect(result.state.target, SebhaTarget.fixed100);
    });

    test('open counting leaves the dhikr\'s own count alone', () async {
      final ChangeTargetResult? result =
          await ChangeTarget(repository)(stateWith(), SebhaTarget.freeTarget);

      expect(result!.state.target.isFree, isTrue);
      expect(result.state.target.beadCount, 33);
      expect(result.state.openCounting, isTrue);
      // Nothing was written into the dhikr: the stored count is still 33.
      expect(result.state.library.entryFor('tasbih')!.count, 33);
      expect(repository.saved!.library.entryFor('tasbih')!.count, 33);
    });

    test('picking a number while counting openly closes open counting',
        () async {
      final ChangeTargetResult? result = await ChangeTarget(repository)(
        stateWith(openCounting: true),
        SebhaTarget.fixed33,
      );

      expect(result, isNotNull);
      expect(result!.state.openCounting, isFalse);
      expect(result.state.target, SebhaTarget.fixed33);
    });
  });

  group('SelectDhikr', () {
    test('switches to a known dhikr and keeps its own count', () async {
      final SebhaState? next = await SelectDhikr(repository)(
        stateWith(counts: <String, int>{'tasbih': 11, 'tahmid': 6}),
        'tahmid',
      );

      expect(next!.dhikrId, 'tahmid');
      expect(next.count, 6);
      expect(next.countFor('tasbih'), 11);
    });

    test('refuses an id that is not in the list', () async {
      final SebhaState? next =
          await SelectDhikr(repository)(stateWith(), 'not-a-dhikr');

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });

    test('picking the dhikr already on screen changes nothing', () async {
      final SebhaState? next =
          await SelectDhikr(repository)(stateWith(), 'tasbih');

      expect(next, isNull);
    });
  });

  group('SetMuted', () {
    test('muting is saved', () async {
      final SebhaState next = await SetMuted(repository)(stateWith(), true);

      expect(next.muted, isTrue);
      expect(repository.saved!.muted, isTrue);
    });

    test('setting the value it already has writes nothing', () async {
      await SetMuted(repository)(stateWith(muted: true), true);

      expect(repository.saveCount, 0);
    });
  });

  group('RestoreState', () {
    test('puts back exactly what it is given', () async {
      final SebhaState snapshot = stateWith(
        counts: <String, int>{'tasbih': 33},
        muted: true,
      );

      await RestoreState(repository)(snapshot);

      expect(repository.saved, snapshot);
    });
  });
}
