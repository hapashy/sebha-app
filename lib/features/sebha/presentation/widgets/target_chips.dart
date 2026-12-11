import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/sebha_target.dart';

/// 33, 99, 100 and open counting, right to left like the web app.
class TargetChips extends StatelessWidget {
  const TargetChips({
    super.key,
    required this.selected,
    required this.onSelect,
  });

  final SebhaTarget selected;
  final ValueChanged<SebhaTarget> onSelect;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      alignment: WrapAlignment.center,
      children: <Widget>[
        for (final SebhaTarget target in SebhaTarget.options)
          _Chip(
            target: target,
            selected: target == selected,
            onTap: () => onSelect(target),
          ),
      ],
    );
  }
}

class _Chip extends StatefulWidget {
  const _Chip({
    required this.target,
    required this.selected,
    required this.onTap,
  });

  final SebhaTarget target;
  final bool selected;
  final VoidCallback onTap;

  @override
  State<_Chip> createState() => _ChipState();
}

class _ChipState extends State<_Chip> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: widget.selected,
      label: AppStrings.targetChipAria(widget.target.count),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTap,
        onTapDown: (_) => setState(() => _pressed = true),
        onTapUp: (_) => setState(() => _pressed = false),
        onTapCancel: () => setState(() => _pressed = false),
        child: AnimatedScale(
          scale: _pressed ? 0.96 : 1,
          duration: const Duration(milliseconds: 120),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 17, vertical: 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              border: Border.all(
                color: widget.selected ? Colors.transparent : AppColors.line,
              ),
              color: widget.selected ? null : AppColors.creamWash,
              gradient: widget.selected
                  ? const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: <Color>[AppColors.chipTop, AppColors.chipBottom],
                    )
                  : null,
              boxShadow: widget.selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: AppColors.gold.withValues(alpha: 0.18),
                        blurRadius: 22,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Text(
              widget.target.label,
              style: TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 14,
                fontWeight:
                    widget.selected ? FontWeight.w600 : FontWeight.w500,
                color: widget.selected
                    ? AppColors.chipInk
                    : const Color(0xA8F7F0E4),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
