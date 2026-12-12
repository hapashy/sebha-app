import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'package:sebha/features/sebha/domain/entities/dhikr.dart';
import 'package:sebha/features/sebha/domain/entities/dhikr_entry.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_library.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';

/// A repository that keeps the state in memory and counts the writes, so the
/// use cases can be tested without a device.
class FakeSebhaRepository implements SebhaRepository {
  FakeSebhaRepository([this.saved]);

  SebhaState? saved;
  int saveCount = 0;

  @override
  Future<SebhaState> load() async =>
      saved ??
      SebhaState.initial(
        library: SebhaLibrary.fromCatalog(DhikrRepositoryImpl().all),
      );

  @override
  Future<void> save(SebhaState state) async {
    saved = state;
    saveCount++;
  }
}

/// A dhikr the owner added: no clip, so it is counted silently.
DhikrEntry customEntry({
  String id = 'custom-1',
  String name = 'حولقة',
  String text = 'لَا حَوْلَ وَلَا قُوَّةَ إِلَّا بِاللَّهِ',
  int count = 7,
}) =>
    DhikrEntry(
      dhikr: Dhikr(id: id, name: name, text: text, unit: name, isCustom: true),
      count: count,
    );

/// The shipped seven, each at [count] unless [countsFor] says otherwise.
SebhaLibrary shippedLibrary({
  int count = 33,
  Map<String, int> countsFor = const <String, int>{},
}) =>
    SebhaLibrary(<DhikrEntry>[
      for (final Dhikr dhikr in DhikrRepositoryImpl().all)
        DhikrEntry(dhikr: dhikr, count: countsFor[dhikr.id] ?? count),
    ]);

/// A state over the shipped seven, on one dhikr, at one count.
SebhaState stateWith({
  String dhikr = 'tasbih',
  int count = 33,
  bool openCounting = false,
  Map<String, int> counts = const <String, int>{},
  bool muted = false,
  SebhaLibrary? library,
  Map<String, SessionProgress> sessions = const <String, SessionProgress>{},
  Reminders? reminders,
  NotificationSettings notifications = const NotificationSettings(),
}) =>
    SebhaState(
      library: library ?? shippedLibrary(count: count),
      dhikrId: dhikr,
      counts: counts,
      muted: muted,
      openCounting: openCounting,
      sessions: sessions,
      reminders: reminders,
      notifications: notifications,
    );
