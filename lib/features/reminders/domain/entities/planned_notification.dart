/// One notification the system is asked to show: when, what it says, and which
/// screen a tap on it opens.
///
/// The plan is built by the domain, which decides everything; the scheduler
/// only hands each of these to the device.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.at,
    required this.categoryId,
    required this.reminderId,
    required this.title,
    required this.body,
  });

  /// Stable while the plan is in place, so scheduling again replaces rather
  /// than stacks. One reminder never takes another's id.
  final int id;

  /// The instant it fires.
  final DateTime at;

  /// The section a tap opens: `morning`, `evening`, or `tasbih`.
  final String categoryId;

  /// Which of the seven reminders this is: `prayer:fajr`, `morning`,
  /// `evening`. Two reminders can open the same section, so the section alone
  /// does not say which one fired.
  final String reminderId;

  final String title;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is PlannedNotification &&
      other.id == id &&
      other.at == at &&
      other.categoryId == categoryId &&
      other.reminderId == reminderId &&
      other.title == title &&
      other.body == body;

  @override
  int get hashCode => Object.hash(id, at, categoryId, reminderId, title, body);

  @override
  String toString() =>
      'PlannedNotification($id, $at, $reminderId, "$title")';
}
