import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../controller/sebha_controller.dart';
import '../controller/sebha_ui_state.dart';
import '../providers/sebha_providers.dart';
import '../strand/strand_view.dart';
import '../widgets/app_backdrop.dart';
import '../widgets/app_icons.dart';
import '../widgets/completion_card.dart';
import '../widgets/counter_display.dart';
import '../widgets/dhikr_sheet.dart';
import '../widgets/hint_line.dart';
import '../widgets/sebha_top_bar.dart';
import '../widgets/stage_metrics.dart';
import '../widgets/target_chips.dart';
import 'adhkar_manager_screen.dart';

/// The whole app: one screen, tapped anywhere to count.
class SebhaScreen extends ConsumerStatefulWidget {
  const SebhaScreen({super.key});

  @override
  ConsumerState<SebhaScreen> createState() => _SebhaScreenState();
}

class _SebhaScreenState extends ConsumerState<SebhaScreen> {
  @override
  void initState() {
    super.initState();
    // Load the clip for the dhikr on screen before the first tap.
    Future<void>.microtask(() {
      if (!mounted) return;
      ref.read(sebhaControllerProvider.notifier).warmAudio();
    });
  }

  @override
  Widget build(BuildContext context) {
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final SebhaController controller = ref.read(sebhaControllerProvider.notifier);
    final StageMetrics metrics = StageMetrics.of(context);
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: controller.tap,
        child: Stack(
          children: <Widget>[
            const Positioned.fill(child: AppBackdrop()),
            Positioned.fill(
              child: Padding(
                padding: EdgeInsets.only(
                  top: safe.top + 12,
                  bottom: safe.bottom + 12,
                  left: 18,
                  right: 18,
                ),
                child: Column(
                  children: <Widget>[
                    _Breadcrumb(
                      onTap: () => Navigator.of(context).maybePop(),
                    ),
                    const SizedBox(height: 2),
                    SebhaTopBar(
                      dhikrName: ui.dhikr.name,
                      dhikrSource: ui.dhikr.source,
                      muted: ui.muted,
                      onReset: controller.reset,
                      onToggleMute: controller.toggleMute,
                      onOpenPicker: controller.openSheet,
                    ),
                    Expanded(child: _Stage(ui: ui, metrics: metrics)),
                    _Controls(
                      ui: ui,
                      controller: controller,
                    ),
                  ],
                ),
              ),
            ),
            if (ui.sheetOpen)
              Positioned.fill(
                child: DhikrSheet(
                  entries: ui.entries,
                  selectedId: ui.dhikr.id,
                  onSelect: controller.selectDhikr,
                  onClose: controller.closeSheet,
                  onManage: () {
                    controller.closeSheet();
                    Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AdhkarManagerScreen(),
                      ),
                    );
                  },
                ),
              ),
            if (ui.completionVisible)
              Positioned.fill(
                child: CompletionCard(
                  dhikr: ui.dhikr,
                  count: ui.count,
                  onNewRound: () => controller.dismissCompletion(restart: true),
                  onKeepGoing: () => controller.dismissCompletion(restart: false),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The way back to the sections, above the counter's own bar so the bar keeps
/// the web app's layout.
class _Breadcrumb extends StatelessWidget {
  const _Breadcrumb({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const BackIcon(color: Color(0x8AF7F0E4), size: 15),
              const SizedBox(width: 4),
              Text(
                AppStrings.sectionsTitle,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11.5,
                  color: Color(0x8AF7F0E4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stage extends StatelessWidget {
  const _Stage({required this.ui, required this.metrics});

  final SebhaUiState ui;
  final StageMetrics metrics;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                CounterDisplay(
                  dhikrText: ui.dhikr.text,
                  count: ui.count,
                  targetLabel: ui.targetLabel,
                  progress: ui.progress,
                  fraction: ui.progressFraction,
                  tapTick: ui.tapTick,
                  metrics: metrics,
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: metrics.strandMaxWidth),
                  child: StrandView(
                    beadCount: ui.beadCount,
                    progress: ui.progress,
                  ),
                ),
                Text(
                  ui.stoneLabel,
                  style: const TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 11,
                    letterSpacing: 0.66,
                    color: Color(0x4DF7F0E4),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({required this.ui, required this.controller});

  final SebhaUiState ui;
  final SebhaController controller;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        TargetChips(selected: ui.target, onSelect: controller.setTarget),
        const SizedBox(height: 10),
        HintLine(
          text: ui.hint,
          live: ui.hintLive,
          undoAvailable: ui.undoAvailable,
          onUndo: controller.undo,
        ),
      ],
    );
  }
}
