import '../../domain/entities/adhkar_category.dart';
import '../../domain/entities/adhkar_item.dart';

/// Reads one section file.
///
/// The file is the source of truth for the words: it is copied from a published
/// copy by script, so nothing here retypes, paraphrases or fills in text. What
/// this class does is only shape: it drops an item with no words, puts the
/// items in the published order, and keeps the reference each item came from.
class AdhkarCategoryModel {
  const AdhkarCategoryModel._();

  /// The section in [raw], or null when there is nothing usable in it.
  static AdhkarCategory? tryParse(Object? raw, {required String fallbackId}) {
    if (raw is! Map) return null;

    final List<AdhkarItem> items = <AdhkarItem>[];
    final Object? rawItems = raw['items'];
    if (rawItems is List) {
      int position = 0;
      for (final Object? entry in rawItems) {
        position++;
        final AdhkarItem? item = _item(entry, fallbackOrder: position);
        if (item != null) items.add(item);
      }
    }
    if (items.isEmpty) return null;
    items.sort((AdhkarItem a, AdhkarItem b) => a.order.compareTo(b.order));

    final String id = _text(raw['id']) ?? fallbackId;
    return AdhkarCategory(
      id: id,
      name: _text(raw['name']) ?? id,
      items: List<AdhkarItem>.unmodifiable(items),
      author: _text(raw['author']) ?? '',
      book: _text(raw['book']) ?? '',
      copy: _text(raw['copy']) ?? '',
      note: _text(raw['note']) ?? '',
      retrieved: _text(raw['retrieved']) ?? '',
    );
  }

  static AdhkarItem? _item(Object? raw, {required int fallbackOrder}) {
    if (raw is! Map) return null;

    final String? text = _text(raw['text']);
    if (text == null) return null;

    return AdhkarItem(
      id: _text(raw['id']) ?? 'item-$fallbackOrder',
      order: _positiveInt(raw['order']) ?? fallbackOrder,
      text: text,
      // An item with no number in the file is said once, which is what the
      // published copy means when it prints no number.
      count: _positiveInt(raw['count']) ?? 1,
      source: _text(raw['source']) ?? '',
      name: _text(raw['name']) ?? '',
      unit: _text(raw['unit']) ?? '',
      audioAsset: _audio(raw['audio']),
      sourceFull: _text(raw['sourceFull']) ?? '',
    );
  }

  /// `audio` is the file name inside `assets/audio/`.
  static String? _audio(Object? raw) {
    final String? name = _text(raw);
    if (name == null) return null;
    return name.startsWith('assets/') ? name : 'assets/audio/$name';
  }

  static String? _text(Object? value) {
    if (value is! String) return null;
    final String trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static int? _positiveInt(Object? value) {
    final num? number = switch (value) {
      final num n => n,
      final String s => num.tryParse(s),
      _ => null,
    };
    if (number == null || !number.isFinite || number < 1) return null;
    return number.toInt();
  }
}
