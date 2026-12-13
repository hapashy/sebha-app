import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sebha/presentation/controller/sebha_ui_state.dart';
import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../../sebha/presentation/strand/strand_view.dart';
import '../../../sebha/presentation/widgets/app_backdrop.dart';
import '../../../sebha/presentation/widgets/app_buttons.dart';
import '../../../sebha/presentation/widgets/app_icons.dart';
import '../../../sebha/presentation/widgets/back_to_sections.dart';
import '../../../sebha/presentation/widgets/hint_line.dart';
import '../widgets/crown_art.dart';
import '../../../sebha/presentation/widgets/stage_metrics.dart';
import '../../domain/entities/adhkar_category.dart';
import '../../domain/entities/adhkar_item.dart';
import '../../domain/entities/session_progress.dart';
import '../../domain/usecases/tap_session.dart';
import '../providers/sections_providers.dart';

/// One section, read item by item on the same strand as the counter.
///
/// Each item is counted to its own number; when it reaches that number the
/// section moves to the next item and the count starts again at zero. The last
/// item leaves the section finished, and the screen offers to start it over.
class CategoryScreen extends ConsumerStatefulWidget {
  const CategoryScreen({super.key, required this.categoryId});

  final String categoryId;

  @override
  ConsumerState<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends ConsumerState<CategoryScreen> {
  static const Duration _flashLifetime = Duration(milliseconds: 1600);

  Timer? _flashTimer;
  String _hint = AppStrings.sessionTapHint;
  bool _hintLive = false;

  @override
  void dispose() {
    _flashTimer?.cancel();
    super.dispose();
  }

  void _flash(String text) {
    _flashTimer?.cancel();
    setState(() {
      _hint = text;
      _hintLive = true;
    });
    _flashTimer = Timer(_flashLifetime, () {
      if (!mounted) return;
      setState(() {
        _hint = AppStrings.sessionTapHint;
        _hintLive = false;
      });
    });
  }

  Future<void> _tap(AdhkarCategory category) async {
    final TapSessionResult? result =
        await ref.read(sebhaControllerProvider.notifier).tapSession(category);
    if (!mounted || result == null) return;
    if (!result.itemCompleted) return;

    _flash(result.sessionCompleted
        ? AppStrings.sessionDone
        : AppStrings.itemDoneNext);
  }

  Future<void> _move(AdhkarCategory category, int index) =>
      ref.read(sebhaControllerProvider.notifier).moveSession(category, index);

  Future<void> _reset(AdhkarCategory category) =>
      ref.read(sebhaControllerProvider.notifier).resetSession(category);

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<AdhkarCategory>> loaded =
        ref.watch(adhkarCategoriesProvider);
    final AdhkarCategory? category =
        _find(loaded.value ?? const <AdhkarCategory>[], widget.categoryId);
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    final Widget body;
    if (category == null) {
      body = Center(
        child: Text(
          loaded.isLoading ? AppStrings.loading : AppStrings.sectionUnavailable,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 13,
            color: AppColors.creamFaint,
          ),
        ),
      );
    } else {
      final SessionProgress progress = ui.sessions[category.id] ??
          SessionProgress.start(category.id);
      final AdhkarItem? item = category.itemOrNull(progress.index);

      body = item == null
          ? _FinishedView(
              category: category,
              crowns: category.id == AppStrings.crownsId,
              onStartOver: () => _reset(category),
              onBack: () => Navigator.of(context).maybePop(),
            )
          : _CountingView(
              category: category,
              item: item,
              progress: progress,
              crowns: category.id == AppStrings.crownsId,
              hint: _hint,
              hintLive: _hintLive,
              onReset: () => _reset(category),
              onPrevious:
                  progress.index > 0 ? () => _move(category, progress.index - 1) : null,
              onNext: progress.index + 1 < category.length
                  ? () => _move(category, progress.index + 1)
                  : null,
            );
    }

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: category == null ? null : () => _tap(category),
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: AppBackdrop()),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  safe.top + 12,
                  18,
                  safe.bottom + 12,
                ),
                child: body,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static AdhkarCategory? _find(List<AdhkarCategory> all, String id) {
    for (final AdhkarCategory category in all) {
      if (category.id == id) return category;
    }
    return null;
  }
}

class _SessionTopBar extends StatelessWidget {
  const _SessionTopBar({
    required this.title,
    required this.position,
    required this.onBack,
    this.onReset,
  });

  final String title;
  final String position;
  final VoidCallback onBack;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        BackToSections(onTap: onBack),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cream,
                ),
              ),
              if (position.isNotEmpty) ...<Widget>[
                const SizedBox(height: 2),
                Text(
                  position,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 11,
                    color: AppColors.creamFaint,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (onReset != null)
          IconTile(
            semanticLabel: AppStrings.resetSession,
            onTap: onReset!,
            child: const ResetIcon(color: Color(0xD1F7F0E4)),
          ),
      ],
    );
  }
}

class _CountingView extends StatelessWidget {
  const _CountingView({
    required this.category,
    required this.item,
    required this.progress,
    required this.crowns,
    required this.hint,
    required this.hintLive,
    required this.onReset,
    required this.onPrevious,
    required this.onNext,
  });

  final AdhkarCategory category;
  final AdhkarItem item;
  final SessionProgress progress;

  /// «التيجان السبعة»: the crown takes the place of the strand.
  final bool crowns;

