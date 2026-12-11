/// One daily reminder: whether it is on, the time it fires, and the section it
/// opens.
///
/// The time is a wall-clock hour and minute on the owner's own device, which is
/// what a reminder means: «ذكر الصباح بعد الفجر», not a fixed instant.
///
/// Pure data with no Flutter import, so the domain stays portable.
class ReminderSlot {
  const ReminderSlot({
    required this.id,
    required this.enabled,
    required this.hour,
    required this.minute,
    required this.categoryId,
  });

  /// `morning` or `evening`.
  final String id;

  final bool enabled;

  /// The hour, 0 to 23.
  final int hour;

  /// The minute, 0 to 59.
  final int minute;

  /// The section the reminder opens.
  final String categoryId;

  bool get isValid => hour >= 0 && hour < 24 && minute >= 0 && minute < 60;

  int get minutesOfDay => hour * 60 + minute;

  /// `06:05`, the shape the record keeps.
  String get time =>
      '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';

  ReminderSlot copyWith({
    bool? enabled,
    int? hour,
    int? minute,
    String? categoryId,
  }) =>
      ReminderSlot(
        id: id,
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
        categoryId: categoryId ?? this.categoryId,
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'enabled': enabled,
        'time': time,
        'category': categoryId,
      };

  /// Reads one slot, or null when the record's entry is not usable.
  static ReminderSlot? tryParse(String id, Object? raw) {
    if (raw is! Map) return null;

    final Object? time = raw['time'];
    if (time is! String) return null;
    final List<String> parts = time.split(':');
    if (parts.length != 2) return null;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return null;

    final Object? category = raw['category'];
    final ReminderSlot slot = ReminderSlot(
      id: id,
      enabled: raw['enabled'] == true,
      hour: hour,
      minute: minute,
      categoryId: category is String && category.isNotEmpty ? category : id,
    );
    return slot.isValid ? slot : null;
  }

  @override
  bool operator ==(Object other) =>
      other is ReminderSlot &&
      other.id == id &&
      other.enabled == enabled &&
      other.hour == hour &&
      other.minute == minute &&
      other.categoryId == categoryId;

  @override
  int get hashCode => Object.hash(id, enabled, hour, minute, categoryId);

  @override
  String toString() =>
      'ReminderSlot($id, ${enabled ? 'on' : 'off'} $time -> $categoryId)';
}
