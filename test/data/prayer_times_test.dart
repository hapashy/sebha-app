import 'package:flutter_test/flutter_test.dart';
import 'package:sebha/features/reminders/data/repositories/adhan_prayer_time_source.dart';
import 'package:sebha/features/reminders/domain/entities/place.dart';
import 'package:sebha/features/reminders/domain/entities/prayer_id.dart';

/// The prayer calculation, checked against a published Umm al-Qura table
/// rather than against itself.
///
/// Reference: Aladhan's Umm al-Qura timings for Jeddah (21.4858, 39.1925) on
/// 15 June 2026, method 4, school 0 — Fajr 04:13, Dhuhr 12:24, Asr 15:43,
/// Maghrib 19:07, Isha 20:37, in Asia/Riyadh (+03:00).
void main() {
  const AdhanPrayerTimeSource source = AdhanPrayerTimeSource();

  String clockIn(DateTime instant, Duration offset) {
    final DateTime local = instant.toUtc().add(offset);
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  test('Jeddah matches the published Umm al-Qura times', () {
    final Map<PrayerId, DateTime> times =
        source.timesFor(DateTime(2026, 6, 15), Place.jeddah);
    const Duration riyadh = Duration(hours: 3);

    expect(times, hasLength(5));
    expect(clockIn(times[PrayerId.fajr]!, riyadh), '04:13');
    expect(clockIn(times[PrayerId.dhuhr]!, riyadh), '12:24');
    expect(clockIn(times[PrayerId.asr]!, riyadh), '15:43');
    expect(clockIn(times[PrayerId.maghrib]!, riyadh), '19:07');
    expect(clockIn(times[PrayerId.isha]!, riyadh), '20:37');
  });

  test('the five prayers of a day are in order', () {
    final Map<PrayerId, DateTime> times =
        source.timesFor(DateTime(2026, 12, 12), Place.jeddah);

    final List<DateTime> ordered = <DateTime>[
      for (final PrayerId prayer in PrayerId.ordered) times[prayer]!,
    ];
    for (int i = 1; i < ordered.length; i++) {
      expect(ordered[i].isAfter(ordered[i - 1]), isTrue,
          reason: '${PrayerId.ordered[i]} is not after ${PrayerId.ordered[i - 1]}');
    }
  });

  test('a different city gives different times', () {
    final Map<PrayerId, DateTime> jeddah =
        source.timesFor(DateTime(2026, 6, 15), Place.jeddah);
    final Map<PrayerId, DateTime> riyadh = source.timesFor(
      DateTime(2026, 6, 15),
      const Place(id: 'riyadh', name: 'الرياض', latitude: 24.7136, longitude: 46.6753),
    );

    expect(jeddah[PrayerId.fajr], isNot(riyadh[PrayerId.fajr]));
  });

  test('the next day is later by about a day', () {
    final Map<PrayerId, DateTime> today =
        source.timesFor(DateTime(2026, 6, 15), Place.jeddah);
    final Map<PrayerId, DateTime> tomorrow =
        source.timesFor(DateTime(2026, 6, 16), Place.jeddah);

    final Duration gap = tomorrow[PrayerId.fajr]!
        .difference(today[PrayerId.fajr]!);
    expect(gap.inMinutes, greaterThan(23 * 60));
    expect(gap.inMinutes, lessThan(25 * 60));
  });

  test('a place that is not usable gives no times rather than wrong ones', () {
    expect(
      source.timesFor(
        DateTime(2026, 6, 15),
        const Place(id: 'bad', name: '', latitude: 0, longitude: 0),
      ),
      isEmpty,
    );
  });
}
