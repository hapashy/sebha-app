import '../entities/planned_notification.dart';

/// The device's notification system, behind a port.
///
/// The domain decides what a reminder is and when it fires; this is the only
/// thing that knows a phone is involved. Keeping it a port means the schedule
/// is tested without a device, and the app still runs where there are no
/// notifications at all.
abstract interface class ReminderScheduler {
  /// Asks the system for permission, returning whether reminders may be shown.
  /// A platform that never asks answers true.
  Future<bool> ensurePermission();

  /// Whether the system currently allows notifications, without asking anyone.
  Future<bool> notificationsAllowed();

  /// Replaces everything the app has queued with [plan].
  ///
  /// Whatever was there is taken out first, so re-planning never stacks a
  /// second copy of a reminder.
  Future<void> apply(List<PlannedNotification> plan);

  /// Takes every notification the app queued out of the system.
  Future<void> cancelAll();

  /// The section id of each notification the owner taps, while the app runs.
  Stream<String> get taps;

  /// The section id of the notification the app was opened from, if any.
  ///
  /// Read once at start-up and cleared, so a cold launch from a notification
  /// lands on the section it was about.
  Future<String?> takeLaunchCategory();
}
