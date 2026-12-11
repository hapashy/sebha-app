import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// The two bundled families: Cairo for the interface, Amiri for the dhikr text.
abstract final class AppFonts {
  static const String cairo = 'Cairo';
  static const String amiri = 'Amiri';
}

ThemeData buildAppTheme() {
  final ThemeData base = ThemeData(
    brightness: Brightness.dark,
    useMaterial3: true,
    fontFamily: AppFonts.cairo,
    scaffoldBackgroundColor: AppColors.ink,
    colorScheme: const ColorScheme.dark(
      surface: AppColors.ink,
      primary: AppColors.gold,
      onPrimary: AppColors.chipInk,
    ),
  );

  return base.copyWith(
    // Nothing here uses a Material ripple: every surface is drawn by hand.
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    textTheme: base.textTheme.apply(
      bodyColor: AppColors.cream,
      displayColor: AppColors.cream,
    ),
  );
}
