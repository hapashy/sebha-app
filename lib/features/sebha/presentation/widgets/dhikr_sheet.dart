import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/dhikr_entry.dart';
import 'app_icons.dart';

/// The picker: every dhikr in the owner's list, in their order, with the line
/// it comes from, and the way into the list's settings.
class DhikrSheet extends StatefulWidget {
  const DhikrSheet({
    super.key,
    required this.entries,
    required this.selectedId,
    required this.onSelect,
    required this.onClose,
    required this.onManage,
  });

  final List<DhikrEntry> entries;
  final String selectedId;
  final ValueChanged<String> onSelect;
  final VoidCallback onClose;
  final VoidCallback onManage;

  @override
  State<DhikrSheet> createState() => _DhikrSheetState();
}

class _DhikrSheetState extends State<DhikrSheet>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 280),
  )..forward();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double bottomInset = MediaQuery.paddingOf(context).bottom;
    final double maxHeight = MediaQuery.sizeOf(context).height * 0.92;

    return AnimatedBuilder(
      animation: _controller,
      builder: (BuildContext context, Widget? child) {
        final double t = Curves.easeOutCubic.transform(_controller.value);
        return Stack(
          children: <Widget>[
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: widget.onClose,
                child: Opacity(
                  opacity: t,
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                    child: const ColoredBox(color: AppColors.backdrop),
                  ),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Transform.translate(
                offset: Offset(0, (1 - t) * 24),
                child: Opacity(
                  opacity: t,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: maxHeight),
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(26),
                        ),
                        border: Border(
                          top: BorderSide(color: Color(0x1FF7F0E4)),
                        ),
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: <Color>[
                            AppColors.sheetTop,
                            AppColors.sheetBottom,
                          ],
                          stops: <double>[0, 0.7],
                        ),
                        boxShadow: <BoxShadow>[
                          BoxShadow(
                            color: Color(0x80000000),
                            blurRadius: 60,
                            offset: Offset(0, -24),
                          ),
                        ],
                      ),
                      padding: EdgeInsets.only(
                        top: 8,
                        left: 14,
                        right: 14,
                        bottom: bottomInset + 22,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          const _Grab(),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(6, 0, 6, 10),
                            child: Row(
                              children: <Widget>[
                                const Text(
                                  AppStrings.dhikrSheetTitle,
                                  style: TextStyle(
                                    fontFamily: AppFonts.cairo,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.7,
                                    color: AppColors.creamFaint,
                                  ),
                                ),
                                const Spacer(),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: widget.onManage,
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    child: Text(
                                      AppStrings.manageDhikr,
                                      style: TextStyle(
                                        fontFamily: AppFonts.cairo,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.gold,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Flexible(
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: widget.entries.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 4),
                              itemBuilder: (BuildContext context, int index) {
                                final DhikrEntry entry = widget.entries[index];
                                return _DhikrRow(
                                  entry: entry,
                                  selected: entry.id == widget.selectedId,
                                  onTap: () => widget.onSelect(entry.id),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Grab extends StatelessWidget {
  const _Grab();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 38,
        height: 4,
        margin: const EdgeInsets.only(top: 6, bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0x2EF7F0E4),
          borderRadius: BorderRadius.circular(99),
        ),
      ),
    );
  }
}

class _DhikrRow extends StatelessWidget {
  const _DhikrRow({
    required this.entry,
    required this.selected,
    required this.onTap,
  });

  final DhikrEntry entry;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final String foot = entry.dhikr.row.isNotEmpty
        ? entry.dhikr.row
        : AppStrings.countOf('${entry.count}');

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? const Color(0x42E7C583) : Colors.transparent,
          ),
          color: selected ? const Color(0x12E7C583) : Colors.transparent,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              entry.dhikr.text,
              textAlign: TextAlign.start,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontFamily: AppFonts.amiri,
                fontSize: 18,
                height: 1.75,
                color: AppColors.goldHigh,
              ),
            ),
            const SizedBox(height: 3),
            Row(
              children: <Widget>[
                Flexible(
                  child: Text(
                    entry.dhikr.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xD1F7F0E4),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  '·',
                  style: TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 11,
                    color: Color(0x47F7F0E4),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    foot,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 11,
                      color: AppColors.creamFaint,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Opacity(
                  opacity: selected ? 1 : 0,
                  child: const TickIcon(color: AppColors.gold),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
