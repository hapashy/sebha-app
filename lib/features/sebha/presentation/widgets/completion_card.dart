import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/dhikr.dart';
import 'app_buttons.dart';

/// The card that closes a round: the count, the noun, the reward when the
/// hadith promises one, and the line it comes from.
class CompletionCard extends StatefulWidget {
  const CompletionCard({
    super.key,
    required this.dhikr,
    required this.count,
    required this.onNewRound,
    required this.onKeepGoing,
  });

  final Dhikr dhikr;
  final int count;
  final VoidCallback onNewRound;
  final VoidCallback onKeepGoing;

  @override
  State<CompletionCard> createState() => _CompletionCardState();
}

class _CompletionCardState extends State<CompletionCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = math.min(330, MediaQuery.sizeOf(context).width - 48);

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_controller.value);
        return Opacity(
          opacity: t,
          child: Stack(
            children: <Widget>[
              const Positioned.fill(child: _OverlayWash()),
              Center(
                child: Transform.translate(
                  offset: Offset(0, (1 - t) * 14),
                  child: Transform.scale(
                    scale: 0.98 + 0.02 * t,
                    child: SizedBox(width: width, child: child),
                  ),
                ),
              ),
            ],
          ),
        );
      },
      child: _Card(
        dhikr: widget.dhikr,
        count: widget.count,
        onNewRound: widget.onNewRound,
        onKeepGoing: widget.onKeepGoing,
      ),
    );
  }
}

class _OverlayWash extends StatelessWidget {
  const _OverlayWash();

  @override
  Widget build(BuildContext context) {
    return BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(0, -0.16),
            radius: 0.9,
            colors: <Color>[Color(0xB8261A0E), Color(0xEB06040A)],
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({
    required this.dhikr,
    required this.count,
    required this.onNewRound,
    required this.onKeepGoing,
  });

  final Dhikr dhikr;
  final int count;
  final VoidCallback onNewRound;
  final VoidCallback onKeepGoing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: const Color(0x33E7C583)),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[AppColors.cardTop, AppColors.cardBottom],
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(color: Color(0x8C000000), blurRadius: 70, offset: Offset(0, 30)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Container(
            width: 56,
            height: 1,
            margin: const EdgeInsets.only(bottom: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  Color(0x00E7C583),
                  AppColors.gold,
                  Color(0x00E7C583),
                ],
              ),
            ),
          ),
          Text(
            AppStrings.completed,
            style: const TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 11,
              letterSpacing: 3.1,
              color: AppColors.creamFaint,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$count',
            style: const TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 64,
              fontWeight: FontWeight.w200,
              height: 1,
              letterSpacing: -1.9,
              color: AppColors.countInk,
              fontFeatures: <FontFeature>[FontFeature.tabularFigures()],
              shadows: <Shadow>[Shadow(color: Color(0x4DE7C583), blurRadius: 40)],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            dhikr.unit,
            style: const TextStyle(
              fontFamily: AppFonts.amiri,
              fontSize: 18,
              height: 1.8,
              color: Color(0xD1F7F0E4),
            ),
          ),
          if (dhikr.hasPayoff) ...<Widget>[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0x2EE7C583)),
                color: const Color(0x14E7C583),
              ),
              child: Text(
                AppStrings.payoff(dhikr.payoff(count)),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 13,
                  height: 1.7,
                  color: AppColors.goldHigh,
                ),
              ),
            ),
          ],
          if (dhikr.hasSource) ...<Widget>[
            const SizedBox(height: 14),
            Text(
              dhikr.source,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 11,
                height: 1.65,
                color: AppColors.creamFaint,
              ),
            ),
          ],
          const SizedBox(height: 20),
          GoldButton(label: AppStrings.newRound, onTap: onNewRound),
          const SizedBox(height: 8),
          OutlineButton(label: AppStrings.keepGoing, onTap: onKeepGoing),
        ],
      ),
    );
  }
}
