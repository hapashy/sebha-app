import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'stone_palette.dart';
import 'strand_geometry.dart';

const double _deg = math.pi / 180;

/// Which of the three things a stone can be doing.
enum BeadPhase { done, active, ahead }

/// Draws the strand the way the web app does: a cord with polished stones on
/// it, the ones already counted lit, the one being counted in gold and
/// enlarged, the ones ahead dark and quiet.
///
/// Everything is drawn in the web app's 360-wide coordinate space and scaled to
/// the width it is given, so the shape matches at every screen size.
class StrandPainter extends CustomPainter {
  const StrandPainter({
    required this.layout,
    required this.beadCount,
    required this.progress,
  });

  final StrandLayout layout;
  final int beadCount;
  final int progress;

  static const Color _dimA = Color(0xFF0E0C14);
  static const Color _dimB = Color(0xFF09080F);
  static const Color _dimC = Color(0xFF050409);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double scale = size.width / layout.viewBox.width;
    final int total = beadCount;
    final int lit = progress.clamp(0, total);
    final int activeIndex = lit < total ? lit : -1;
    final double activeScale = total <= 40 ? 1.42 : 1.7;

    canvas.save();
    canvas.scale(scale);

    _paintAmbient(canvas);
    if (activeIndex >= 0) {
      _paintBloom(canvas, layout.points[activeIndex], layout.beadRadius * 2.8);
    }

    _paintThread(canvas, lit: lit, total: total);

    for (int i = 0; i < total; i++) {
      final BeadPhase phase = i < lit
          ? BeadPhase.done
          : (i == activeIndex ? BeadPhase.active : BeadPhase.ahead);
      final double jitter = 1 + (((i * 37) % 7) - 3) * 0.012;
      _paintBead(
        canvas: canvas,
        center: layout.points[i],
        radius: layout.beadRadius * jitter,
        stoneIndex: StonePalette.indexFor(i, total),
        phase: phase,
        activeScale: activeScale,
      );
    }

