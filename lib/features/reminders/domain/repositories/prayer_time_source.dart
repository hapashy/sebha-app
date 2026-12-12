import '../entities/place.dart';
import '../entities/prayer_id.dart';

/// The five prayers of a calendar day, calculated on the device.
///
/// A port, so the domain never learns about the astronomy and a test can hand
/// in fixed times.
abstract interface class PrayerTimeSource {
  /// The prayers of [day], as instants, for [place].
  ///
  /// Offline: no network, no cache to go stale.
  Map<PrayerId, DateTime> timesFor(DateTime day, Place place);
}
