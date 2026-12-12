import '../entities/place.dart';

/// The phone's own position, behind a port.
///
/// Optional by design: the owner may refuse, the device may have no fix, and
/// the city he picked is always enough. Null means "no position this time".
abstract interface class DeviceLocation {
  Future<Place?> current();
}
