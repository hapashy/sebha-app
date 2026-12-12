import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';

import '../entities/notification_settings.dart';
import '../entities/reminders.dart';
import 'sync_reminders.dart';

/// What saving a reminder change did.
class ReminderSaveResult {
  const ReminderSaveResult({
    required this.state,
    required this.scheduled,
    required this.permissionDenied,
    this.nextAt,
  });

  final SebhaState state;
  final int scheduled;
  final bool permissionDenied;
  final DateTime? nextAt;
}

/// Turns the owner's choices into a saved record and a queue on the device.
///
/// The record is written first: what he chose is his, whether or not the system
/// agrees to fire it. Then the system is asked, and the answer comes back so
/// the screen can tell him the truth rather than showing a switch that does
/// nothing.
class SaveReminderSettings {
  const SaveReminderSettings(this._repository, this._sync);

  final SebhaRepository _repository;
  final SyncReminders _sync;

  /// Returns null when nothing changed.
  Future<ReminderSaveResult?> call(
    SebhaState state, {
    NotificationSettings? notifications,
    Reminders? adhkar,
  }) async {
    final SebhaState updated = state.copyWith(
      notifications: notifications,
      reminders: adhkar,
    );
    if (updated == state) return null;

    await _repository.save(updated);

    // Ask the system only when the owner has just turned something on.
    final bool turningOn = _countOn(updated) > _countOn(state);
    final ReminderSyncResult sync =
        await _sync(updated, ask: turningOn);

    return ReminderSaveResult(
      state: updated,
      scheduled: sync.scheduled,
      permissionDenied: sync.permissionDenied,
      nextAt: sync.nextAt,
    );
  }

  /// How many of the seven reminders can fire.
  static int _countOn(SebhaState state) {
    if (!state.notifications.enabled) return 0;
    int on = state.notifications.enabledCount;
    if (state.reminders.morning.enabled) on++;
    if (state.reminders.evening.enabled) on++;
    return on;
  }
}
