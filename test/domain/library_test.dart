import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'package:sebha/features/sebha/domain/entities/dhikr_entry.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_library.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_target.dart';
import 'package:sebha/features/sebha/domain/repositories/dhikr_repository.dart';
import 'package:sebha/features/sebha/domain/usecases/add_dhikr.dart';
import 'package:sebha/features/sebha/domain/usecases/delete_dhikr.dart';
import 'package:sebha/features/sebha/domain/usecases/reorder_dhikr.dart';
import 'package:sebha/features/sebha/domain/usecases/reset_library.dart';
import 'package:sebha/features/sebha/domain/usecases/update_dhikr.dart';

import 'fakes.dart';

void main() {
  late FakeSebhaRepository repository;
  late DhikrRepository dhikrs;

  setUp(() {
    repository = FakeSebhaRepository();
    dhikrs = DhikrRepositoryImpl();
  });

  /// The seven, plus one of his own at the end, selected on it.
  SebhaState withCustomSelected() => stateWith(
        dhikr: 'custom-1',
        counts: <String, int>{'tasbih': 11, 'custom-1': 3},
        library: shippedLibrary(countsFor: <String, int>{'tasbih': 40}).add(
          customEntry(),
        ),
      );

  SebhaState onlyOneDhikr() => SebhaState(
        library: SebhaLibrary(<DhikrEntry>[customEntry()]),
        dhikrId: 'custom-1',
        counts: <String, int>{'custom-1': 4},
        muted: false,
      );

  group('AddDhikr', () {
    test('adds the dhikr at the end and switches to it', () async {
      final AddDhikrResult result = await AddDhikr(repository)(
        stateWith(counts: <String, int>{'tasbih': 3}),
        name: ' لا حول ولا قوة ',
        text: ' لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ ',
        count: 7,
        idFactory: () => 'custom-1',
      );

      expect(result.addedId, 'custom-1');
      expect(result.state.library.entries.length, 8);
      expect(result.state.library.entries.last.id, 'custom-1');
      expect(result.state.dhikrId, 'custom-1');
      expect(result.state.target.count, 7);
      expect(result.state.countFor('tasbih'), 3);
      expect(repository.saved!.library.entries.length, 8);
      expect(repository.saved!.library.entryFor('custom-1')!.count, 7);
    });

    test('the words and the name are trimmed', () async {
      final AddDhikrResult result = await AddDhikr(repository)(
        stateWith(),
        name: '  استغفار  ',
        text: '  أَسْتَغْفِرُ اللَّهَ  ',
        count: 33,
        idFactory: () => 'custom-2',
      );

      final DhikrEntry added = result.state.library.entryFor('custom-2')!;
      expect(added.dhikr.name, 'استغفار');
      expect(added.dhikr.text, 'أَسْتَغْفِرُ اللَّهَ');
      expect(added.dhikr.isCustom, isTrue);
      // A dhikr the owner added has no recording, and no TTS is generated.
      expect(added.dhikr.audioAsset, isNull);
      expect(result.state.count, 0);
    });

    test('refuses an empty name', () async {
      final AddDhikrResult result = await AddDhikr(repository)(
        stateWith(),
        name: '   ',
        text: 'ذكر',
        count: 33,
      );

      expect(result.addedId, isNull);
      expect(repository.saveCount, 0);
    });

    test('refuses empty words', () async {
      final AddDhikrResult result = await AddDhikr(repository)(
        stateWith(),
        name: 'ذكر',
        text: '  ',
        count: 33,
      );

      expect(result.addedId, isNull);
      expect(repository.saveCount, 0);
    });

    test('refuses a count that is not a positive number', () async {
      final AddDhikrResult result = await AddDhikr(repository)(
        stateWith(),
        name: 'ذكر',
        text: 'نص',
        count: 0,
      );

      expect(result.addedId, isNull);
      expect(repository.saveCount, 0);
    });

    test('a generated id starts with c and never collides with a shipped one',
        () async {
      final AddDhikrResult first = await AddDhikr(repository)(
        stateWith(),
        name: 'أ',
        text: 'أ',
        count: 33,
      );

      expect(first.addedId, startsWith('c'));
      expect(dhikrs.contains(first.addedId!), isFalse);
      expect(first.addedId!.length, greaterThan(3));
    });
  });

  group('UpdateDhikr', () {
    test('renames a shipped dhikr and keeps its words', () async {
      final SebhaState? next = await UpdateDhikr(repository)(
        stateWith(),
        dhikrId: 'tasbih',
        name: 'تسبيح الصبح',
      );

      final DhikrEntry entry = next!.library.entryFor('tasbih')!;
      expect(entry.dhikr.name, 'تسبيح الصبح');
      expect(entry.dhikr.text, 'سُبْحَانَ اللَّهِ');
      expect(repository.saved!.library.entryFor('tasbih')!.dhikr.name,
          'تسبيح الصبح');
    });

    test('changes the count of a dhikr and leaves a running count alone',
        () async {
      final SebhaState? next = await UpdateDhikr(repository)(
        stateWith(counts: <String, int>{'tasbih': 9}),
        dhikrId: 'tasbih',
        count: 12,
      );

      expect(next!.library.entryFor('tasbih')!.count, 12);
      expect(next.count, 9);
    });

    test('refuses a count below one', () async {
      final SebhaState? next = await UpdateDhikr(repository)(
        stateWith(),
        dhikrId: 'tasbih',
        count: 0,
      );

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });

    test('corrects the words of a dhikr the owner added', () async {
      final SebhaState withOwn = (await AddDhikr(repository)(
        stateWith(),
        name: 'ذكر',
        text: 'نص',
        count: 33,
        idFactory: () => 'custom-9',
      ))
          .state;

      final SebhaState? next = await UpdateDhikr(repository)(
        withOwn,
        dhikrId: 'custom-9',
        text: 'نص مصحّح',
      );

      expect(next!.library.entryFor('custom-9')!.dhikr.text, 'نص مصحّح');
    });

    test('does not rewrite the words of a shipped dhikr', () async {
      final SebhaState? next = await UpdateDhikr(repository)(
        stateWith(),
        dhikrId: 'tasbih',
        text: 'كلام آخر',
      );

      expect(next, isNull);
    });

    test('returns null when nothing changed', () async {
      final SebhaState? next = await UpdateDhikr(repository)(
        stateWith(),
        dhikrId: 'tasbih',
        name: 'تسبيح',
        count: 33,
      );

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });
  });

  group('DeleteDhikr', () {
    test('removes a dhikr the owner added and its count', () async {
      final SebhaState? next =
          await DeleteDhikr(repository)(withCustomSelected(), 'custom-1');

      expect(next!.library.contains('custom-1'), isFalse);
      expect(next.counts.containsKey('custom-1'), isFalse);
      expect(next.countFor('tasbih'), 11);
      expect(next.library.entries.length, 7);
    });

    test('refuses to delete one of the shipped seven', () async {
      final SebhaState? next =
          await DeleteDhikr(repository)(withCustomSelected(), 'tahmid');

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });

    test('falls back to the first dhikr when the selected one is deleted',
        () async {
      final SebhaState? next =
          await DeleteDhikr(repository)(withCustomSelected(), 'custom-1');

      expect(next!.dhikrId, dhikrs.first.id);
      expect(next.target, SebhaTarget.fixed(40));
    });

    test('keeps the last dhikr in place', () async {
      final SebhaState? next =
          await DeleteDhikr(repository)(onlyOneDhikr(), 'custom-1');

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });
  });

  group('ReorderDhikr', () {
    test('moves a dhikr to the front', () async {
      final SebhaState? next =
          await ReorderDhikr(repository)(stateWith(), oldIndex: 3, newIndex: 0);

      expect(next!.library.ids.first, 'tahlil');
      expect(next.library.entries.length, 7);
    });

    test('moves a dhikr to the end', () async {
      final SebhaState? next =
          await ReorderDhikr(repository)(stateWith(), oldIndex: 0, newIndex: 6);

      expect(next!.library.ids.last, 'tasbih');
    });

    test('rewrites the order and nothing else', () async {
      final SebhaState state =
          stateWith(counts: <String, int>{'tahlil': 5});
      final SebhaState? next =
          await ReorderDhikr(repository)(state, oldIndex: 3, newIndex: 0);

      expect(next!.library.ids.first, 'tahlil');
      expect(next.countFor('tahlil'), 5);
      // Every count a dhikr carries travels with it.
      expect(next.library.entryFor('tasbih')!.count, 33);
      expect(next.dhikrId, state.dhikrId);
    });

    test('returns null when the order does not change', () async {
      final SebhaState? next =
          await ReorderDhikr(repository)(stateWith(), oldIndex: 2, newIndex: 2);

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });

    test('SebhaLibrary.move puts the entry at the final index', () {
      final SebhaLibrary library =
          SebhaLibrary.fromCatalog(dhikrs.all).move(1, 4);

      expect(library.ids, <String>[
        'tasbih',
        'takbir',
        'tahlil',
        'salawat',
        'tahmid',
        'istighfar',
        'subhan',
      ]);
    });

    test('an index outside the list leaves the order alone', () {
      final SebhaLibrary library = SebhaLibrary.fromCatalog(dhikrs.all);

      expect(library.move(9, 0), library);
    });
  });

  group('ResetLibrary', () {
    test('brings back the seven, dropping what was added', () async {
      final SebhaState? next =
          await ResetLibrary(repository, dhikrs)(withCustomSelected());

      expect(next!.library.ids, <String>[
        'tasbih',
        'tahmid',
        'takbir',
        'tahlil',
        'salawat',
        'istighfar',
        'subhan',
      ]);
      // The count each shipped dhikr carries is kept.
      expect(next.library.entryFor('tasbih')!.count, 40);
      expect(next.library.entryFor('tahmid')!.count, 33);
      // The running counts are not touched.
      expect(next.countFor('tasbih'), 11);
      // The count of a dhikr that no longer exists goes with it.
      expect(next.counts.containsKey('custom-1'), isFalse);
    });

    test('the selected dhikr falling back to the first counts to its own number',
        () async {
      final SebhaState? next =
          await ResetLibrary(repository, dhikrs)(withCustomSelected());

      expect(next!.dhikrId, 'tasbih');
      expect(next.target, SebhaTarget.fixed(40));
      expect(next.openCounting, isFalse);
    });

    test('a shipped dhikr on screen keeps its place', () async {
      final SebhaState state = stateWith(
        dhikr: 'takbir',
        library: shippedLibrary().add(customEntry()),
      );

      final SebhaState? next = await ResetLibrary(repository, dhikrs)(state);

      expect(next!.dhikrId, 'takbir');
      expect(next.library.contains('custom-1'), isFalse);
    });

    test('returns null when the list is already the original one', () async {
      final SebhaState? next =
          await ResetLibrary(repository, dhikrs)(stateWith());

      expect(next, isNull);
      expect(repository.saveCount, 0);
    });
  });
}
