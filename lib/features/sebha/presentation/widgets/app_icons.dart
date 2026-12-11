import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// The top-bar icons, drawn to the web app's own 24x24 paths so the shapes and
/// the 1.6 stroke weight are the same as the web build.
class ResetIcon extends StatelessWidget {
  const ResetIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _ResetPainter(color));
}

class SpeakerIcon extends StatelessWidget {
  const SpeakerIcon({
    super.key,
    required this.color,
    required this.muted,
    this.size = 20,
  });

  final Color color;
  final bool muted;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _SpeakerPainter(color, muted: muted),
      );
}

class PickIcon extends StatelessWidget {
  const PickIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _PickPainter(color));
}

/// The way back, pointing the way the reader reads.
class BackIcon extends StatelessWidget {
  const BackIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _BackPainter(color),
      );
}

/// The grip a row is dragged by.
class GripIcon extends StatelessWidget {
  const GripIcon({super.key, required this.color, this.size = 20});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _GripPainter(color),
      );
}

/// The check on the chosen row of the picker.
class TickIcon extends StatelessWidget {
  const TickIcon({super.key, required this.color, this.size = 16});

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _TickPainter(color));
}

abstract class _IconPainter extends CustomPainter {
  const _IconPainter(this.color);

  final Color color;

  Paint get stroke => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..color = color;

  @override
  bool shouldRepaint(covariant _IconPainter oldDelegate) =>
      oldDelegate.color != color;
}

class _ResetPainter extends _IconPainter {
  const _ResetPainter(super.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    // The open ring, nearly closed, with its gap at the top left.
    canvas.drawArc(
      Rect.fromCircle(center: const Offset(12, 12), radius: 8.5),
      math.pi,
      -314.1 * math.pi / 180,
      false,
      stroke,
    );
    // The arrow head on the ring's end.
    canvas.drawPath(
      Path()
        ..moveTo(3.2, 4.6)
        ..lineTo(3.2, 8.8)
        ..lineTo(7.4, 8.8),
      stroke,
    );
    canvas.restore();
  }
}

class _SpeakerPainter extends _IconPainter {
  const _SpeakerPainter(super.color, {required this.muted});

  final bool muted;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);

    canvas.drawPath(
      Path()
        ..moveTo(4, 9.6)
        ..lineTo(7.1, 9.6)
        ..lineTo(12, 5.8)
        ..lineTo(12, 18.2)
        ..lineTo(7.1, 14.4)
        ..lineTo(4, 14.4)
        ..close(),
      Paint()..color = color,
    );

    if (muted) {
      canvas.drawPath(
        Path()
          ..moveTo(15.4, 9.8)
          ..lineTo(20.2, 14.2),
        stroke,
      );
      canvas.drawPath(
        Path()
          ..moveTo(20.2, 9.8)
          ..lineTo(15.4, 14.2),
        stroke,
      );
    } else {
      canvas.drawPath(
        Path()
          ..moveTo(15.2, 9.3)
          ..quadraticBezierTo(17.37, 12, 15.2, 14.7),
        stroke,
      );
      canvas.drawPath(
        Path()
          ..moveTo(17.7, 6.9)
          ..quadraticBezierTo(21.94, 12, 17.7, 17.1),
        stroke,
      );
    }

    canvas.restore();
  }
}

class _PickPainter extends _IconPainter {
  const _PickPainter(super.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    canvas.drawPath(
      Path()
        ..moveTo(4, 6)
        ..lineTo(20, 6)
        ..moveTo(4, 12)
        ..lineTo(20, 12)
        ..moveTo(4, 18)
        ..lineTo(14, 18),
      stroke,
    );
    canvas.drawCircle(const Offset(18.5, 18), 1.4, Paint()..color = color);
    canvas.restore();
  }
}

class _BackPainter extends _IconPainter {
  const _BackPainter(super.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    // Right to left: back is a chevron pointing right.
    canvas.drawPath(
      Path()
        ..moveTo(9.5, 5.5)
        ..lineTo(16, 12)
        ..lineTo(9.5, 18.5),
      stroke,
    );
    canvas.restore();
  }
}

class _GripPainter extends _IconPainter {
  const _GripPainter(super.color);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    final Paint dot = Paint()..color = color;
    for (final double y in <double>[8, 12, 16]) {
      canvas.drawCircle(Offset(9, y), 1.1, dot);
      canvas.drawCircle(Offset(15, y), 1.1, dot);
    }
    canvas.restore();
  }
}

class _TickPainter extends CustomPainter {
  const _TickPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24);
    canvas.drawPath(
      Path()
        ..moveTo(20, 6.5)
        ..lineTo(9.6, 17)
        ..lineTo(4, 11.6),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TickPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// A 42 by 42 button in the top bar, with the pressed state the web build has:
/// it shrinks a little and the surface lightens.
class IconTile extends StatefulWidget {
  const IconTile({
    super.key,
    required this.child,
    required this.onTap,
    required this.semanticLabel,
    this.quiet = false,
  });

  final Widget child;
  final VoidCallback onTap;
  final String semanticLabel;

  /// The muted speaker: dimmer, and almost without a border.
  final bool quiet;

  @override
  State<IconTile> createState() => _IconTileState();
}

class _IconTileState extends State<IconTile> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.94 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: widget.quiet
                    ? const Color(0x0FF7F0E4)
                    : AppColors.line,
              ),
              color: widget.quiet
                  ? const Color(0x04F7F0E4)
                  : (_pressed ? const Color(0x17F7F0E4) : AppColors.creamWash),
            ),
            child: Center(child: widget.child),
          ),
        ),
      ),
    );
  }
}
