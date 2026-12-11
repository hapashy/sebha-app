import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// The warm light behind the counter, the violet wash at the top, and the fine
/// grain over both, the way the web app layers them.
class AppBackdrop extends StatelessWidget {
  const AppBackdrop({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _BackdropPainter(),
        size: Size.infinite,
        isComplex: true,
        willChange: false,
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _BackdropPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.ink);

    // 60% 42% at 50% 34%: the gold light the counter sits in.
    _ellipse(
      canvas,
      center: Offset(size.width * 0.5, size.height * 0.34),
      rx: size.width * 0.60,
      ry: size.height * 0.42,
      colors: const <Color>[Color(0x29E7C583), Color(0x00E7C583)],
      stops: const <double>[0, 0.7],
    );

    // 90% 60% at 50% 0%: the violet wash along the top edge.
    _ellipse(
      canvas,
      center: Offset(size.width * 0.5, 0),
      rx: size.width * 0.90,
      ry: size.height * 0.60,
      colors: const <Color>[Color(0x38785696), Color(0x0008060C)],
      stops: const <double>[0, 0.72],
    );

    _grain(canvas, size);
  }

  void _ellipse(
    Canvas canvas, {
    required Offset center,
    required double rx,
    required double ry,
    required List<Color> colors,
    required List<double> stops,
  }) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(rx, ry);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..shader = ui.Gradient.radial(
          Offset.zero,
          1,
          colors,
          stops,
          TileMode.clamp,
          null,
          null,
        ),
    );
    canvas.restore();
  }

  /// A very light film grain, so the flat areas are not dead flat.
  void _grain(Canvas canvas, Size size) {
    final math.Random random = math.Random(7);
    final Paint paint = Paint();
    final int count = (size.width * size.height / 900).round().clamp(200, 1600);
    for (int i = 0; i < count; i++) {
      final double alpha = 0.02 + random.nextDouble() * 0.03;
      paint.color = Colors.white.withValues(alpha: alpha);
      canvas.drawRect(
        Rect.fromLTWH(
          random.nextDouble() * size.width,
          random.nextDouble() * size.height,
          1,
          1,
        ),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BackdropPainter oldDelegate) => false;
}