    canvas.restore();
  }

  /// A breath of warm light behind the strand, so the stones sit in something.
  void _paintAmbient(Canvas canvas) {
    double minX = double.infinity;
    double maxX = -double.infinity;
    double minY = double.infinity;
    double maxY = -double.infinity;
    for (final Offset point in layout.points) {
      minX = math.min(minX, point.dx);
      maxX = math.max(maxX, point.dx);
      minY = math.min(minY, point.dy);
      maxY = math.max(maxY, point.dy);
    }
    if (!minX.isFinite) return;

    final Offset center = Offset((minX + maxX) / 2, (minY + maxY) / 2);
    final double rx = (maxX - minX) * 0.62;
    final double ry = (maxY - minY) * 0.95 + layout.beadRadius * 6;
    final double gradientRadius = 0.5 * math.sqrt(2 * (rx * rx + ry * ry));

    canvas.drawPath(
      Path()..addOval(Rect.fromCenter(center: center, width: rx * 2, height: ry * 2)),
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          gradientRadius,
          const <Color>[Color(0x1AE7C583), Color(0x0D9C7BB6), Color(0x00000000)],
          const <double>[0, 0.45, 1],
        ),
    );
  }

  /// The warm bloom behind the lit stone.
  void _paintBloom(Canvas canvas, Offset center, double radius) {
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          center,
          radius,
          const <Color>[Color(0x57FFF6E0), Color(0x1CE7C583), Color(0x00E7C583)],
          const <double>[0, 0.4, 1],
        ),
    );
  }

  void _paintThread(Canvas canvas, {required int lit, required int total}) {
    final Path path = layout.threadPath;
    final double r = layout.beadRadius;
    final Rect bounds = path.getBounds();
    final double cordWidth = math.max(1.2, math.min(2.6, r * 0.6));

    // The shadow the cord casts on the surface behind it.
    canvas.save();
    canvas.translate(0.7, 1.5);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = cordWidth
        ..color = const Color(0x8C000000),
    );
    canvas.restore();

    // The cord itself.
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = cordWidth
        ..shader = ui.Gradient.linear(
          bounds.bottomLeft,
          bounds.topRight,
          const <Color>[Color(0xFF5E4525), Color(0xFF8A6A38), Color(0xFFC79A52)],
          const <double>[0, 0.5, 1],
        ),
    );

    // A fine light along the cord's top edge.
    canvas.save();
    canvas.translate(-0.35, -0.55);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(0.4, math.min(0.8, r * 0.18))
        ..color = const Color(0x33FFF1D6),
    );
    canvas.restore();

    // The twist, so the cord reads as wound thread rather than a line.
    canvas.save();
    canvas.translate(-0.2, -0.3);
    _dash(
      canvas,
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.butt
        ..strokeWidth = math.max(0.45, math.min(0.9, r * 0.2))
        ..color = const Color(0x3DFFF1D6),
      dash: r * 0.55,
      gap: r * 0.75,
    );
    canvas.restore();

    // The part already counted, in gold.
    final double fraction = total == 0 ? 0 : (lit / total).clamp(0.0, 1.0);
    if (fraction <= 0) return;

    final ui.PathMetric metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * fraction),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(1.2, math.min(2.4, r * 0.6))
        ..shader = ui.Gradient.linear(
          bounds.bottomLeft,
          bounds.topRight,
          const <Color>[Color(0xF2C79A52), Color(0xF2F3DFB4)],
          const <double>[0, 1],
        ),
    );
  }

  void _paintBead({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required int stoneIndex,
    required BeadPhase phase,
    required double activeScale,
  }) {
    final Stone stone = phase == BeadPhase.active
        ? StonePalette.active
        : StonePalette.stones[stoneIndex];
    final bool isActive = phase == BeadPhase.active;
    final bool isDone = phase == BeadPhase.done;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    if (isActive) canvas.scale(activeScale);

    // The contact shadow that keeps the stone sitting on the surface.
    final Offset shadowCenter = Offset(0, radius * 0.55);
    canvas.drawPath(
      Path()
        ..addOval(
          Rect.fromCenter(
            center: shadowCenter,
            width: radius * 1.35 * 2,
            height: radius * 0.7 * 2,
          ),
        ),
      Paint()
        ..shader = ui.Gradient.radial(
          shadowCenter,
          radius * 1.075,
          _fade(
            const <Color>[Color(0x9E000000), Color(0x42000000), Color(0x00000000)],
            isDone || isActive ? 1 : 0.55,
          ),
          const <double>[0, 0.55, 1],
        ),
    );

    // The stone body: one direction of light, a lit top left, a deep underside.
    final ({
      List<Color> colors,
      List<double> stops,
      Offset center,
      double radius,
    }) body = _bodyGradient(stone, phase, radius);
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..shader = ui.Gradient.radial(
          body.center,
          body.radius,
          body.colors,
          body.stops,
        ),
    );

    // The polished edge catching the light along the top.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.9),
      196 * _deg,
      140 * _deg,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(0.55, radius * 0.19)
        ..color = stone.light.withValues(
          alpha: isActive ? 1 : (isDone ? 0.78 : 0.2),
        ),
    );

    // The dark rim all round.
    canvas.drawCircle(
      Offset.zero,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(0.5, radius * 0.17)
        ..color = isDone || isActive
            ? const Color(0x9E000000)
            : const Color(0x80000000),
    );

    // Shadow gathering inside the underside.
    canvas.drawArc(
      Rect.fromCircle(center: Offset.zero, radius: radius * 0.86),
      24 * _deg,
      132 * _deg,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = math.max(0.6, radius * 0.34)
        ..color = const Color(0x57000000),
    );

    // The specular highlight, and the small hot glint inside it.
    final Offset specCenter = Offset(-radius * 0.26, -radius * 0.40);
    canvas.drawPath(
      Path()
        ..addOval(
          Rect.fromCenter(
            center: specCenter,
            width: radius * 0.30 * 2,
            height: radius * 0.18 * 2,
          ),
        ),
      Paint()
        ..shader = ui.Gradient.radial(
          specCenter,
          radius * 0.2474,
          _fade(
            const <Color>[Color(0xF2FFFFFF), Color(0x47FFFFFF), Color(0x00FFFFFF)],
            isActive ? 1 : (isDone ? 0.78 : 0.18),
          ),
          const <double>[0, 0.5, 1],
        ),
    );

    canvas.restore();
  }

  ({
    List<Color> colors,
    List<double> stops,
    Offset center,
    double radius,
  }) _bodyGradient(Stone stone, BeadPhase phase, double radius) {
    switch (phase) {
      case BeadPhase.done:
        return (
          colors: <Color>[
            _mix(stone.base, stone.light, 0.62),
            _mix(stone.base, stone.light, 0.30),
            _mix(stone.base, stone.light, 0.08),
            _mix(stone.base, stone.dark, 0.50),
            _mix(stone.base, stone.dark, 0.85),
          ],
          stops: const <double>[0, 0.20, 0.52, 0.82, 1],
          center: Offset(-0.34 * radius, -0.48 * radius),
          radius: 1.72 * radius,
        );
      case BeadPhase.active:
        return (
          colors: <Color>[
            _mix(stone.base, stone.light, 0.72),
            _mix(stone.base, stone.light, 0.42),
            _mix(stone.base, stone.light, 0.12),
            _mix(stone.base, stone.dark, 0.45),
            _mix(stone.base, stone.dark, 0.80),
          ],
          stops: const <double>[0, 0.20, 0.52, 0.82, 1],
          center: Offset(-0.34 * radius, -0.48 * radius),
          radius: 1.72 * radius,
        );
      case BeadPhase.ahead:
        return (
          colors: <Color>[
            _mix(stone.base, _dimA, 0.62),
            _mix(stone.base, _dimB, 0.80),
            _mix(stone.dark, _dimC, 0.66),
          ],
          stops: const <double>[0, 0.55, 1],
          center: Offset(-0.28 * radius, -0.44 * radius),
          radius: 1.80 * radius,
        );
    }
  }

  static Color _mix(Color from, Color to, double t) => Color.lerp(from, to, t)!;

  static List<Color> _fade(List<Color> colors, double opacity) => opacity >= 1
      ? colors
      : <Color>[
          for (final Color color in colors)
            color.withValues(alpha: color.a * opacity),
        ];

  static void _dash(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    for (final ui.PathMetric metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        final double end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant StrandPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.progress != progress;
}

/// The slow ring that leaves the stone being counted.
class HaloPainter extends CustomPainter {
  HaloPainter({
    required this.layout,
    required this.beadCount,
    required this.progress,
    required this.animation,
    required this.enabled,
  }) : super(repaint: animation);

  final StrandLayout layout;
  final int beadCount;
  final int progress;
  final Animation<double> animation;
  final bool enabled;

  @override
  void paint(Canvas canvas, Size size) {
    if (!enabled || size.width <= 0) return;
    if (progress >= beadCount) return;

    final double t = animation.value;
    final double grow = t < 0.7 ? t / 0.7 : 1;
    final double opacity = t < 0.7 ? 0.5 * (1 - grow) : 0;
    if (opacity <= 0.001) return;

    final double scale = size.width / layout.viewBox.width;
    final Offset point = layout.points[progress.clamp(0, beadCount - 1)];

    canvas.save();
    canvas.scale(scale);
    canvas.drawCircle(
      point,
      layout.beadRadius * 2.5 * (0.9 + grow),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.9
        ..color = StonePalette.active.light.withValues(alpha: opacity),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant HaloPainter oldDelegate) =>
      oldDelegate.layout != layout ||
      oldDelegate.beadCount != beadCount ||
      oldDelegate.progress != progress ||
      oldDelegate.enabled != enabled;
}
