import '../domain/entities/place.dart';

/// The cities the owner can pick from, and the place the app opens on.
///
/// Saudi first, because that is where the app is used, then the neighbours and
/// Egypt. A city he cannot find is covered by "use my location", which keeps
/// whatever position it reads as a place of its own.
abstract final class KnownPlaces {
  static const Place fallback = Place.jeddah;

  static const List<Place> all = <Place>[
    Place.jeddah,
    Place(id: 'makkah', name: 'مكة المكرمة', latitude: 21.3891, longitude: 39.8579),
    Place(id: 'madinah', name: 'المدينة المنورة', latitude: 24.4686, longitude: 39.6142),
    Place(id: 'riyadh', name: 'الرياض', latitude: 24.7136, longitude: 46.6753),
    Place(id: 'dammam', name: 'الدمام', latitude: 26.4207, longitude: 50.0888),
    Place(id: 'khobar', name: 'الخبر', latitude: 26.2794, longitude: 50.2083),
    Place(id: 'taif', name: 'الطائف', latitude: 21.2703, longitude: 40.4158),
    Place(id: 'abha', name: 'أبها', latitude: 18.2164, longitude: 42.5053),
    Place(id: 'tabuk', name: 'تبوك', latitude: 28.3835, longitude: 36.5662),
    Place(id: 'hail', name: 'حائل', latitude: 27.5219, longitude: 41.6907),
    Place(id: 'jazan', name: 'جازان', latitude: 16.8892, longitude: 42.5511),
    Place(id: 'buraydah', name: 'بريدة', latitude: 26.3260, longitude: 43.9750),
    Place(id: 'najran', name: 'نجران', latitude: 17.4917, longitude: 44.1322),
    Place(id: 'ahsa', name: 'الأحساء', latitude: 25.3833, longitude: 49.5833),
    Place(id: 'yanbu', name: 'ينبع', latitude: 24.0895, longitude: 38.0618),
    Place(id: 'jubail', name: 'الجبيل', latitude: 27.0046, longitude: 49.6460),
    Place(id: 'cairo', name: 'القاهرة', latitude: 30.0444, longitude: 31.2357),
    Place(id: 'alexandria', name: 'الإسكندرية', latitude: 31.2001, longitude: 29.9187),
    Place(id: 'dubai', name: 'دبي', latitude: 25.2048, longitude: 55.2708),
    Place(id: 'doha', name: 'الدوحة', latitude: 25.2854, longitude: 51.5310),
    Place(id: 'kuwait', name: 'الكويت', latitude: 29.3759, longitude: 47.9774),
    Place(id: 'manama', name: 'المنامة', latitude: 26.2285, longitude: 50.5860),
    Place(id: 'amman', name: 'عمّان', latitude: 31.9539, longitude: 35.9106),
  ];

  /// The place a stored record means, matching a known city by id when it can
  /// so the picker shows it as chosen rather than as a stray position.
  static Place resolve(Place stored) {
    for (final Place place in all) {
      if (place.id == stored.id) return place;
    }
    return stored;
  }
}
