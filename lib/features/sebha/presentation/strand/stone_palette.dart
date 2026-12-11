import 'dart:ui';

/// The eight stones of the strand and the gold of the bead being counted.
///
/// One warm, dark family in a single low saturation band: the change at every
/// eighth reads as a different material, not a different colour.
class Stone {
  const Stone({
    required this.name,
    required this.base,
    required this.light,
    required this.dark,
  });

  final String name;
  final Color base;
  final Color light;
  final Color dark;
}

abstract final class StonePalette {
  static const List<Stone> stones = <Stone>[
    Stone(
      name: 'عقيق أسود',
      base: Color(0xFF23242C),
      light: Color(0xFF7E8395),
      dark: Color(0xFF0A0A10),
    ),
    Stone(
      name: 'كهرمان مدخّن',
      base: Color(0xFF6A4A22),
      light: Color(0xFFC89A5A),
      dark: Color(0xFF241505),
    ),
    Stone(
      name: 'برونز',
      base: Color(0xFF6B4A2C),
      light: Color(0xFFC79A6B),
      dark: Color(0xFF241408),
    ),
    Stone(
      name: 'ذهب عتيق',
      base: Color(0xFF7A5C26),
      light: Color(0xFFE0BE7E),
      dark: Color(0xFF2A1D06),
    ),
    Stone(
      name: 'زيتوني داكن',
      base: Color(0xFF4A4A2C),
      light: Color(0xFFB3B183),
      dark: Color(0xFF15150A),
    ),
    Stone(
      name: 'لؤلؤ دافئ',
      base: Color(0xFF9A9084),
      light: Color(0xFFF0E7D6),
      dark: Color(0xFF3A332B),
    ),
    Stone(
      name: 'فحم',
      base: Color(0xFF2B2B31),
      light: Color(0xFF8C8C99),
      dark: Color(0xFF0C0C11),
    ),
    Stone(
      name: 'عقيق أحمر',
      base: Color(0xFF5A2326),
      light: Color(0xFFC4837F),
      dark: Color(0xFF1D0708),
    ),
  ];

  /// The bead being counted is always gold, whichever eighth it falls in.
  static const Stone active = Stone(
    name: 'ذهب',
    base: Color(0xFF8A6520),
    light: Color(0xFFFFE1A8),
    dark: Color(0xFF3A2606),
  );

  /// Which stone the strand changes to at each eighth.
  static int indexFor(int bead, int total) {
    final int index = (bead / (total / 8)).floor();
    return index > 7 ? 7 : index;
  }

  /// The stone named under the strand: the one at the lit bead.
  static int indexForProgress(int progress, int total) {
    final int bead = progress < total - 1 ? progress : total - 1;
    return indexFor(bead, total);
  }
}
