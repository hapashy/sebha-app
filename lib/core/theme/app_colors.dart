import 'dart:ui';

/// The palette of the web app, taken straight from its CSS custom properties,
/// so both builds look like the same object.
abstract final class AppColors {
  /// Page background (`--ink`).
  static const Color ink = Color(0xFF08060C);

  /// Body text (`--cream`).
  static const Color cream = Color(0xFFF7F0E4);

  /// The big number.
  static const Color countInk = Color(0xFFFCF6EC);

  static const Color gold = Color(0xFFE7C583); // --gold
  static const Color goldDeep = Color(0xFFC79A52); // --gold-2
  static const Color goldHigh = Color(0xFFF3DFB4); // --gold-hi

  /// Cream at 52%, 34%, 10% and 4.5%.
  static const Color creamMuted = Color(0x85F7F0E4);
  static const Color creamFaint = Color(0x57F7F0E4);
  static const Color line = Color(0x1AF7F0E4);
  static const Color creamWash = Color(0x0BF7F0E4);

  /// The selected target chip and the primary button.
  static const Color chipTop = Color(0xFFF1D9A6);
  static const Color chipBottom = Color(0xFFD6AE6B);
  static const Color chipInk = Color(0xFF1C1206);

  /// Bottom sheet and completion card surfaces.
  static const Color sheetTop = Color(0xFF181122);
  static const Color sheetBottom = Color(0xFF0C0812);
  static const Color cardTop = Color(0xF51E1622);
  static const Color cardBottom = Color(0xFA0E0A14);
  static const Color backdrop = Color(0x9E040308);
}
