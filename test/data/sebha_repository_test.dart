import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/core/storage/key_value_store.dart';
import 'package:sebha/features/sebha/data/datasources/sebha_local_datasource.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'package:sebha/features/sebha/data/repositories/sebha_repository_impl.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_library.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_target.dart';
import 'package:sebha/features/sebha/domain/repositories/dhikr_repository.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';

void main() {
  late InMemoryKeyValueStore store;
  late DhikrRepository dhikrs;
  late SebhaRepository repository;

  setUp(() {
    store = InMemoryKeyValueStore();
    dhikrs = DhikrRepositoryImpl();
    repository = SebhaRepositoryImpl(SebhaLocalDataSource(store), dhikrs);
  });

  SebhaState shipped({
    String dhikrId = 'tasbih',
    int count = 33,
    bool openCounting = false,
    Map<String, int> counts = const <String, int>{},
    bool muted = false,
  }) =>
      SebhaState(
        library: SebhaLibrary.fromCatalog(dhikrs.all, count: count),
        dhikrId: dhikrId,
        counts: counts,
        muted: muted,
        openCounting: openCounting,
      );

  Future<Map<String, Object?>> storedJson() async =>
      jsonDecode((await store.readString('sebha.v1'))!) as Map<String, Object?>;

  group('persistence contract', () {
    test('a saved state loads back unchanged', () async {
      final SebhaState saved = shipped(
        dhikrId: 'tahmid',
        count: 99,
        counts: <String, int>{'tahmid': 12, 'tasbih': 4},
        muted: true,
      );

      await repository.save(saved);
      final SebhaState loaded = await repository.load();

      expect(loaded, saved);
    });

    test('writes the keys and the fields the web app already reads', () async {
      await repository.save(shipped(
        dhikrId: 'salawat',
        counts: <String, int>{'salawat': 3},
        muted: true,
      ));

      expect(await store.readString('sebha.muted'), '1');
      final Map<String, Object?> json = await storedJson();
      expect(json['dhikr'], 'salawat');
      // The web app writes the target as a number, and `free` as a word.
      expect(json['target'], 33);
      expect(json['counts'], <String, Object?>{'salawat': 3});
    });

    test('writes the list as {id, text, count, custom, audio}', () async {
      await repository.save(shipped(count: 99));

      final List<Object?> adhkar = (await storedJson())['adhkar']! as List<Object?>;
      expect(adhkar, hasLength(7));

      final Map<String, Object?> first = adhkar.first! as Map<String, Object?>;
      expect(first['id'], 'tasbih');
      expect(first['text'], 'سُبْحَانَ اللَّهِ');
      // The count is a number that belongs to the dhikr, never the word free.
      expect(first['count'], 99);
      expect(first['custom'], isFalse);
      expect(first['audio'], 'tasbih.mp3');
      // The one field the shared shape has no room for.
      expect(first['name'], 'تسبيح');
    });

    test('open counting is the record target, not a dhikr count', () async {
      await repository.save(shipped(openCounting: true));

      final Map<String, Object?> json = await storedJson();
      expect(json['target'], 'free');
      final List<Object?> adhkar = json['adhkar']! as List<Object?>;
      expect((adhkar.first! as Map<String, Object?>)['count'], 33);
    });

    test('reads a record the web app wrote before this feature', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"takbir","target":99,"counts":{"takbir":40,"tahlil":2}}',
      );
      await store.writeString('sebha.muted', '1');

      final SebhaState loaded = await repository.load();

      expect(loaded.dhikrId, 'takbir');
      expect(loaded.target, SebhaTarget.fixed99);
      expect(loaded.count, 40);
      expect(loaded.countFor('tahlil'), 2);
      expect(loaded.muted, isTrue);
      // No `adhkar` in the record: the shipped seven, in their order, all at 33
      // except the dhikr the record was left on, which takes the stored target.
      expect(loaded.library.ids, dhikrs.all.map((dynamic d) => d.id).toList());
      expect(loaded.library.entryFor('takbir')!.count, 99);
      expect(
        loaded.library.entries
            .where((dynamic e) => e.id != 'takbir')
            .every((dynamic e) => e.count == 33),
        isTrue,
      );
      expect(loaded.openCounting, isFalse);
    });

    test('reads a list with a dhikr the owner added', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"custom-1","target":7,"counts":{"custom-1":3},"adhkar":['
        '{"id":"tahmid","text":"الْحَمْدُ لِلَّهِ","count":33,"custom":false,'
        '"audio":"tahmid.mp3","name":"تحميد"},'
        '{"id":"custom-1","text":"لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ",'
        '"count":7,"custom":true,"audio":null,"name":"حولقة"}]}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.library.ids, <String>['tahmid', 'custom-1']);
      expect(loaded.dhikrId, 'custom-1');
      expect(loaded.target.count, 7);
      expect(loaded.count, 3);

      final custom = loaded.library.entryFor('custom-1')!;
      expect(custom.dhikr.isCustom, isTrue);
      expect(custom.dhikr.name, 'حولقة');
      expect(custom.dhikr.text, 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ');
      expect(custom.dhikr.audioAsset, isNull);
    });

    test('a dhikr added by the web with no name keeps its first words',
        () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"custom-2","counts":{},"adhkar":['
        '{"id":"custom-2","text":"سُبْحَانَ اللَّهِ وَبِحَمْدِهِ","count":10,'
        '"custom":true,"audio":null}]}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.library.entryFor('custom-2')!.dhikr.name,
          'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ');
    });

    test('the stored order is the owner’s order', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"subhan","counts":{},"adhkar":['
        '{"id":"subhan","text":"سُبْحَانَ اللَّهِ وَبِحَمْدِهِ","count":33,'
        '"custom":false,"audio":"subhan.mp3"},'
        '{"id":"tasbih","text":"سُبْحَانَ اللَّهِ","count":99,'
        '"custom":false,"audio":"tasbih.mp3"}]}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.library.ids, <String>['subhan', 'tasbih']);
      expect(loaded.library.entryFor('tasbih')!.count, 99);
    });

    test('a deleted dhikr stays deleted', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tahmid","counts":{},"adhkar":['
        '{"id":"tahmid","text":"الْحَمْدُ لِلَّهِ","count":33,"custom":false,'
        '"audio":"tahmid.mp3"}]}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.library.ids, <String>['tahmid']);
    });

    test('unknown and duplicated entries are dropped, a bad count falls to 33',
        () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","counts":{"tasbih":2,"gone":5},"adhkar":['
        '{"id":"tasbih","text":"سُبْحَانَ اللَّهِ","count":"nope","custom":false},'
        '{"id":"tasbih","text":"تكرار","count":33,"custom":false},'
        '{"id":"no-text","count":33,"custom":true}]}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.library.ids, <String>['tasbih']);
      expect(loaded.target, SebhaTarget.fixed33);
      expect(loaded.library.entryFor('tasbih')!.count, 33);
      expect(loaded.countFor('tasbih'), 2);
      expect(loaded.counts.containsKey('gone'), isFalse);
    });

    test('an empty list falls back to the shipped seven', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":{},"adhkar":[]}',
      );

      expect((await repository.load()).library.entries, hasLength(7));
    });

    test('a fresh install opens on the first dhikr, 33, unmuted', () async {
      final SebhaState loaded = await repository.load();

      expect(loaded.dhikrId, dhikrs.first.id);
      expect(loaded.target, SebhaTarget.fixed33);
      expect(loaded.counts, isEmpty);
      expect(loaded.muted, isFalse);
      expect(loaded.library.entries, hasLength(7));
    });

    test('a corrupt record falls back to a fresh state, keeping the mute',
        () async {
      await store.writeString('sebha.v1', '{not json');
      await store.writeString('sebha.muted', '1');

      final SebhaState loaded = await repository.load();

      expect(loaded.dhikrId, dhikrs.first.id);
      expect(loaded.target, SebhaTarget.fixed33);
      expect(loaded.count, 0);
      expect(loaded.muted, isTrue);
    });

    test('a record that is not an object falls back to a fresh state', () async {
      await store.writeString('sebha.v1', '[1,2,3]');

      final SebhaState loaded = await repository.load();

      expect(loaded.dhikrId, dhikrs.first.id);
      expect(loaded.count, 0);
    });

    test('an unknown selected dhikr falls back to the first in the list',
        () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"removed-dhikr","target":7,"counts":{"tasbih":5}}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.dhikrId, dhikrs.first.id);
      // The record's target belonged to a dhikr that is not in the shipped
      // seven, so every dhikr starts at 33.
      expect(loaded.target, SebhaTarget.fixed33);
      expect(loaded.countFor('tasbih'), 5);
    });

    test('counts that are unknown, zero, negative or not numbers are dropped',
        () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":'
        '{"tasbih":7,"tahmid":0,"takbir":-4,"tahlil":"nope","salawat":"3"}}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.countFor('tasbih'), 7);
      expect(loaded.countFor('tahmid'), 0);
      expect(loaded.countFor('takbir'), 0);
      expect(loaded.countFor('tahlil'), 0);
      expect(loaded.countFor('salawat'), 3);
    });

    test('a fractional count is floored', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":{"tasbih":12.9}}',
      );

      expect((await repository.load()).count, 12);
    });

    test('unmuting is written back as a zero', () async {
      await repository.save(shipped(muted: true));
      await repository.save(shipped());

      expect(await store.readString('sebha.muted'), '0');
      expect((await repository.load()).muted, isFalse);
    });

    test('section progress is written and read back', () async {
      final SebhaState saved = shipped().copyWith(
        sessions: <String, SessionProgress>{
          'morning': const SessionProgress(
            categoryId: 'morning',
            index: 4,
            count: 2,
          ),
        },
      );

      await repository.save(saved);

      final Map<String, Object?> json = await storedJson();
      expect(json['sessions'], <String, Object?>{
        'morning': <String, Object?>{'index': 4, 'count': 2},
      });

      final SebhaState loaded = await repository.load();
      expect(loaded.sessions['morning']!.index, 4);
      expect(loaded.sessions['morning']!.count, 2);
      expect(loaded, saved);
    });

    test('the two reminders are written and read back', () async {
      final SebhaState saved = shipped().copyWith(
        reminders: Reminders.initial().withSlot(
          const ReminderSlot(
            id: 'morning',
            enabled: true,
            hour: 5,
            minute: 40,
            categoryId: 'morning',
          ),
        ),
      );

      await repository.save(saved);

      final Map<String, Object?> json = await storedJson();
      expect(json['reminders'], <String, Object?>{
        'morning': <String, Object?>{
          'enabled': true,
          'time': '05:40',
          'category': 'morning',
        },
        'evening': <String, Object?>{
          'enabled': false,
          'time': '18:00',
          'category': 'evening',
        },
      });

      final SebhaState loaded = await repository.load();
      expect(loaded.reminders, saved.reminders);
      expect(loaded, saved);
    });

    test('a record with no reminders starts with both off', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":{}}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.reminders, Reminders.initial());
      expect(loaded.reminders.slots.any((ReminderSlot slot) => slot.enabled),
          isFalse);
    });

    test('a record with no sessions starts every section at its first item',
        () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":{"tasbih":4}}',
      );

      expect((await repository.load()).sessions, isEmpty);
    });

    test('a session entry that is not usable is dropped', () async {
      await store.writeString(
        'sebha.v1',
        '{"dhikr":"tasbih","target":33,"counts":{},"sessions":{'
        '"morning":{"index":3,"count":1},"evening":{"count":2},'
        '"tasbih":"nope"}}',
      );

      final SebhaState loaded = await repository.load();

      expect(loaded.sessions.keys, <String>['morning']);
      expect(loaded.sessions['morning']!.index, 3);
    });

    test('a round trip keeps the owner’s order', () async {
      final SebhaState reordered = SebhaState(
        library: SebhaLibrary.fromCatalog(dhikrs.all).remove('tasbih'),
        dhikrId: 'tahmid',
        counts: const <String, int>{'tahmid': 6},
        muted: false,
      );

      await repository.save(reordered);
      final SebhaState loaded = await repository.load();

      expect(loaded, reordered);
      expect(loaded.library.ids.first, 'tahmid');
      expect(loaded.library.contains('tasbih'), isFalse);
    });
  });
}
