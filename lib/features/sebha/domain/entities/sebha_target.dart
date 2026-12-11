/// How far the strand counts: a fixed target, or open-ended.
class SebhaTarget {
  const SebhaTarget.fixed(int this.count);

  const SebhaTarget.free() : count = null;

  /// Null means the strand counts forever, in rounds of 33.
  final int? count;

  static const SebhaTarget fixed33 = SebhaTarget.fixed(33);
  static const SebhaTarget fixed99 = SebhaTarget.fixed(99);
  static const SebhaTarget fixed100 = SebhaTarget.fixed(100);
  static const SebhaTarget freeTarget = SebhaTarget.free();

  /// The chips, in the order the web app draws them. The row is right to left,
  /// so 33 sits on the right and ∞ on the left, exactly like the web build.
  static const List<SebhaTarget> options = <SebhaTarget>[
    fixed33,
    fixed99,
    fixed100,
    freeTarget,
  ];

  bool get isFree => count == null;

  /// How many stones the strand draws.
  int get beadCount => count ?? 33;

  /// What the chip reads.
  String get label => isFree ? '∞' : '$count';

  /// Beads lit, the same rule the web app uses: capped at the target, and
  /// wrapping in rounds of 33 while the count is open.
  int progress(int counted) {
    final int? fixed = count;
    if (fixed == null) {
      final int inRound = counted % 33;
      return counted > 0 && inRound == 0 ? 33 : inRound;
    }
    return counted < fixed ? counted : fixed;
  }

  /// How the target is written into storage: `free`, `33`, `99` or `100`.
  String get storageValue => isFree ? 'free' : '$count';

  /// Reads a stored target.
  ///
  /// Any count from one up is a target the owner may have picked for a dhikr,
  /// so only a zero, a negative or a non-number is rejected.
  static SebhaTarget? tryParse(Object? value) {
    if (value == 'free') return freeTarget;
    final int? number = switch (value) {
      final int n => n,
      final num n => n.toInt(),
      final String s => int.tryParse(s),
      _ => null,
    };
    if (number == null || number < 1) return null;
    return SebhaTarget.fixed(number);
  }

  @override
  bool operator ==(Object other) => other is SebhaTarget && other.count == count;

  @override
  int get hashCode => count.hashCode;

  @override
  String toString() => 'SebhaTarget($storageValue)';
}
