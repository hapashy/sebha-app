import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../sebha/presentation/controller/sebha_controller.dart';
import '../../../sebha/presentation/controller/sebha_ui_state.dart';
import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../../sebha/presentation/widgets/app_buttons.dart';
import '../../domain/entities/notification_settings.dart';
import '../../domain/entities/place.dart';
import '../../domain/entities/prayer_id.dart';
import '../../domain/entities/reminder_slot.dart';
import '../../domain/entities/reminders.dart';
import '../../domain/usecases/save_reminder_settings.dart';
import '../providers/reminders_providers.dart';
import 'place_picker_sheet.dart';

/// The notification settings: one master switch, the five prayers with the
/// clock time each is at today, how long after the prayer the reminder comes,
/// the two adhkar reminders, and the place the times are calculated for.
///
/// Everything here is his to set. A refused permission is said plainly instead
/// of leaving a switch on that will never fire.
class RemindersSheet extends ConsumerStatefulWidget {
  const RemindersSheet({super.key});

  @override
  ConsumerState<RemindersSheet> createState() => _RemindersSheetState();
}

class _RemindersSheetState extends ConsumerState<RemindersSheet> {
  String? _notice;

  Future<void> _save(Future<ReminderSaveResult?> Function() action) async {
    final ReminderSaveResult? result = await action();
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

    await _save(
      () => ref.read(sebhaControllerProvider.notifier).setReminder(
            slot.copyWith(hour: picked.hour, minute: picked.minute),
          ),
    );
  }

  Future<void> _pickPlace(Place current) async {
    final Place? picked = await showModalBottomSheet<Place>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => PlacePickerSheet(selected: current),
    );
    if (picked == null || !mounted) return;
    await _save(() => ref.read(sebhaControllerProvider.notifier).setPlace(picked));
  }

  /// The five prayers of today, as clock times, or an empty map while the
  /// calculation is not available.
  Map<PrayerId, DateTime> _todayPrayers(Place place) {
    try {
      return ref.read(prayerTimeSourceProvider).timesFor(DateTime.now(), place);
    } on Object {
      return const <PrayerId, DateTime>{};
    }
  }

  static String _clock(DateTime at) {
    final DateTime local = at.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final SebhaUiState ui = ref.watch(sebhaControllerProvider);
    final NotificationSettings settings = ui.state.notifications;
    final Reminders adhkar = ui.state.reminders;
    final Map<PrayerId, DateTime> prayers = _todayPrayers(settings.place);
    final SebhaController controller = ref.read(sebhaControllerProvider.notifier);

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
        child: SingleChildScrollView(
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
                      AppStrings.notifications,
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
              const SizedBox(height: 10),
              _Card(
                child: _SwitchRow(
                  title: AppStrings.notificationsMaster,
                  subtitle: settings.enabled
                      ? AppStrings.notificationsMasterSummary
                      : AppStrings.notificationsOffHint,
                  on: settings.enabled,
                  onTap: () => _save(
                    () => controller.setNotificationsEnabled(!settings.enabled),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Opacity(
                opacity: settings.enabled ? 1 : 0.45,
                child: IgnorePointer(
                  ignoring: !settings.enabled,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const _GroupTitle(AppStrings.prayersGroup),
                      const SizedBox(height: 6),
                      for (final PrayerId prayer in PrayerId.ordered) ...<Widget>[
                        _Card(
                          child: _SwitchRow(
                            title: prayer.arabicName,
                            subtitle: prayers[prayer] == null
                                ? AppStrings.prayersNotReady
                                : AppStrings.reminderAt(
                                    _clock(prayers[prayer]!)),
                            on: settings.prayerEnabled(prayer),
                            onTap: () => _save(
                              () => controller.setPrayer(
                                  prayer, !settings.prayerEnabled(prayer)),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                      ],
                      _Card(
                        child: _OffsetRow(
                          minutes: settings.prayerOffsetMinutes,
                          onChanged: (int minutes) => _save(
                            () => controller.setPrayerOffset(minutes),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const _GroupTitle(AppStrings.adhkarGroup),
                      const SizedBox(height: 6),
                      _Card(
                        child: _ReminderRow(
                          slot: adhkar.morning,
                          label: AppStrings.morningReminder,
                          section: AppStrings.sectionMorning,
                          onToggle: (ReminderSlot slot) => _save(
                            () => controller
                                .setReminder(slot.copyWith(enabled: !slot.enabled)),
                          ),
                          onPickTime: _pickTime,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _Card(
                        child: _ReminderRow(
                          slot: adhkar.evening,
                          label: AppStrings.eveningReminder,
                          section: AppStrings.sectionEvening,
                          onToggle: (ReminderSlot slot) => _save(
                            () => controller
                                .setReminder(slot.copyWith(enabled: !slot.enabled)),
                          ),
                          onPickTime: _pickTime,
                        ),
                      ),
                      const SizedBox(height: 14),
                      const _GroupTitle(AppStrings.placeTitle),
                      const SizedBox(height: 6),
                      _Card(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => _pickPlace(settings.place),
                          child: Row(
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  settings.place.name,
                                  style: const TextStyle(
                                    fontFamily: AppFonts.cairo,
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.cream,
                                  ),
                                ),
                              ),
                              Text(
                                AppStrings.chooseCity,
                                style: const TextStyle(
                                  fontFamily: AppFonts.cairo,
                                  fontSize: 11,
                                  color: AppColors.gold,
                                ),
                              ),
                              const SizedBox(width: 6),
                              const Icon(Icons.chevron_left,
                                  size: 16, color: AppColors.gold),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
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
      ),
    );
  }
}

class _GroupTitle extends StatelessWidget {
  const _GroupTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        fontFamily: AppFonts.cairo,
        fontSize: 11.5,
        fontWeight: FontWeight.w600,
        color: AppColors.creamFaint,
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.line),
        color: AppColors.creamWash,
      ),
      child: child,
    );
  }
}

/// A title, a line under it, and the switch on the far side.
class _SwitchRow extends StatelessWidget {
  const _SwitchRow({
    required this.title,
    required this.subtitle,
    required this.on,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.cream,
                ),
              ),
              if (subtitle.isNotEmpty) ...<Widget>[
                const SizedBox(height: 3),
                Text(
                  subtitle,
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
        const SizedBox(width: 10),
        _Toggle(on: on, onTap: onTap),
      ],
    );
  }
}

class _OffsetRow extends StatelessWidget {
  const _OffsetRow({required this.minutes, required this.onChanged});

  final int minutes;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const Text(
          AppStrings.offsetTitle,
          style: TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.cream,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            _StepButton(
              label: '−',
              onTap: minutes <= NotificationSettings.minOffsetMinutes
                  ? null
                  : () => onChanged(minutes - 5),
            ),
            Expanded(
              child: Text(
                AppStrings.offsetMinutes(minutes),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: AppFonts.cairo,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.goldHigh,
                ),
              ),
            ),
            _StepButton(
              label: '+',
              onTap: minutes >= NotificationSettings.maxOffsetMinutes
                  ? null
                  : () => onChanged(minutes + 5),
            ),
          ],
        ),
      ],
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final bool live = onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: live ? const Color(0x33E7C583) : AppColors.line,
          ),
          color: live ? const Color(0x14E7C583) : Colors.transparent,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppFonts.cairo,
            fontSize: 15,
            height: 1.1,
            fontWeight: FontWeight.w600,
            color: live ? AppColors.gold : AppColors.creamFaint,
          ),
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
    return Column(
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
            _Toggle(on: slot.enabled, onTap: () => onToggle(slot)),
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
