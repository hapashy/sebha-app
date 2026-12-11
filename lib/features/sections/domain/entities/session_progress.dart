import 'adhkar_category.dart';

/// How far the owner has got through one section.
///
/// [index] is the item being said, and [count] how many times it has been said
/// so far. When [index] reaches the end of the section the section is finished,
/// and the index stays there so the app opens on the finished state rather than
/// silently starting over.
///
/// Pure data with no Flutter import, so the domain stays portable.
class SessionProgress {
  const SessionProgress({
    required this.categoryId,
    required this.index,
    required this.count,
  })  : assert(index >= 0, 'the index starts at zero'),
        assert(count >= 0, 'a count starts at zero');

  factory SessionProgress.start(String categoryId) =>
      SessionProgress(categoryId: categoryId, index: 0, count: 0);

  final String categoryId;

  /// The item being said.
  final int index;

  /// How many times it has been said.
  final int count;

  bool get isAtStart => index == 0 && count == 0;

  bool isDone(AdhkarCategory category) => index >= category.length;

  /// Items finished, for the section's line on the home screen.
  int doneCount(AdhkarCategory category) =>
      index < 0 ? 0 : (index > category.length ? category.length : index);

  SessionProgress copyWith({int? index, int? count}) => SessionProgress(
        categoryId: categoryId,
        index: index ?? this.index,
        count: count ?? this.count,
      );

  /// `{"index": 2, "count": 5}` inside the record's `sessions` object.
  Map<String, Object?> toJson() => <String, Object?>{
        'index': index,
        'count': count,
      };

  /// Reads one section's progress, or null when it is not usable.
  static SessionProgress? tryParse(String categoryId, Object? raw) {
    if (raw is! Map) return null;

    final int? index = _int(raw['index']);
    if (index == null || index < 0) return null;

    final int? count = _int(raw['count']);
    return SessionProgress(
      categoryId: categoryId,
      index: index,
      count: count == null || count < 0 ? 0 : count,
    );
  }

  static int? _int(Object? value) => switch (value) {
        final int n => n,
        final num n => n.toInt(),
        final String s => int.tryParse(s),
        _ => null,
      };

  @override
  bool operator ==(Object other) =>
      other is SessionProgress &&
      other.categoryId == categoryId &&
      other.index == index &&
      other.count == count;

  @override
  int get hashCode => Object.hash(categoryId, index, count);

  @override
  String toString() => 'SessionProgress($categoryId, $index, $count)';
}
