import 'dhikr.dart';
import 'sebha_library.dart';
import 'sebha_target.dart';

/// Everything the app remembers between launches.
///
/// Counts are kept per dhikr, so switching dhikr never loses the other one's
/// progress. The list of adhkar and each dhikr's own target live in [library];
/// counting openly is a choice made for the session, so it lives here and is
/// never written into a dhikr's count.
class SebhaState {
  const SebhaState({
    required this.library,
    required this.dhikrId,
    required this.counts,
    required this.muted,
    this.openCounting = false,
  });

  /// A fresh state over the shipped list, on its first dhikr.
  factory SebhaState.initial({
    required SebhaLibrary library,
    bool muted = false,
    bool openCounting = false,
  }) =>
      SebhaState(
        library: library,
        dhikrId: library.first.id,
        counts: const <String, int>{},
        muted: muted,
        openCounting: openCounting,
      );

  final SebhaLibrary library;

  /// The dhikr on screen.
  final String dhikrId;

  final Map<String, int> counts;
  final bool muted;

  /// The session is counting openly rather than towards the dhikr's count.
  final bool openCounting;

  /// The count the dhikr on screen is counted to right now.
  SebhaTarget get target => openCounting
      ? SebhaTarget.freeTarget
      : SebhaTarget.fixed(library.entryFor(dhikrId)?.count ?? 33);

  Dhikr? get dhikr => library.dhikrFor(dhikrId);

  int get count => countFor(dhikrId);

  int countFor(String id) => counts[id] ?? 0;

  /// Beads lit on the strand right now.
  int get progress => target.progress(count);

  bool get isComplete => !target.isFree && count >= target.count!;

  /// Writes one dhikr's count, dropping the entry at zero so stored state
  /// stays as small as the web app's.
  SebhaState withCount(int value, {String? forDhikrId}) {
    final String id = forDhikrId ?? dhikrId;
    final Map<String, int> next = Map<String, int>.of(counts);
    if (value <= 0) {
      next.remove(id);
    } else {
      next[id] = value;
    }
    return copyWith(counts: next);
  }

  SebhaState copyWith({
    SebhaLibrary? library,
    String? dhikrId,
    Map<String, int>? counts,
    bool? muted,
    bool? openCounting,
  }) =>
      SebhaState(
        library: library ?? this.library,
        dhikrId: dhikrId ?? this.dhikrId,
        counts: counts ?? this.counts,
        muted: muted ?? this.muted,
        openCounting: openCounting ?? this.openCounting,
      );

  @override
  bool operator ==(Object other) =>
      other is SebhaState &&
      other.dhikrId == dhikrId &&
      other.library == library &&
      other.muted == muted &&
      other.openCounting == openCounting &&
      _sameCounts(other.counts, counts);

  @override
  int get hashCode =>
      Object.hash(dhikrId, library, muted, openCounting, _countsHash(counts));

  @override
  String toString() =>
      'SebhaState(dhikr: $dhikrId, target: ${target.storageValue}, '
      'open: $openCounting, library: ${library.ids}, counts: $counts, '
      'muted: $muted)';

  static bool _sameCounts(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, int> entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static int _countsHash(Map<String, int> counts) {
    int hash = 0;
    for (final MapEntry<String, int> entry in counts.entries) {
      hash = (hash + Object.hash(entry.key, entry.value)) & 0x3FFFFFFF;
    }
    return hash;
  }
}
