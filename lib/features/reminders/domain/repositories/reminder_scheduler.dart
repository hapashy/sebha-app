import '../entities/reminder_slot.dart';

/// The device's notification system, behind a port.
///
/// The domain decides what a reminder is; this is the only thing that knows a
/// phone is involved. Keeping it a port means the rules are tested without a
/// device and the app can run on a platform that has no notifications at all.
abstract interface class ReminderScheduler {
  /// Asks the system for permission, returning whether reminders may be shown.
  /// A platform that never asks answers true.
  Future<bool> ensurePermission();

  /// Puts [slot] in the system's queue at its own time, replacing whatever was
  /// there for that slot.
  Future<void> schedule(ReminderSlot slot);

  /// Takes the slot's reminder out of the queue.
  Future<void> cancel(String slotId);
}
