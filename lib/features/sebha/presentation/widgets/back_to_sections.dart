import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import 'app_icons.dart';

/// The way back to the list of adhkar, labelled so it says where it goes.
///
/// It sits in the header of a screen that was opened from the list (a section,
/// or the counter) and does exactly what the system's back does: pop one route
/// back to the list. One tap, no gesture needed.
class BackToSections extends StatelessWidget {
  const BackToSections({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: AppStrings.sectionsTitle,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.line),
            color: AppColors.creamWash,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const BackIcon(color: Color(0xB8F7F0E4), size: 14),
              const SizedBox(width: 5),
              Text(
                AppStrings.sectionsTitle,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xB8F7F0E4),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
