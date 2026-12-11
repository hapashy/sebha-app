import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';

import '../entities/reminder_slot.dart';
import '../entities/reminders.dart';
import '../repositories/reminder_scheduler.dart';

/// What changing one reminder did.
class UpdateReminderResult {
  const UpdateReminderResult({
    required this.state,
    required this.scheduled,
    required this.permissionDenied,
  });

  final SebhaState state;

  /// The system took the reminder.
  final bool scheduled;

  /// The owner asked for a reminder and the system would not allow one, so the
  /// screen can say so instead of pretending it is set.
  final bool permissionDenied;
}

/// Turns a reminder on or off, moves its time, or points it at another section.
///
/// The record is written first: what the owner chose is his, whether or not the
/// system agrees to fire it. Then the system is asked, and the answer comes back
/// so the screen can tell him the truth.
class UpdateReminder {
  const UpdateReminder(this._repository, this._scheduler);

  final SebhaRepository _repository;
  final ReminderScheduler _scheduler;

  /// Returns null when the time is not a real one or nothing changed.
  Future<UpdateReminderResult?> call(
    SebhaState state,
    ReminderSlot slot,
  ) async {
    if (!slot.isValid) return null;

    final Reminders reminders = state.reminders.withSlot(slot);
    if (reminders == state.reminders) return null;

    final SebhaState updated = state.copyWith(reminders: reminders);
    await _repository.save(updated);

    if (!slot.enabled) {
      await _scheduler.cancel(slot.id);
      return UpdateReminderResult(
        state: updated,
        scheduled: false,
        permissionDenied: false,
      );
    }

    final bool allowed = await _scheduler.ensurePermission();
    if (!allowed) {
      return UpdateReminderResult(
        state: updated,
        scheduled: false,
        permissionDenied: true,
      );
    }

    await _scheduler.schedule(slot);
    return UpdateReminderResult(
      state: updated,
      scheduled: true,
      permissionDenied: false,
    );
  }
}
