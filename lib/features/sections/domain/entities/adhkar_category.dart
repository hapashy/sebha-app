import 'adhkar_item.dart';

/// A section of adhkar: its name, the items in the order they are said, and
/// where the text came from.
///
/// Pure data with no Flutter import, so the domain stays portable.
class AdhkarCategory {
  const AdhkarCategory({
    required this.id,
    required this.name,
    required this.items,
    this.author = '',
    this.book = '',
    this.copy = '',
    this.note = '',
    this.retrieved = '',
  });

  /// Stable id, also the key the session is stored under.
  final String id;

  /// What the section is called, such as «أذكار الصباح».
  final String name;

  final List<AdhkarItem> items;

  final String author;
  final String book;

  /// The published copy the text was taken from.
  final String copy;

  /// What is known about the copy, including what it does not carry.
  final String note;

  /// The date the text was copied.
  final String retrieved;

  int get length => items.length;

  bool get isEmpty => items.isEmpty;

  AdhkarItem itemAt(int index) => items[index];

  bool hasIndex(int index) => index >= 0 && index < items.length;

  /// The item at [index], or null when the index is past the end.
  AdhkarItem? itemOrNull(int index) => hasIndex(index) ? items[index] : null;

  /// Where the section's text comes from, in one line for the screen.
  String get sourceLine {
    final String fromBook = book.isEmpty ? '' : book;
    final String by = author.isEmpty ? '' : ' — $author';
    return '$fromBook$by'.trim();
  }

  @override
  bool operator ==(Object other) =>
      other is AdhkarCategory &&
      other.id == id &&
      other.name == name &&
      other.author == author &&
      other.book == book &&
      other.copy == copy &&
      other.note == note &&
      other.retrieved == retrieved &&
      _sameItems(other.items, items);

  @override
  int get hashCode => Object.hash(
        id,
        name,
        author,
        book,
        copy,
        note,
        retrieved,
        Object.hashAll(items),
      );

  static bool _sameItems(List<AdhkarItem> a, List<AdhkarItem> b) {
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  String toString() => 'AdhkarCategory($id, ${items.length} items)';
}
