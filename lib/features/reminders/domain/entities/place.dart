/// Where the owner is, as far as prayer times are concerned: a name he reads
/// and the two numbers the calculation needs.
///
/// A place is either a city he picked or his own position, and both are kept
/// the same way, so a record always has somewhere to calculate for.
class Place {
  const Place({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
  });

  /// `jeddah`, or `here` for the device's own position.
  final String id;

  /// What the settings row says.
  final String name;

  final double latitude;
  final double longitude;

  bool get isValid =>
      name.trim().isNotEmpty &&
      latitude.isFinite &&
      longitude.isFinite &&
      latitude >= -90 &&
      latitude <= 90 &&
      longitude >= -180 &&
      longitude <= 180;

  /// Jeddah: the city the app opens on until the owner says otherwise.
  static const Place jeddah = Place(
    id: 'jeddah',
    name: 'جدة',
    latitude: 21.4858,
    longitude: 39.1925,
  );

  Map<String, Object?> toJson() => <String, Object?>{
        'id': id,
        'name': name,
        'lat': latitude,
        'lon': longitude,
      };

  /// Reads a stored place, or null when it is not usable.
  static Place? tryParse(Object? raw) {
    if (raw is! Map) return null;
    final Object? id = raw['id'];
    final Object? name = raw['name'];
    final double? lat = _number(raw['lat']);
    final double? lon = _number(raw['lon']);
    if (id is! String || id.isEmpty) return null;
    if (name is! String) return null;
    if (lat == null || lon == null) return null;
    final Place place = Place(id: id, name: name, latitude: lat, longitude: lon);
    return place.isValid ? place : null;
  }

  static double? _number(Object? value) => switch (value) {
        final num n => n.toDouble(),
        final String s => double.tryParse(s),
        _ => null,
      };

  @override
  bool operator ==(Object other) =>
      other is Place &&
      other.id == id &&
      other.name == name &&
      other.latitude == latitude &&
      other.longitude == longitude;

  @override
  int get hashCode => Object.hash(id, name, latitude, longitude);

  @override
  String toString() => 'Place($id, $name, $latitude, $longitude)';
}
