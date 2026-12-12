import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';

import 'dhikr.dart';
import 'sebha_library.dart';
import 'sebha_target.dart';

/// Everything the app remembers between launches.
///
/// Counts are kept per dhikr, so switching dhikr never loses the other one's
/// progress. The list of adhkar and each dhikr's own target live in [library];
/// counting openly is a choice made for the session, so it lives here and is
/// never written into a dhikr's count.
///
/// [sessions] is how far the owner has got through each adhkar section. It sits
/// in the same record as the counter because both builds read one record and
/// there is one write path, so a tap on the counter can never drop the section
/// progress and the other way round.
class SebhaState {
  const SebhaState({
    required this.library,
    required this.dhikrId,
    required this.counts,
    required this.muted,
    this.openCounting = false,
    this.sessions = const <String, SessionProgress>{},
    this.notifications = const NotificationSettings(),
    Reminders? reminders,
  }) : reminders = reminders ?? const Reminders(
          morning: ReminderSlot(
            id: 'morning',
            enabled: false,
            hour: 6,
            minute: 0,
            categoryId: 'morning',
          ),
          evening: ReminderSlot(
            id: 'evening',
            enabled: false,
            hour: 18,
            minute: 0,
            categoryId: 'evening',
          ),
        );

  /// A fresh state over the shipped list, on its first dhikr.
  factory SebhaState.initial({
    required SebhaLibrary library,
    bool muted = false,
    bool openCounting = false,
  }) =>
      SebhaState(
        library: library,
        dhikrId: library.first.id,
        counts: const <String, int>{},
        muted: muted,
        openCounting: openCounting,
      );

  final SebhaLibrary library;

  /// The dhikr on screen.
  final String dhikrId;

  final Map<String, int> counts;
  final bool muted;

  /// The session is counting openly rather than towards the dhikr's count.
  final bool openCounting;

  /// How far each adhkar section has been read, keyed by the section's id.
  final Map<String, SessionProgress> sessions;

  /// The two daily reminders and whether each one is on.
  final Reminders reminders;

  /// The master switch, the five prayer reminders, how long after the prayer
  /// they come, and where the times are calculated for.
  final NotificationSettings notifications;

  /// The count the dhikr on screen is counted to right now.
  SebhaTarget get target => openCounting
      ? SebhaTarget.freeTarget
      : SebhaTarget.fixed(library.entryFor(dhikrId)?.count ?? 33);

  Dhikr? get dhikr => library.dhikrFor(dhikrId);

  int get count => countFor(dhikrId);

  int countFor(String id) => counts[id] ?? 0;

  /// Beads lit on the strand right now.
  int get progress => target.progress(count);

  bool get isComplete => !target.isFree && count >= target.count!;

  /// Writes one dhikr's count, dropping the entry at zero so stored state
  /// stays as small as the web app's.
  SebhaState withCount(int value, {String? forDhikrId}) {
    final String id = forDhikrId ?? dhikrId;
    final Map<String, int> next = Map<String, int>.of(counts);
    if (value <= 0) {
      next.remove(id);
    } else {
      next[id] = value;
    }
    return copyWith(counts: next);
  }

  SebhaState copyWith({
    SebhaLibrary? library,
    String? dhikrId,
    Map<String, int>? counts,
    bool? muted,
    bool? openCounting,
    Map<String, SessionProgress>? sessions,
    Reminders? reminders,
    NotificationSettings? notifications,
  }) =>
      SebhaState(
        library: library ?? this.library,
        dhikrId: dhikrId ?? this.dhikrId,
        counts: counts ?? this.counts,
        muted: muted ?? this.muted,
        openCounting: openCounting ?? this.openCounting,
        sessions: sessions ?? this.sessions,
        reminders: reminders ?? this.reminders,
        notifications: notifications ?? this.notifications,
      );

  @override
  bool operator ==(Object other) =>
      other is SebhaState &&
      other.dhikrId == dhikrId &&
      other.library == library &&
      other.muted == muted &&
      other.openCounting == openCounting &&
      _sameCounts(other.counts, counts) &&
      _sameSessions(other.sessions, sessions) &&
      other.reminders == reminders &&
      other.notifications == notifications;

  @override
  int get hashCode => Object.hash(
        dhikrId,
        library,
        muted,
        openCounting,
        _countsHash(counts),
        reminders,
        notifications,
        Object.hashAllUnordered(
          sessions.entries.map(
            (MapEntry<String, SessionProgress> entry) =>
                Object.hash(entry.key, entry.value),
          ),
        ),
      );

  @override
  String toString() =>
      'SebhaState(dhikr: $dhikrId, target: ${target.storageValue}, '
      'open: $openCounting, library: ${library.ids}, counts: $counts, '
      'sessions: $sessions, reminders: $reminders, '
      'notifications: $notifications, muted: $muted)';

  static bool _sameCounts(Map<String, int> a, Map<String, int> b) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, int> entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static bool _sameSessions(
    Map<String, SessionProgress> a,
    Map<String, SessionProgress> b,
  ) {
    if (a.length != b.length) return false;
    for (final MapEntry<String, SessionProgress> entry in a.entries) {
      if (b[entry.key] != entry.value) return false;
    }
    return true;
  }

  static int _countsHash(Map<String, int> counts) {
    int hash = 0;
    for (final MapEntry<String, int> entry in counts.entries) {
      hash = (hash + Object.hash(entry.key, entry.value)) & 0x3FFFFFFF;
    }
    return hash;
  }
}
