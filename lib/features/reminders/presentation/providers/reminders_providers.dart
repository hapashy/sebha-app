import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../sebha/domain/repositories/sebha_repository.dart';
import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../data/repositories/adhan_prayer_time_source.dart';
import '../../data/repositories/flutter_local_reminder_scheduler.dart';
import '../../data/repositories/geolocator_device_location.dart';
import '../../data/system_zone.dart';
import '../../domain/repositories/device_location.dart';
import '../../domain/repositories/prayer_time_source.dart';
import '../../domain/repositories/reminder_scheduler.dart';
import '../../domain/usecases/save_reminder_settings.dart';
import '../../domain/usecases/sync_reminders.dart';

/// The device's notifications. Overridden in tests with a fake that records
/// what it was asked to do.
final Provider<ReminderScheduler> reminderSchedulerProvider =
    Provider<ReminderScheduler>((Ref ref) => FlutterLocalReminderScheduler());

/// The prayer times, calculated on the phone.
final Provider<PrayerTimeSource> prayerTimeSourceProvider =
    Provider<PrayerTimeSource>((Ref ref) => const AdhanPrayerTimeSource());

/// The phone's own position, for the "use my location" row.
final Provider<DeviceLocation> deviceLocationProvider =
    Provider<DeviceLocation>((Ref ref) => const GeolocatorDeviceLocation());

final Provider<SyncReminders> syncRemindersProvider = Provider<SyncReminders>(
  (Ref ref) => SyncReminders(
    ref.watch(reminderSchedulerProvider),
    ref.watch(prayerTimeSourceProvider),
    zonedWallClock,
  ),
);

final Provider<SaveReminderSettings> saveReminderSettingsProvider =
    Provider<SaveReminderSettings>(
  (Ref ref) => SaveReminderSettings(
    ref.watch(sebhaRepositoryProvider),
    ref.watch(syncRemindersProvider),
  ),
);

/// Kept for the counter's own wiring, which needs the repository type.
final Provider<SebhaRepository> reminderRepositoryProvider =
    Provider<SebhaRepository>((Ref ref) => ref.watch(sebhaRepositoryProvider));
