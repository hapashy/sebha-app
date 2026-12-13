import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// The seven crowns of «التيجان السبعة», drawn by hand in the app's own gold.
///
/// Each crown has its own stone, the way the seven are told apart, and the gold
/// is the same three tones the beads use, so a crown never looks like it
/// belongs to another app.
class CrownTones {
  const CrownTones._();

  /// The stone in the middle of each crown's band, in the order the crowns are
  /// said. Deep enough to sit on the ink without shouting.
  static const List<Color> stones = <Color>[
    Color(0xFF5C7FB8), // لازورد
    Color(0xFF4E9C79), // زمرد
    Color(0xFFB0564F), // ياقوت
    Color(0xFF7A5EA8), // جمشت
    Color(0xFF3E9A9A), // فيروز
    Color(0xFFBE8B3C), // عنبر
    Color(0xFFA6567A), // ورد
  ];

  /// The stone of the crown at [order] (one-based).
  static Color of(int order) {
    final int index = (order - 1) % stones.length;
    return stones[index < 0 ? 0 : index];
  }
}

/// One crown, drawn at [size], filled as far as [progress] has got.
///
/// [progress] runs from 0 to 1 across the crown's own count: the light behind
/// the crown grows with it and the sheen travels across the gold. At 1 the
/// crown is [worn]: solid gold, its stone lit, and a ring of light around it.
class CrownArt extends StatelessWidget {
  const CrownArt({
    super.key,
    required this.stone,
    this.progress = 0,
    this.worn = false,
    this.size = 132,
    this.dim = false,
  });

  final Color stone;
  final double progress;
  final bool worn;
  final double size;

  /// Drawn small and quiet, for the row of seven.
  final bool dim;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size * 0.88),
      painter: _CrownPainter(
        stone: stone,
        progress: progress.clamp(0.0, 1.0),
        worn: worn,
        dim: dim,
      ),
    );
  }
}

/// The crown of the item being said, with the small movement that makes a tap
/// land: the crown swells a little as the count moves, and when the crown is
/// worn it rises once and settles with a ring of light leaving it.
class CrownStage extends StatelessWidget {
  const CrownStage({
    super.key,
    required this.stone,
    required this.progress,
    required this.worn,
    required this.pulse,
    this.size = 168,
  });

  final Color stone;
  final double progress;
  final bool worn;

  /// Changes on every tap, so the same swell plays again.
  final int pulse;

  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size * 0.88,
      child: Stack(
        alignment: Alignment.center,
        children: <Widget>[
          if (worn)
            TweenAnimationBuilder<double>(
              key: const ValueKey<String>('worn-ring'),
              tween: Tween<double>(begin: 0.55, end: 1),
              duration: const Duration(milliseconds: 900),
              curve: Curves.easeOutCubic,
              builder: (BuildContext context, double value, Widget? child) {
                return Opacity(
                  opacity: (1 - value).clamp(0.0, 1.0) * 0.5,
                  child: Transform.scale(scale: value, child: child),
                );
              },
              child: _WornRing(size: size * 0.96),
            ),
          TweenAnimationBuilder<double>(
            key: ValueKey<int>(pulse),
            tween: Tween<double>(begin: worn ? 1.07 : 1.035, end: 1),
            duration: const Duration(milliseconds: 460),
            curve: Curves.easeOutBack,
            builder: (BuildContext context, double scale, Widget? child) {
              return Transform.scale(scale: scale, child: child);
            },
            child: CrownArt(
              stone: stone,
              progress: progress,
              worn: worn,
              size: size,
            ),
          ),
        ],
      ),
    );
  }
}

/// The row of seven at the top of the screen: worn crowns in gold, the one
/// being said lit, the rest waiting.
class CrownStrip extends StatelessWidget {
  const CrownStrip({
    super.key,
    required this.total,
    required this.current,
    required this.wornCount,
    this.size = 28,
  });

  final int total;

  /// The crown being said, zero-based; -1 when all seven are behind him.
  final int current;

