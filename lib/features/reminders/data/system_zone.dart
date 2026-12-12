import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// The device's own clock, in its own timezone.
///
/// Everything the reminders do is wall clock on the owner's phone: «بعد الفجر»
/// is a different instant every day and twice a year it is a different offset.
/// So the timezone database is loaded once, the local zone is read from the
/// device rather than assumed, and every wall clock in the app is resolved
/// through [tz.local].
///
/// Reading the zone again is cheap and is what makes a timezone change or a
/// daylight-saving change land: the queue is rebuilt against the new zone.

bool _loaded = false;

/// Loads the timezone database once, if nothing has yet.
///
/// Safe to call from anywhere: the reminders need the database even on a path
/// that never read the device's zone, such as a test or a headless sync.
void ensureTimeZoneData() {
  if (_loaded) return;
  tz_data.initializeTimeZones();
  _loaded = true;
}

/// Loads the database and sets the local zone to the device's.
///
/// Returns the zone's name, or null when the platform would not say. A device
/// that refuses keeps whatever zone was set last, which is better than a crash.
Future<String?> prepareDeviceTimeZone() async {
  ensureTimeZoneData();
  try {
    final TimezoneInfo info = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(info.identifier));
    return info.identifier;
  } on Object {
    return null;
  }
}

/// The zone the app is currently working in, as its name.
String get currentTimeZoneName => tz.local.name;

/// A wall clock on a calendar day, as the instant it names in the device zone.
///
/// This is the function the planner uses, so a daylight-saving change is the
/// timezone package's problem, not the schedule's.
DateTime zonedWallClock(DateTime day, int hour, int minute) {
  ensureTimeZoneData();
  return tz.TZDateTime(tz.local, day.year, day.month, day.day, hour, minute);
}

/// Now, in the device zone.
DateTime nowInDeviceZone() {
  ensureTimeZoneData();
  return tz.TZDateTime.now(tz.local);
}
