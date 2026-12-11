/// One item of a section: the words, how many times they are said, and where
/// they come from.
///
/// The count is the item's own number, the one the published text carries, and
/// it belongs to the item: the section counts each item to its own number and
/// then moves on.
///
/// Pure data with no Flutter import, so the domain stays portable.
class AdhkarItem {
  const AdhkarItem({
    required this.id,
    required this.order,
    required this.text,
    required this.count,
    required this.source,
    this.name = '',
    this.unit = '',
    this.audioAsset,
    this.sourceFull = '',
  }) : assert(count > 0, 'an item is said at least once');

  /// Stable id inside its section.
  final String id;

  /// Where the item sits in the published order, starting at one.
  final int order;

  /// The words, exactly as the published copy has them.
  final String text;

  /// How many times the item is said.
  final int count;

  /// The line the item comes from, such as the book and the item number.
  final String source;

  /// A short name, for items that have one.
  final String name;

  /// The noun used when the item is finished, such as «تسبيحة».
  final String unit;

  /// A recording of exactly this item, when one is bundled.
  final String? audioAsset;

  /// The source line in full, when the file carries one.
  final String sourceFull;

  bool get hasAudio => audioAsset != null;

  @override
  bool operator ==(Object other) =>
      other is AdhkarItem &&
      other.id == id &&
      other.order == order &&
      other.text == text &&
      other.count == count &&
      other.source == source &&
      other.name == name &&
      other.unit == unit &&
      other.audioAsset == audioAsset &&
      other.sourceFull == sourceFull;

  @override
  int get hashCode => Object.hash(
        id,
        order,
        text,
        count,
        source,
        name,
        unit,
        audioAsset,
        sourceFull,
      );

  @override
  String toString() => 'AdhkarItem($id, x$count)';
}
