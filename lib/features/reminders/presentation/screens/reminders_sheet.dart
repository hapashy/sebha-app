import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sebha/presentation/controller/sebha_ui_state.dart';
import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../../sebha/presentation/widgets/app_buttons.dart';
import '../../domain/entities/reminder_slot.dart';
import '../../domain/entities/reminders.dart';
import '../../domain/usecases/update_reminder.dart';

/// The reminder settings: a time and an on/off for the morning and for the
/// evening, each pointing at its own section.
class RemindersSheet extends ConsumerStatefulWidget {
  const RemindersSheet({super.key});

  @override
  ConsumerState<RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends ConsumerState<RemindersSheet> {
  String? _notice;

  Future<void> _apply(ReminderSlot slot) async {
    final UpdateReminderResult? result =
        await ref.read(sebhaControllerProvider.notifier).setReminder(slot);
    if (!mounted || result == null) return;

    setState(() {
      _notice = result.permissionDenied
          ? AppStrings.reminderPermissionDenied
          : AppStrings.reminderSaved;
    });
  }

  Future<void> _pickTime(ReminderSlot slot) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: slot.hour, minute: slot.minute),
      helpText: AppStrings.reminders,
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.dark(
              primary: AppColors.gold,
              onPrimary: AppColors.chipInk,
              surface: AppColors.cardTop,
              onSurface: AppColors.cream,
            ),
          ),
          child: child ?? const SizedBox.shrink(),
        ),
      ),
    );
    if (picked == null || !mounted) return;

    await _apply(slot.copyWith(hour: picked.hour, minute: picked.minute));
  }

  @override
  Widget build(BuildContext context) {
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final Reminders reminders = ui.reminders;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
        decoration: const BoxDecoration(
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
          border: Border(top: BorderSide(color: Color(0x1FF7F0E4))),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.sheetTop, AppColors.sheetBottom],
            stops: <double>[0, 0.7],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Center(
              child: Container(
                width: 38,
                height: 4,
                margin: const EdgeInsets.only(top: 6, bottom: 14),
                decoration: BoxDecoration(
                  color: const Color(0x2EF7F0E4),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Row(
              children: <Widget>[
                const Expanded(
                  child: Text(
                    AppStrings.reminders,
                    style: TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.cream,
                    ),
                  ),
                ),
                TextAction(
                  label: AppStrings.done,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            const SizedBox(height: 6),
            const Text(
              AppStrings.reminderHint,
              style: TextStyle(
                fontFamily: AppFonts.cairo,
                fontSize: 11,
                height: 1.65,
                color: AppColors.creamFaint,
              ),
            ),
            const SizedBox(height: 12),
            _ReminderRow(
              slot: reminders.morning,
              label: AppStrings.morningReminder,
              section: AppStrings.sectionMorning,
              onToggle: (ReminderSlot slot) => _apply(
                slot.copyWith(enabled: !slot.enabled),
              ),
              onPickTime: _pickTime,
            ),
            const SizedBox(height: 10),
            _ReminderRow(
              slot: reminders.evening,
              label: AppStrings.eveningReminder,
              section: AppStrings.sectionEvening,
              onToggle: (ReminderSlot slot) => _apply(
                slot.copyWith(enabled: !slot.enabled),
              ),
              onPickTime: _pickTime,
            ),
            if (_notice != null) ...<Widget>[
              const SizedBox(height: 12),
              Text(
                _notice!,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11,
                  height: 1.65,
                  color: AppColors.creamFaint,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ReminderRow extends StatelessWidget {
  const _ReminderRow({
    required this.slot,
    required this.label,
    required this.section,
    required this.onToggle,
    required this.onPickTime,
  });

  final ReminderSlot slot;
  final String label;
  final String section;
  final ValueChanged<ReminderSlot> onToggle;
  final ValueChanged<ReminderSlot> onPickTime;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        color: AppColors.creamWash,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontFamily: AppFonts.cairo,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.cream,
                  ),
                ),
              ),
              _Toggle(
                on: slot.enabled,
                onTap: () => onToggle(slot),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Text(
                section,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11,
                  color: AppColors.creamFaint,
                ),
              ),
              const Spacer(),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onPickTime(slot),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0x33E7C583)),
                    color: const Color(0x14E7C583),
                  ),
                  child: Text(
                    slot.time,
                    textDirection: TextDirection.ltr,
                    style: const TextStyle(
                      fontFamily: AppFonts.cairo,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.6,
                      color: AppColors.goldHigh,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.on, required this.onTap});

  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Semantics(
        button: true,
        toggled: on,
        label: AppStrings.reminders,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: on ? const Color(0x55E7C583) : AppColors.line,
            ),
            color: on ? const Color(0x1FE7C583) : Colors.transparent,
          ),
          child: Text(
            on ? AppStrings.reminderOn : AppStrings.reminderOff,
            style: TextStyle(
              fontFamily: AppFonts.cairo,
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: on ? AppColors.gold : AppColors.creamFaint,
            ),
          ),
        ),
      ),
    );
  }
}
