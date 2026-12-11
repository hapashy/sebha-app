import 'dart:math' as math;
import 'dart:ui';

/// Where the stones sit and how big they are, in the web app's own 360-wide
/// coordinate space, so the Flutter strand is the same shape as the web one.
class StrandLayout {
  const StrandLayout({
    required this.viewBox,
    required this.points,
    required this.beadRadius,
    required this.threadPath,
    required this.threadLength,
  });

  /// The coordinate space the strand is drawn in.
  final Size viewBox;

  /// One point per stone, evenly spaced along the cord.
  final List<Offset> points;

  /// The radius of a full-size stone.
  final double beadRadius;

  /// The cord: a single curve for the short strand, a draped polyline for the
  /// long one.
  final Path threadPath;

  final double threadLength;

  double get aspectRatio => viewBox.width / viewBox.height;

  /// The height this strand takes at [width].
  double heightFor(double width) => width * viewBox.height / viewBox.width;
}

/// The strand for [beadCount] stones.
///
/// Up to 40 stones it is one quadratic curve running from the bottom right to
/// the top left; beyond that it is a long arc draped across the stage.
StrandLayout computeStrandLayout(int beadCount) {
  final int count = beadCount < 1 ? 1 : beadCount;

  if (count <= 40) {
    const Offset start = Offset(326, 232);
    const Offset control = Offset(172, 226);
    const Offset end = Offset(34, 40);

    final _Curve curve = _sampleCurve((double t) {
      final double u = 1 - t;
      return Offset(
        u * u * start.dx + 2 * u * t * control.dx + t * t * end.dx,
        u * u * start.dy + 2 * u * t * control.dy + t * t * end.dy,
      );
    }, 600);

    final List<Offset> points = _evenPoints(curve, count);
    final double spacing = curve.length / math.max(1, count - 1);
    final Path thread = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(control.dx, control.dy, end.dx, end.dy);

    return StrandLayout(
      viewBox: const Size(360, 250),
      points: points,
      beadRadius: (spacing * 0.49).clamp(4.8, 6.6),
      threadPath: thread,
      threadLength: curve.length,
    );
  }

  const double centerX = 180;
  const double centerY = 252;
  const double radius = 186;
  const double startAngle = 340;
  const double endAngle = 200;

  final _Curve arc = _sampleCurve((double t) {
    final double angle = (startAngle + (endAngle - startAngle) * t) * math.pi / 180;
    return Offset(
      centerX + radius * math.cos(angle),
      centerY + radius * math.sin(angle),
    );
  }, 800);

  final List<Offset> points = _evenPoints(arc, count);
  final double spacing = arc.length / math.max(1, count - 1);

  // The cord of the long strand is drawn through 24 of the stones.
  final Path thread = Path()..moveTo(points.first.dx, points.first.dy);
  for (int i = 1; i < 24; i++) {
    final Offset point = points[((i * (count - 1)) / 23).round()];
    thread.lineTo(point.dx, point.dy);
  }

  return StrandLayout(
    viewBox: const Size(360, 212),
    points: points,
    beadRadius: (spacing * 0.47).clamp(2.3, 3.6),
    threadPath: thread,
    threadLength: arc.length,
  );
}

class _Curve {
  const _Curve({required this.points, required this.distances, required this.length});

  final List<Offset> points;
  final List<double> distances;
  final double length;
}

_Curve _sampleCurve(Offset Function(double t) at, int steps) {
  final List<Offset> points = <Offset>[];
  final List<double> distances = <double>[];

  Offset previous = at(0);
  points.add(previous);
  distances.add(0);
  double total = 0;

  for (int i = 1; i <= steps; i++) {
    final Offset point = at(i / steps);
    total += (point - previous).distance;
    points.add(point);
    distances.add(total);
    previous = point;
  }

  return _Curve(points: points, distances: distances, length: total);
}

/// [n] points spaced evenly along the curve, measured by arc length.
List<Offset> _evenPoints(_Curve curve, int n) {
  if (n == 1) return <Offset>[curve.points.first];

  final List<Offset> out = <Offset>[];
  int j = 0;

  for (int i = 0; i < n; i++) {
    final double target = curve.length * i / (n - 1);
    while (j < curve.points.length - 2 && curve.distances[j + 1] < target) {
      j++;
    }
    final Offset a = curve.points[j];
    final Offset b = curve.points[j + 1];
    final double span = curve.distances[j + 1] - curve.distances[j];
    final double t = span > 0 ? (target - curve.distances[j]) / span : 0;
    out.add(Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t));
  }

  return out;
}
