import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sebha/presentation/controller/sebha_ui_state.dart';
import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../../sebha/presentation/screens/sebha_screen.dart';
import '../../../sebha/presentation/widgets/app_backdrop.dart';
import '../../../sebha/presentation/widgets/app_buttons.dart';
import '../../../sebha/presentation/widgets/app_icons.dart';
import '../../../reminders/presentation/screens/reminders_sheet.dart';
import '../../domain/entities/adhkar_category.dart';
import '../../domain/entities/session_progress.dart';
import '../providers/sections_providers.dart';
import '../widgets/crown_art.dart';
import 'category_screen.dart';

/// What the app opens on: the sections, in the order they are said.
///
/// The morning and the evening adhkar open their own screen and are read item
/// by item. «تسبيح» opens the counter, with its own list, chips and recordings.
class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<AdhkarCategory>> loaded =
        ref.watch(adhkarCategoriesProvider);
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final List<AdhkarCategory> all =
        loaded.value ?? const <AdhkarCategory>[];
    final AdhkarCategory? morning = _find(all, 'morning');
    final AdhkarCategory? evening = _find(all, 'evening');
    final EdgeInsets safe = MediaQuery.paddingOf(context);

    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          const Positioned.fill(child: AppBackdrop()),
          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                safe.top + 22,
                18,
                safe.bottom + 16,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _Header(
                    onReminders: () => showModalBottomSheet<void>(
                      context: context,
                      backgroundColor: Colors.transparent,
                      // Seven reminders and a place do not fit a half sheet.
                      isScrollControlled: true,
                      useSafeArea: true,
                      builder: (_) => const RemindersSheet(),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: ListView(
                      children: <Widget>[
                        if (morning == null)
                          _SectionCard(
                            title: AppStrings.sectionMorning,
                            subtitle: loaded.isLoading
                                ? AppStrings.loading
                                : AppStrings.sectionUnavailable,
                          )
                        else
                          _adhkarCard(context, ui, morning),
                        const SizedBox(height: 10),
                        if (evening == null)
                          const _SectionCard(
                            title: AppStrings.sectionEvening,
                            subtitle: AppStrings.sectionUnavailable,
                            note: AppStrings.sectionUnavailableNote,
                          )
                        else
                          _adhkarCard(context, ui, evening),
                        const SizedBox(height: 10),
                        if (_find(all, AppStrings.crownsId) != null)
                          _crownsCard(
                            context,
                            ui,
                            _find(all, AppStrings.crownsId)!,
                          ),
                        const SizedBox(height: 10),
                        _SectionCard(
                          title: AppStrings.sectionTasbih,
                          subtitle: '${AppStrings.sectionTasbihNote} · '
                              '${AppStrings.adhkarCount(ui.entries.length)}',
                          action: AppStrings.openCounter,
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => const SebhaScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    AppStrings.sectionsFooter,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 10.5,
                      height: 1.6,
                      color: Color(0x3DF7F0E4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _adhkarCard(
    BuildContext context,
    SebhaUiState ui,
    AdhkarCategory category,
  ) {
    final SessionProgress progress =
        ui.sessions[category.id] ?? SessionProgress.start(category.id);
    final int done = progress.doneCount(category);
    final bool finished = progress.isDone(category);

    return _SectionCard(
      title: category.name,
      subtitle: finished
          ? AppStrings.sessionDone
          : AppStrings.sectionProgress(done, category.length),
      fraction: category.length == 0 ? 0 : done / category.length,
      finished: finished,
      action: AppStrings.openSection,
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => CategoryScreen(categoryId: category.id),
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

/// «التيجان السبعة»: seven crowns, each said to its own number, with the crown
/// of the one being said drawn in the middle of its screen.
Widget _crownsCard(
  BuildContext context,
  SebhaUiState ui,
  AdhkarCategory category,
) {
  final SessionProgress progress =
      ui.sessions[category.id] ?? SessionProgress.start(category.id);
  final int done = progress.doneCount(category);
  final bool finished = progress.isDone(category);

  return _SectionCard(
    title: category.name,
    subtitle: finished
        ? AppStrings.crownsDoneTitle
        : '${AppStrings.sectionCrownsNote} · '
            '${AppStrings.sectionProgress(done, category.length)}',
    mark: const CrownGlyph(size: 17),
    fraction: category.length == 0 ? 0 : done / category.length,
    finished: finished,
    action: AppStrings.openSection,
    onTap: () => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CategoryScreen(categoryId: category.id),
      ),
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.onReminders});

  final VoidCallback onReminders;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextAction(
            label: AppStrings.reminders,
            onTap: onReminders,
          ),
        ),
        Text(
          AppStrings.appName,
          style: const TextStyle(
            fontFamily: AppFonts.amiri,
            fontSize: 28,
            height: 1.55,
            color: AppColors.goldHigh,
            shadows: <Shadow>[Shadow(color: Color(0x4DE7C583), blurRadius: 26)],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          AppStrings.sectionsTagline,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 11.5,
            color: AppColors.creamFaint,
          ),
        ),
      ],
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    this.note,
    this.mark,
    this.fraction,
    this.finished = false,
    this.action,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final String? note;

  /// A small drawing in front of the title, for a section with its own mark.
  final Widget? mark;

  final double? fraction;
  final bool finished;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool open = onTap != null;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppColors.line),
          color: AppColors.creamWash,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Row(
              children: <Widget>[
                if (mark != null) ...<Widget>[mark!, const SizedBox(width: 8)],
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: open ? AppColors.cream : AppColors.creamFaint,
                    ),
                  ),
                ),
                if (finished) const TickIcon(color: AppColors.gold, size: 16),
                if (action != null) TextAction(label: action!, onTap: onTap),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: const TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 11.5,
                color: AppColors.creamFaint,
              ),
            ),
            if (fraction != null) ...<Widget>[
              const SizedBox(height: 10),
              _Bar(fraction: fraction!),
            ],
            if (note != null) ...<Widget>[
              const SizedBox(height: 8),
              Text(
                note!,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 10.5,
                  height: 1.65,
                  color: Color(0x42F7F0E4),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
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
    );
  }
}