  final String hint;
  final bool hintLive;
  final VoidCallback onReset;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  /// The words, in the family the dhikr is read in.
  Widget _dhikrText() => Text(
    item.text,
    textAlign: TextAlign.center,
    style: const TextStyle(
      fontFamily: AppFonts.amiri,
      fontSize: 19,
      height: 1.95,
      color: AppColors.goldHigh,
      shadows: <Shadow>[Shadow(color: Color(0x4DE7C583), blurRadius: 26)],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final StageMetrics metrics = StageMetrics.of(context);

    // The strand draws at most a hundred stones; a longer count keeps its real
    // number on the counter and its shape on the strand.
    final int beads = item.count > 100 ? 100 : item.count;
    final int lit = ((progress.count / item.count) * beads).round().clamp(0, beads);

    return Column(
      children: <Widget>[
        _SessionTopBar(
          title: category.name,
          position: AppStrings.itemPosition(progress.index + 1, category.length),
          onBack: () => Navigator.of(context).maybePop(),
          onReset: onReset,
        ),
        if (crowns) ...<Widget>[
          const SizedBox(height: 8),
          CrownStrip(
            total: category.length,
            current: progress.index,
            wornCount: progress.index,
          ),
        ],
        const SizedBox(height: 12),
        Expanded(
          child: crowns
              ? LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints box) {
                    return SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 4,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: box.maxHeight),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(
                              item.name,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontFamily: AppFonts.cairo,
                                fontSize: 12,
                                letterSpacing: 2.6,
                                color: AppColors.creamFaint,
                              ),
                            ),
                            const SizedBox(height: 2),
                            CrownStage(
                              stone: CrownTones.of(item.order),
                              progress: crownFraction(
                                progress.count,
                                item.count,
                              ),
                              worn: progress.count >= item.count,
                              pulse: progress.index * 1000 + progress.count,
                            ),
                            const SizedBox(height: 10),
                            _dhikrText(),
                          ],
                        ),
                      ),
                    );
                  },
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 2,
                    vertical: 4,
                  ),
                  child: Center(child: _dhikrText()),
                ),
        ),
        if (item.source.isNotEmpty) ...<Widget>[
          const SizedBox(height: 6),
          Text(
            item.source,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 10.5,
              height: 1.6,
              color: AppColors.creamFaint,
            ),
          ),
        ],
        const SizedBox(height: 10),
        _CountRow(
          count: progress.count,
          target: item.count,
          fraction: progress.count / item.count,
          metrics: metrics,
        ),
        const SizedBox(height: 10),
        if (!crowns)
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: metrics.strandMaxWidth),
            child: StrandView(beadCount: beads, progress: lit),
          ),
        const SizedBox(height: 4),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            if (onPrevious != null)
              TextAction(label: AppStrings.previousItem, onTap: onPrevious),
            if (onPrevious != null && onNext != null) const SizedBox(width: 18),
            if (onNext != null)
              TextAction(label: AppStrings.nextItem, onTap: onNext),
          ],
        ),
        const SizedBox(height: 2),
        HintLine(
          text: hint,
          live: hintLive,
          undoAvailable: false,
          onUndo: () {},
        ),
      ],
    );
  }
}

class _CountRow extends StatelessWidget {
  const _CountRow({
    required this.count,
    required this.target,
    required this.fraction,
    required this.metrics,
  });

  final int count;
  final int target;
  final double fraction;
  final StageMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Row(
          mainAxisSize: MainAxisSize.min,
          textDirection: TextDirection.ltr,
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: <Widget>[
            Text(
              AppStrings.grouped(count),
              style: TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: metrics.countFor(count),
                fontWeight: FontWeight.w300,
                height: 0.92,
                letterSpacing: metrics.countFor(count) * -0.035,
                color: AppColors.countInk,
                fontFeatures: const <FontFeature>[
                  FontFeature.tabularFigures(),
                ],
                shadows: const <Shadow>[
                  Shadow(color: Color(0x38E7C583), blurRadius: 46),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Text(
              '/ $target',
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
        ),
        SizedBox(height: metrics.progressTopMargin),
        Container(
          width: metrics.progressWidth,
          height: 2,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: const Color(0x17F7F0E4),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FractionallySizedBox(
              widthFactor: fraction.clamp(0.0, 1.0),
              child: const ColoredBox(
                color: AppColors.gold,
                child: SizedBox(height: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FinishedView extends StatelessWidget {
  const _FinishedView({
    required this.category,
    required this.crowns,
    required this.onStartOver,
    required this.onBack,
  });

  final AdhkarCategory category;
  final bool crowns;
  final VoidCallback onStartOver;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _SessionTopBar(
          title: category.name,
          position: '',
          onBack: onBack,
        ),
        const Spacer(),
        Text(
          crowns ? AppStrings.crownWorn : AppStrings.sessionDone,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 11,
            letterSpacing: 3.1,
            color: AppColors.creamFaint,
          ),
        ),
        const SizedBox(height: 10),
        if (crowns) ...<Widget>[
          CrownStrip(
            total: category.length,
            current: -1,
            wornCount: category.length,
            size: 30,
          ),
          const SizedBox(height: 12),
        ],
        Text(
          crowns ? AppStrings.crownsDoneTitle : category.name,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.amiri,
            fontSize: 26,
            height: 1.5,
            color: AppColors.goldHigh,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          crowns
              ? AppStrings.crownsDoneBody
              : AppStrings.sessionDoneBody(category.name),
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 12,
            height: 1.8,
            color: Color(0xB8F7F0E4),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          AppStrings.sectionProgress(category.length, category.length),
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 11.5,
            color: AppColors.creamFaint,
          ),
        ),
        const Spacer(),
        GoldButton(label: AppStrings.startOver, onTap: onStartOver),
        const SizedBox(height: 8),
        OutlineButton(label: AppStrings.back, onTap: onBack),
      ],
    );
  }
}
