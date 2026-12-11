import 'reminder_slot.dart';

/// The two daily reminders: one for the morning adhkar and one for the evening.
///
/// Both start off. A reminder that fires when nobody asked for it is worse than
/// no reminder at all, so the owner turns each one on himself and picks its
/// time.
///
/// Pure data with no Flutter import, so the domain stays portable.
class Reminders {
  const Reminders({required this.morning, required this.evening});

  /// The state of a fresh record: both slots off, at a plain morning and
  /// evening hour the owner can change.
  factory Reminders.initial() => const Reminders(
        morning: ReminderSlot(
          id: 'morning',
          enabled: false,
          hour: 6,
          minute: 0,
          categoryId: 'morning',
        ),
        evening: ReminderSlot(
          id: 'evening',
          enabled: false,
          hour: 18,
          minute: 0,
          categoryId: 'evening',
        ),
      );

  final ReminderSlot morning;
  final ReminderSlot evening;

  List<ReminderSlot> get slots => <ReminderSlot>[morning, evening];

  ReminderSlot? byId(String id) {
    for (final ReminderSlot slot in slots) {
      if (slot.id == id) return slot;
    }
    return null;
  }

  /// The same reminders with [slot] in place of the one with its id.
  Reminders withSlot(ReminderSlot slot) => Reminders(
        morning: slot.id == morning.id ? slot : morning,
        evening: slot.id == evening.id ? slot : evening,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        for (final ReminderSlot slot in slots) slot.id: slot.toJson(),
      };

  /// Reads the record's `reminders` object. A slot that is missing or not
  /// usable keeps the default it started with, so a half-written record can
  /// never turn a reminder on.
  static Reminders parse(Object? raw) {
    final Reminders defaults = Reminders.initial();
    if (raw is! Map) return defaults;

    return Reminders(
      morning: ReminderSlot.tryParse('morning', raw['morning']) ?? defaults.morning,
      evening: ReminderSlot.tryParse('evening', raw['evening']) ?? defaults.evening,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is Reminders && other.morning == morning && other.evening == evening;

  @override
  int get hashCode => Object.hash(morning, evening);

  @override
  String toString() => 'Reminders($morning, $evening)';
}
