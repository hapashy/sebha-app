import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../sebha/presentation/providers/sebha_providers.dart';
import '../../data/repositories/flutter_local_reminder_scheduler.dart';
import '../../domain/repositories/reminder_scheduler.dart';
import '../../domain/usecases/update_reminder.dart';

/// The device's notifications. Overridden in tests with a fake that records
/// what it was asked to do.
final Provider<ReminderScheduler> reminderSchedulerProvider =
    Provider<ReminderScheduler>((Ref ref) => FlutterLocalReminderScheduler());

final Provider<UpdateReminder> updateReminderProvider = Provider<UpdateReminder>(
  (Ref ref) => UpdateReminder(
    ref.watch(sebhaRepositoryProvider),
    ref.watch(reminderSchedulerProvider),
  ),
);
