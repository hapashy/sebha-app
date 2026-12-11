import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import 'app_icons.dart';

/// The bar over the stage: the reset and the speaker on the right, the picker
/// on the left, and the dhikr's name and its source centred between them.
class SebhaTopBar extends StatelessWidget {
  const SebhaTopBar({
    super.key,
    required this.dhikrName,
    required this.dhikrSource,
    required this.muted,
    required this.onReset,
    required this.onToggleMute,
    required this.onOpenPicker,
  });

  final String dhikrName;
  final String dhikrSource;
  final bool muted;
  final VoidCallback onReset;
  final VoidCallback onToggleMute;
  final VoidCallback onOpenPicker;

  @override
  Widget build(BuildContext context) {
    final Widget head = Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text(
          dhikrName,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.15,
            color: AppColors.cream,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          dhikrSource,
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 11.5,
            height: 1.6,
            color: AppColors.creamFaint,
          ),
        ),
      ],
    );

    return Stack(
      children: <Widget>[
        // The centred head sizes the bar and keeps it centred on the whole bar,
        // not on the space left between the buttons.
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 88),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 280),
                child: head,
              ),
            ),
          ),
        ),
        Positioned.fill(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              IconTile(
                semanticLabel: AppStrings.resetCounter,
                onTap: onReset,
                child: ResetIcon(color: const Color(0xD1F7F0E4)),
              ),
              const SizedBox(width: 8),
              IconTile(
                semanticLabel: muted ? AppStrings.unmute : AppStrings.mute,
                onTap: onToggleMute,
                quiet: muted,
                child: SpeakerIcon(
                  muted: muted,
                  color: muted ? const Color(0x57F7F0E4) : const Color(0xD1F7F0E4),
                ),
              ),
              const Spacer(),
              IconTile(
                semanticLabel: AppStrings.changeDhikr,
                onTap: onOpenPicker,
                child: PickIcon(color: const Color(0xD1F7F0E4)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
