import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import 'stage_metrics.dart';

/// The dhikr text, the number, and the hairline that fills as the count grows.
class CounterDisplay extends StatelessWidget {
  const CounterDisplay({
    super.key,
    required this.dhikrText,
    required this.count,
    required this.targetLabel,
    required this.progress,
    required this.fraction,
    required this.tapTick,
    required this.metrics,
  });

  final String dhikrText;
  final int count;
  final String targetLabel;
  final int progress;
  final double fraction;
  final int tapTick;
  final StageMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          dhikrText,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppFonts.amiri,
            fontSize: metrics.dhikrText,
            height: 1.95,
            color: AppColors.goldHigh,
            shadows: const <Shadow>[
              Shadow(color: Color(0x4DE7C583), blurRadius: 30),
              Shadow(color: Color(0x66000000), offset: Offset(0, 1)),
            ],
          ),
        ),
        const SizedBox(height: 6),
        _CounterRow(
          count: count,
          targetLabel: targetLabel,
          tapTick: tapTick,
          metrics: metrics,
        ),
        SizedBox(height: metrics.progressTopMargin),
        _ProgressLine(fraction: fraction, width: metrics.progressWidth),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _CounterRow extends StatelessWidget {
  const _CounterRow({
    required this.count,
    required this.targetLabel,
    required this.tapTick,
    required this.metrics,
  });

  final int count;
  final String targetLabel;
  final int tapTick;
  final StageMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      textDirection: TextDirection.ltr,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: <Widget>[
        _PoppingCount(
          value: count,
          tapTick: tapTick,
          style: TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: metrics.countFor(count),
            fontWeight: FontWeight.w300,
            height: 0.92,
            letterSpacing: metrics.countFor(count) * -0.035,
            color: AppColors.countInk,
            fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
            shadows: const <Shadow>[
              Shadow(color: Color(0x38E7C583), blurRadius: 46),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Text(
          targetLabel,
          // The counter reads left to right, so the slash stays before the
          // number instead of being reordered by the Arabic paragraph.
          textDirection: TextDirection.ltr,
          style: TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: metrics.target,
            fontWeight: FontWeight.w300,
            letterSpacing: 0.4,
            color: AppColors.creamFaint,
          ),
        ),
      ],
    );
  }
}

/// The number lifts by five percent on a tap and settles back, the way the web
/// build does it.
class _PoppingCount extends StatefulWidget {
  const _PoppingCount({
    required this.value,
    required this.tapTick,
    required this.style,
  });

  final int value;
  final int tapTick;
  final TextStyle style;

  @override
  State<_PoppingCount> createState() => _PoppingCountState();
}

class _PoppingCountState extends State<_PoppingCount>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 160),
  )..addStatusListener((AnimationStatus status) {
      if (status == AnimationStatus.completed) _controller.value = 0;
    });

  late final Animation<double> _scale = Tween<double>(begin: 1, end: 1.05)
      .animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

  @override
  void didUpdateWidget(covariant _PoppingCount oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tapTick != widget.tapTick) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: Text(AppStrings.grouped(widget.value), style: widget.style),
    );
  }
}

class _ProgressLine extends StatelessWidget {
  const _ProgressLine({required this.fraction, required this.width});

  final double fraction;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: 2,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: const Color(0x17F7F0E4),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOutCubic,
          width: width * fraction.clamp(0.0, 1.0),
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(2)),
            gradient: LinearGradient(
              colors: <Color>[AppColors.goldDeep, AppColors.goldHigh],
            ),
          ),
        ),
      ),
    );
  }
}
