import 'place.dart';
import 'prayer_id.dart';

/// The notification half of the record: the master switch, how long after a
/// prayer its reminder comes, which prayers are on, and where the times are
/// calculated for.
///
/// The two adhkar reminders are not here: they live in `Reminders`, which the
/// record has carried since before the prayers were added, so an old record
/// still reads and still means what it meant.
///
/// Everything starts off. A reminder that fires when nobody asked for it is
/// worse than no reminder at all, so the owner turns on what he wants; the
/// master switch starts on so that turning a reminder on is enough.
class NotificationSettings {
  const NotificationSettings({
    this.enabled = true,
    this.prayerOffsetMinutes = defaultOffsetMinutes,
    this.prayers = const <PrayerId, bool>{},
    this.place = Place.jeddah,
  });

  /// A reminder a few minutes after the prayer, long enough for the tasbih to
  /// be said, short enough to still be part of the prayer.
  static const int defaultOffsetMinutes = 10;

  /// The range the offset can be set to.
  static const int minOffsetMinutes = 0;
  static const int maxOffsetMinutes = 60;

  /// The master switch. Off means silence, whatever the seven rows say.
  final bool enabled;

  /// Minutes after the prayer at which its reminder comes.
  final int prayerOffsetMinutes;

  /// Which prayers are on. A prayer missing from the map is off.
  final Map<PrayerId, bool> prayers;

  final Place place;

  bool prayerEnabled(PrayerId prayer) => prayers[prayer] ?? false;

  /// The seven switches, and whether any of them can actually fire.
  int get enabledCount =>
      prayers.values.where((bool on) => on).length;

  NotificationSettings copyWith({
    bool? enabled,
    int? prayerOffsetMinutes,
    Map<PrayerId, bool>? prayers,
    Place? place,
  }) =>
      NotificationSettings(
        enabled: enabled ?? this.enabled,
        prayerOffsetMinutes: prayerOffsetMinutes ?? this.prayerOffsetMinutes,
        prayers: prayers ?? this.prayers,
        place: place ?? this.place,
      );

  NotificationSettings withPrayer(PrayerId prayer, bool on) =>
      copyWith(prayers: <PrayerId, bool>{...prayers, prayer: on});

  Map<String, Object?> toJson() => <String, Object?>{
        'enabled': enabled,
        'offset': prayerOffsetMinutes,
        'prayers': <String, Object?>{
          for (final PrayerId prayer in PrayerId.ordered)
            prayer.id: prayerEnabled(prayer),
        },
        'place': place.toJson(),
      };

  /// Reads the record's `notifications` object. Anything missing or unusable
  /// keeps its default, so a half-written record can never switch a reminder on.
  static NotificationSettings parse(Object? raw) {
    const NotificationSettings defaults = NotificationSettings();
    if (raw is! Map) return defaults;

    final Map<PrayerId, bool> prayers = <PrayerId, bool>{};
    final Object? storedPrayers = raw['prayers'];
    if (storedPrayers is Map) {
      for (final PrayerId prayer in PrayerId.ordered) {
        final Object? value = storedPrayers[prayer.id];
        if (value is bool) prayers[prayer] = value;
      }
    }

    final Object? offset = raw['offset'];
    final int minutes = offset is num
        ? offset.toInt()
        : (offset is String ? (int.tryParse(offset) ?? defaults.prayerOffsetMinutes)
            : defaults.prayerOffsetMinutes);

    return NotificationSettings(
      enabled: raw['enabled'] is bool ? raw['enabled']! as bool : defaults.enabled,
      prayerOffsetMinutes: minutes.clamp(minOffsetMinutes, maxOffsetMinutes),
      prayers: prayers,
      place: Place.tryParse(raw['place']) ?? defaults.place,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is NotificationSettings &&
      other.enabled == enabled &&
      other.prayerOffsetMinutes == prayerOffsetMinutes &&
      other.place == place &&
      _samePrayers(other.prayers, prayers);

  @override
  int get hashCode => Object.hash(
        enabled,
        prayerOffsetMinutes,
        place,
        Object.hashAll(
          <int>[
            for (final PrayerId prayer in PrayerId.ordered)
              Object.hash(prayer, prayerEnabled(prayer)),
          ],
        ),
      );

  static bool _samePrayers(Map<PrayerId, bool> a, Map<PrayerId, bool> b) {
    for (final PrayerId prayer in PrayerId.ordered) {
      if ((a[prayer] ?? false) != (b[prayer] ?? false)) return false;
    }
    return true;
  }

  @override
  String toString() => 'NotificationSettings(enabled: $enabled, '
      'offset: $prayerOffsetMinutes, prayers: $prayers, place: $place)';
}