  /// How many are worn already.
  final int wornCount;

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      textDirection: TextDirection.ltr,
      children: <Widget>[
        for (int i = 0; i < total; i++)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Opacity(
                  opacity: i < wornCount || i == current ? 1 : 0.26,
                  child: CrownArt(
                    stone: CrownTones.of(i + 1),
                    progress: i < wornCount ? 1 : 0,
                    worn: i < wornCount,
                    dim: true,
                    size: size,
                  ),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i == current
                        ? AppColors.gold
                        : const Color(0x00000000),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _WornRing extends StatelessWidget {
  const _WornRing({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0x59E7C583), width: 1),
        gradient: const RadialGradient(
          colors: <Color>[Color(0x33E7C583), Color(0x00E7C583)],
        ),
      ),
    );
  }
}

class _CrownPainter extends CustomPainter {
  _CrownPainter({
    required this.stone,
    required this.progress,
    required this.worn,
    required this.dim,
  });

  final Color stone;
  final double progress;
  final bool worn;
  final bool dim;

  /// The crown is drawn in a box 100 wide and 88 tall, so every size is the
  /// same shape.
  static const double _w = 100;

  @override
  void paint(Canvas canvas, Size size) {
    final double scale = size.width / _w;
    canvas.save();
    canvas.scale(scale, scale);

    final Path body = _bodyPath();
    final double lit = worn ? 1 : progress;
    final double strength = dim ? 0.85 : 1;

    // The light the crown sits in: it grows with the count.
    if (!dim) {
      final Paint halo = Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                AppColors.gold.withValues(alpha: 0.07 + 0.20 * lit),
                AppColors.gold.withValues(alpha: 0),
              ],
            ).createShader(
              Rect.fromCircle(center: const Offset(50, 50), radius: 48),
            );
      canvas.drawCircle(const Offset(50, 50), 48, halo);
    }

    // The shadow the crown stands on, so it sits on the page.
    canvas.drawOval(
      const Rect.fromLTWH(22, 76, 56, 9),
      Paint()
        ..color = const Color(0x66000000).withValues(alpha: dim ? 0.25 : 0.45)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    // The gold: light at the top, deep at the band, dull until it is worn.
    final Paint gold = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: worn
            ? const <Color>[
                Color(0xFFFFF6E1),
                Color(0xFFF0D49B),
                Color(0xFFD9AE66),
                Color(0xFFB08234),
              ]
            : <Color>[
                Color.lerp(
                  const Color(0xFFE8CFA0),
                  const Color(0xFFFFF6E1),
                  lit,
                )!,
                Color.lerp(
                  const Color(0xFFC9A265),
                  const Color(0xFFEFD2A0),
                  lit,
                )!,
                Color.lerp(
                  const Color(0xFF9C7639),
                  const Color(0xFFD2A961),
                  lit,
                )!,
                Color.lerp(
                  const Color(0xFF7A5A29),
                  const Color(0xFFB5853C),
                  lit,
                )!,
              ],
        stops: const <double>[0, 0.42, 0.74, 1],
      ).createShader(const Rect.fromLTWH(0, 14, 100, 66));

    canvas.drawPath(body, gold);

    // A polish along the upper left of the gold, the way a stone catches light.
    canvas.save();
    canvas.clipPath(body);
    canvas.drawCircle(
      const Offset(34, 40),
      30,
      Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[const Color(0x33FFF8E8), const Color(0x00FFF8E8)],
            ).createShader(
              Rect.fromCircle(center: const Offset(34, 40), radius: 30),
            ),
    );

    // The sheen that travels across the gold as the count rises.
    final double sweep = -34 + 168 * lit;
    canvas.drawRect(
      Rect.fromLTWH(sweep - 20, 0, 40, 88),
      Paint()
        ..shader = LinearGradient(
          colors: <Color>[
            const Color(0x00FFFDF5),
            const Color(0x59FFF8E8),
            const Color(0x00FFFDF5),
          ],
        ).createShader(Rect.fromLTWH(sweep - 20, 0, 40, 88)),
    );
    canvas.restore();

    // The edge, a hair darker, so the crown reads as one solid piece.
    canvas.drawPath(
      body,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..strokeJoin = StrokeJoin.round
        ..color = const Color(0xFF8A6524).withValues(alpha: dim ? 0.30 : 0.55),
    );

    // The band's own line, and its stones.
    canvas.drawLine(
      const Offset(12, 62),
      const Offset(88, 62),
      Paint()
        ..strokeWidth = 0.8
        ..color = const Color(0x66FFF6E1).withValues(alpha: dim ? 0.2 : 0.4),
    );

    _stone(canvas, const Offset(30, 71), 4.6 * strength);
    _stone(canvas, const Offset(70, 71), 4.6 * strength);
    _diamond(canvas, const Offset(50, 71), 7.0);

    // The five tips.
    for (final double x in <double>[12, 31, 50, 69, 88]) {
      final double y = x == 50 ? 17.5 : (x == 31 || x == 69 ? 21 : 27);
      canvas.drawCircle(Offset(x, y), 4.9, gold);
      canvas.drawCircle(
        Offset(x, y),
        4.9,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8
          ..color = const Color(0xFF8A6524)
              .withValues(alpha: dim ? 0.28 : 0.55),
      );
      canvas.drawCircle(
        Offset(x - 1.4, y - 1.5),
        1.5,
        Paint()..color = const Color(0xB3FFFBF0),
      );
    }

    canvas.restore();
  }

  /// The crown: five points over a band.
  Path _bodyPath() {
    return Path()
      ..moveTo(15.5, 80)
      ..lineTo(12, 76.5)
      ..lineTo(12, 27)
      ..lineTo(21.5, 46)
      ..lineTo(31, 21)
      ..lineTo(40.5, 46)
      ..lineTo(50, 17)
      ..lineTo(59.5, 46)
      ..lineTo(69, 21)
      ..lineTo(78.5, 46)
      ..lineTo(88, 27)
      ..lineTo(88, 76.5)
      ..lineTo(84.5, 80)
      ..close();
  }

  void _stone(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(center, radius, Paint()..color = stone);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = const Color(0xFFF3DFB4).withValues(alpha: dim ? 0.4 : 0.8),
    );
    canvas.drawCircle(
      center.translate(-radius * 0.3, -radius * 0.35),
      radius * 0.3,
      Paint()..color = const Color(0xCCFFFFFF),
    );
  }

  void _diamond(Canvas canvas, Offset center, double radius) {
    final Path path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + radius * 0.78, center.dy)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - radius * 0.78, center.dy)
      ..close();
    canvas.drawPath(path, Paint()..color = stone);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = const Color(0xFFF3DFB4).withValues(alpha: dim ? 0.4 : 0.85),
    );
    canvas.drawCircle(
      center.translate(-1.6, -2.4),
      1.5,
      Paint()..color = const Color(0xD9FFFFFF),
    );
  }

  @override
  bool shouldRepaint(covariant _CrownPainter old) =>
      old.stone != stone ||
      old.progress != progress ||
      old.worn != worn ||
      old.dim != dim;
}

/// The small crown that marks the section on the home screen.
class CrownGlyph extends StatelessWidget {
  const CrownGlyph({super.key, this.color = AppColors.gold, this.size = 16});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(size: Size.square(size), painter: _GlyphPainter(color));
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width / 24;
    canvas.save();
    canvas.scale(s);
    final Paint stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..color = color;
    final Path path = Path()
      ..moveTo(3.2, 17.6)
      ..lineTo(3.2, 8.2)
      ..lineTo(8.2, 12.2)
      ..lineTo(12, 6.4)
      ..lineTo(15.8, 12.2)
      ..lineTo(20.8, 8.2)
      ..lineTo(20.8, 17.6)
      ..close();
    canvas.drawPath(path, stroke);
    canvas.drawLine(const Offset(3.2, 20.2), const Offset(20.8, 20.2), stroke);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GlyphPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// The share of the crown that is lit, for a count and its target.
double crownFraction(int count, int target) {
  if (target <= 0) return 0;
  return math.min(1, count / target);
}
