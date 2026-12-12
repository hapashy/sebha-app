/// One of the five obligatory prayers, as a reminder can point at it.
///
/// Pure data with no Flutter import, so the domain stays portable.
enum PrayerId {
  fajr('fajr', 'الفجر'),
  dhuhr('dhuhr', 'الظهر'),
  asr('asr', 'العصر'),
  maghrib('maghrib', 'المغرب'),
  isha('isha', 'العشاء');

  const PrayerId(this.id, this.arabicName);

  /// The key the record keeps.
  final String id;

  /// What the owner reads.
  final String arabicName;

  /// The section a notification for this prayer opens: the counter, where the
  /// tasbih after the prayer is counted.
  String get categoryId => 'tasbih';

  /// The reminder's own name, used to find its copy and its switch.
  String get reminderId => 'prayer:$id';

  static PrayerId? tryParse(Object? raw) {
    if (raw is! String) return null;
    for (final PrayerId prayer in values) {
      if (prayer.id == raw) return prayer;
    }
    return null;
  }

  /// The prayers in the order they are prayed.
  static const List<PrayerId> ordered = <PrayerId>[
    PrayerId.fajr,
    PrayerId.dhuhr,
    PrayerId.asr,
    PrayerId.maghrib,
    PrayerId.isha,
  ];
}
