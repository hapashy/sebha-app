import 'package:material_ui/material_ui.dart';

import 'strand_geometry.dart';
import 'strand_painter.dart';

/// The strand of stones, sized to the width it is given.
class StrandView extends StatefulWidget {
  const StrandView({
    super.key,
    required this.beadCount,
    required this.progress,
  });

  final int beadCount;
  final int progress;

  @override
  State<StrandView> createState() => _StrandViewState();
}

class _StrandViewState extends State<StrandView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _halo = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  late StrandLayout _layout = computeStrandLayout(widget.beadCount);
  late int _builtFor = widget.beadCount;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The ring is decoration: it stands still when the platform asks for less
    // motion, and stays still in tests.
    if (MediaQuery.disableAnimationsOf(context)) {
      if (_halo.isAnimating) _halo.stop();
    } else if (!_halo.isAnimating) {
      _halo.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant StrandView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.beadCount != _builtFor) {
      _layout = computeStrandLayout(widget.beadCount);
      _builtFor = widget.beadCount;
    }
  }

  @override
  void dispose() {
    _halo.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool animate = !MediaQuery.disableAnimationsOf(context);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : _layout.viewBox.width;

        return SizedBox(
          width: width,
          height: _layout.heightFor(width),
          child: Stack(
            clipBehavior: Clip.none,
            children: <Widget>[
              Positioned.fill(
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: StrandPainter(
                      layout: _layout,
                      beadCount: widget.beadCount,
                      progress: widget.progress,
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: CustomPaint(
                  painter: HaloPainter(
                    layout: _layout,
                    beadCount: widget.beadCount,
                    progress: widget.progress,
                    animation: _halo,
                    enabled: animate,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
