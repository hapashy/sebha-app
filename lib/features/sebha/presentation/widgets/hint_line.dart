import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';

/// The line under the chips: the standing hint, a short message after an
/// action, and the way back when there is one.
class HintLine extends StatelessWidget {
  const HintLine({
    super.key,
    required this.text,
    required this.live,
    required this.undoAvailable,
    required this.onUndo,
  });

  final String text;
  final bool live;
  final bool undoAvailable;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 17),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Flexible(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 11.5,
                letterSpacing: 0.23,
                color: live
                    ? const Color(0xB8F7F0E4)
                    : AppColors.creamFaint,
              ),
              child: Text(text, textAlign: TextAlign.center),
            ),
          ),
          if (undoAvailable) ...<Widget>[
            const SizedBox(width: 8),
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onUndo,
              child: Text(
                AppStrings.undo,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.gold,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.gold,
                  decorationThickness: 1,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
