import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/sections/data/repositories/adhkar_content_repository_impl.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';

/// The sections as they come out of the bundled files.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<List<AdhkarCategory>> load() =>
      AdhkarContentRepositoryImpl().categories();

  AdhkarCategory byId(List<AdhkarCategory> all, String id) =>
      all.firstWhere((AdhkarCategory category) => category.id == id);

  test('the morning section is the whole ward, in the published order',
      () async {
    final AdhkarCategory morning = byId(await load(), 'morning');

    expect(morning.name, 'أذكار الصباح');
    expect(morning.items, hasLength(24));
    expect(
      morning.items.map((dynamic item) => item.order),
      List<int>.generate(24, (int i) => i + 1),
    );
    expect(morning.book, contains('حصن المسلم'));
    expect(morning.author, contains('القحطاني'));
    expect(morning.copy, contains('islamhouse.com'));
    // Every item carries its words, its number and where it came from.
    for (final dynamic item in morning.items) {
      expect(item.text.trim(), isNotEmpty, reason: item.id);
      expect(item.count, greaterThan(0), reason: item.id);
      expect(item.source, isNotEmpty, reason: item.id);
    }
    // The counts are the published ones, not one number for everything.
    expect(morning.items.map((dynamic item) => item.count).toSet(),
        <int>{1, 3, 4, 7, 10, 100});
  });

  test('the tasbih section keeps the recordings it shipped with', () async {
    final AdhkarCategory tasbih = byId(await load(), 'tasbih');

    expect(tasbih.items, hasLength(7));
    expect(
      tasbih.items.every((dynamic item) => item.audioAsset != null),
      isTrue,
    );
    expect(
      tasbih.items.first.audioAsset,
      'assets/audio/tasbih.mp3',
    );
    expect(tasbih.items.every((dynamic item) => item.count == 33), isTrue);
  });

  test('a section whose text is not verified is not offered', () async {
    final List<AdhkarCategory> all = await load();

    expect(
      all.map((AdhkarCategory category) => category.id),
      <String>['morning', 'tasbih'],
    );
  });

  test('the sections come in the order they are said', () async {
    final List<AdhkarCategory> all = await load();

    expect(all.first.id, 'morning');
    expect(all.last.id, 'tasbih');
  });
}
