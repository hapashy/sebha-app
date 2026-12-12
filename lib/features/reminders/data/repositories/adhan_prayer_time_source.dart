import 'package:adhan_dart/adhan_dart.dart';

import '../../domain/entities/place.dart';
import '../../domain/entities/prayer_id.dart';
import '../../domain/repositories/prayer_time_source.dart';

/// The five prayers, calculated on the phone with no network at all.
///
/// Umm al-Qura, which is what the mosques in Saudi Arabia publish: Fajr at
/// 18.5°, and Isha ninety minutes after Maghrib. Checked against a published
/// Umm al-Qura table for Jeddah on 15 June 2026 before it was wired in
/// (04:13, 12:24, 15:43, 19:07, 20:37), and the test keeps that date.
///
/// The library returns instants in UTC; the app converts them to the device
/// zone wherever it shows or schedules them, so a timezone change cannot leave
/// a reminder at the wrong hour.
class AdhanPrayerTimeSource implements PrayerTimeSource {
  const AdhanPrayerTimeSource();

  @override
  Map<PrayerId, DateTime> timesFor(DateTime day, Place place) {
    if (!place.isValid) {
      return const <PrayerId, DateTime>{};
    }

    final PrayerTimes times = PrayerTimes(
      // The calendar day at this longitude: the library does its astronomy in
      // UTC and returns the instants, so the date is the day being asked for.
      date: DateTime.utc(day.year, day.month, day.day),
      coordinates: Coordinates(place.latitude, place.longitude),
      calculationParameters: CalculationMethodParameters.ummAlQura(),
    );

    return <PrayerId, DateTime>{
      PrayerId.fajr: times.fajr,
      PrayerId.dhuhr: times.dhuhr,
      PrayerId.asr: times.asr,
      PrayerId.maghrib: times.maghrib,
      PrayerId.isha: times.isha,
    };
  }
}
