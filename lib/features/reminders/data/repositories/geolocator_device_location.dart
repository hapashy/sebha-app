import 'package:geolocator/geolocator.dart';

import '../../domain/entities/place.dart';
import '../../domain/repositories/device_location.dart';

/// The phone's own position, asked for once and only when the owner taps the
/// row that offers it.
///
/// Every way this can fail — no location service, permission refused, refused
/// for good, a timeout with no fix — answers null, and the city he picked stays
/// in force. Prayer times are never blocked on this.
class GeolocatorDeviceLocation implements DeviceLocation {
  const GeolocatorDeviceLocation();

  @override
  Future<Place?> current() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      // Coarse is plenty: a city's worth of precision moves a prayer time by a
      // minute at most, and it asks less of the owner's battery.
      final Position position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );

      final Place here = Place(
        id: 'here',
        name: 'موقعي الحالي',
        latitude: position.latitude,
        longitude: position.longitude,
      );
      return here.isValid ? here : null;
    } on Object {
      return null;
    }
  }
}
