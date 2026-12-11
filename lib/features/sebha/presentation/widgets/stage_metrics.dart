import 'package:material_ui/material_ui.dart';

/// The sizes the web app computes with `clamp()` and `vw`, in one place.
class StageMetrics {
  const StageMetrics({
    required this.screenWidth,
    required this.screenHeight,
  });

  factory StageMetrics.of(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    return StageMetrics(screenWidth: size.width, screenHeight: size.height);
  }

  final double screenWidth;
  final double screenHeight;

  /// The web app tightens the type on very short screens.
  bool get isShort => screenHeight <= 700;

  /// The dhikr itself, in Amiri.
  double get dhikrText => isShort
      ? _clamp(20, screenWidth * 0.064, 26)
      : _clamp(24, screenWidth * 0.076, 32);

  /// The big number.
  double get count =>
      isShort ? _clamp(62, screenWidth * 0.20, 88) : _clamp(76, screenWidth * 0.25, 112);

  /// The number shrinks a step at a thousand and another at ten thousand.
  double countFor(int value) {
    if (value >= 10000) return _clamp(40, screenWidth * 0.13, 60);
    if (value >= 1000) return _clamp(56, screenWidth * 0.18, 84);
    return count;
  }

  /// The «/ 33» beside it.
  double get target => _clamp(15, screenWidth * 0.044, 19);

  double get progressTopMargin => isShort ? 10 : 16;

  /// `min(230px, 58%)` of the stage.
  double get progressWidth {
    final double stage = screenWidth - 36;
    final double width = stage * 0.58;
    return width < 230 ? width : 230;
  }

  /// The strand is as wide as the stage, up to 420.
  double get strandMaxWidth {
    final double stage = screenWidth - 36;
    return stage < 420 ? stage : 420;
  }

  static double _clamp(double min, double value, double max) =>
      value < min ? min : (value > max ? max : value);
}
