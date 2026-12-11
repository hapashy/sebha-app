import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';

/// The adhkar the app ships as data, so the web app can read the very same
/// files later. These tests keep the files honest: every item has words, a
/// count and a reference, and the tasbih file agrees with the catalog the
/// counter already uses.
void main() {
  // The asset bundle needs a binding before it can be read.
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<Map<String, Object?>> readJson(String path) async =>
      jsonDecode(await rootBundle.loadString(path)) as Map<String, Object?>;

  List<Map<String, Object?>> itemsOf(Map<String, Object?> file) =>
      <Map<String, Object?>>[
        for (final Object? item in file['items']! as List<Object?>)
          item! as Map<String, Object?>,
      ];

  group('assets/adhkar', () {
    test('the tasbih file matches the shipped catalog', () async {
      final Map<String, Object?> file = await readJson('assets/adhkar/tasbih.json');
      final List<Map<String, Object?>> items = itemsOf(file);
      final List<String> catalogIds = <String>[
        for (final dynamic dhikr in DhikrRepositoryImpl().all) dhikr.id as String,
      ];

      expect(<String>[for (final Map<String, Object?> i in items) i['id']! as String],
          catalogIds);
      for (final Map<String, Object?> item in items) {
        expect((item['text']! as String).isNotEmpty, isTrue);
        expect(item['audio'], isNotNull);
      }
    });

    test('the morning file holds the whole ward, with a count and a source',
        () async {
      final Map<String, Object?> file = await readJson('assets/adhkar/morning.json');
      final List<Map<String, Object?>> items = itemsOf(file);

      expect(file['id'], 'morning');
      expect(items, hasLength(24));

      final Set<String> ids = <String>{};
      for (final Map<String, Object?> item in items) {
        expect(ids.add(item['id']! as String), isTrue, reason: 'duplicate id');
        expect((item['text']! as String).trim(), isNotEmpty);
        expect((item['count']! as int) >= 1, isTrue);
        expect((item['source']! as String), contains('حصن المسلم'));
      }

      // The printed counts, spot-checked against the text of the items.
      expect(items.firstWhere((Map<String, Object?> i) => i['id'] == 'morning-06')['count'], 4);
      expect(items.firstWhere((Map<String, Object?> i) => i['id'] == 'morning-09')['count'], 7);
      expect(items.firstWhere((Map<String, Object?> i) => i['id'] == 'morning-17')['count'], 100);
      expect(items.firstWhere((Map<String, Object?> i) => i['id'] == 'morning-24')['count'], 10);
    });

    test('no item is a stub or a placeholder', () async {
      for (final String path in <String>[
        'assets/adhkar/tasbih.json',
        'assets/adhkar/morning.json',
      ]) {
        for (final Map<String, Object?> item in itemsOf(await readJson(path))) {
          final String text = item['text']! as String;
          expect(text.length, greaterThan(6), reason: '$path ${item['id']}');
          expect(text.contains('TODO'), isFalse);
          expect(text.contains('PLACEHOLDER'), isFalse);
          // An ellipsis is not a sign of a stub here: the published ward uses
          // one inside item 8 to join two supplications, and it is kept as is.
        }
      }
    });
  });
}
