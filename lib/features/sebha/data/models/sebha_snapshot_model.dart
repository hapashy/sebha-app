import 'package:sebha/features/reminders/domain/entities/notification_settings.dart';
import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';

import '../../domain/entities/dhikr.dart';
import '../../domain/entities/dhikr_entry.dart';
import '../../domain/entities/sebha_library.dart';
import '../../domain/entities/sebha_state.dart';
import '../../domain/repositories/dhikr_repository.dart';

/// The stored snapshot, and the rules for reading it back safely.
///
/// The record is the web app's, plus one key, `adhkar`: the owner's ordered
/// list, each entry `{id, text, count, custom, audio}` where `count` is that
/// dhikr's own positive target. A record with no `adhkar` — every record
/// written before this feature — reads as the shipped seven at 33, except the
/// dhikr the record was left on, which takes the stored `target` when it is a
/// number.
///
/// Open counting is a session choice, not a stored count: it is the record's
/// top-level `target` being `free`, and it is never written into an entry.
///
/// One field is added on top of the shared shape: `name`. The owner can rename
/// a dhikr and the shared shape has nowhere to keep the new name. The web app
/// ignores it, and a record without it falls back to the first four words.
///
/// `sessions` is the other added key: how far each adhkar section has been
/// read, as `{sectionId: {index, count}}`. A record without it starts every
/// section at its first item.
///
/// `reminders` is the third: the two daily reminders, as
/// `{morning: {enabled, time, category}, evening: {...}}`. A record without it
/// starts with both reminders off.
class SebhaSnapshotModel {
  const SebhaSnapshotModel({
    required this.library,
    required this.dhikrId,
    required this.counts,
    required this.openCounting,
    this.sessions = const <String, SessionProgress>{},
    required this.reminders,
    this.notifications = const NotificationSettings(),
  });

  factory SebhaSnapshotModel.fromState(SebhaState state) => SebhaSnapshotModel(
        library: state.library,
        dhikrId: state.dhikrId,
        counts: Map<String, int>.unmodifiable(state.counts),
        openCounting: state.openCounting,
        sessions: Map<String, SessionProgress>.unmodifiable(state.sessions),
        reminders: state.reminders,
        notifications: state.notifications,
      );

  factory SebhaSnapshotModel.parse(
    Map<String, Object?> json, {
    required DhikrRepository dhikrs,
  }) {
    final Object? storedTarget = json['target'];
    final bool openCounting = storedTarget == 'free';
    final int? targetNumber = openCounting ? null : _positiveInt(storedTarget);

    final Object? storedDhikr = json['dhikr'];
    final String? selectedId = storedDhikr is String ? storedDhikr : null;

    final SebhaLibrary library = _readLibrary(
      json['adhkar'],
      dhikrs: dhikrs,
      selectedId: selectedId,
      storedTarget: targetNumber,
    );

    final String dhikrId =
        selectedId != null && library.contains(selectedId)
            ? selectedId
            : library.first.id;

    final Map<String, int> counts = <String, int>{};
    final Object? storedCounts = json['counts'];
    if (storedCounts is Map) {
      for (final MapEntry<Object?, Object?> entry in storedCounts.entries) {
        final Object? key = entry.key;
        if (key is! String || !library.contains(key)) continue;
        final int? value = _positiveInt(entry.value);
        if (value == null) continue;
        counts[key] = value;
      }
    }

    final Map<String, SessionProgress> sessions = <String, SessionProgress>{};
    final Object? storedSessions = json['sessions'];
    if (storedSessions is Map) {
      for (final MapEntry<Object?, Object?> entry in storedSessions.entries) {
        final Object? key = entry.key;
        if (key is! String || key.isEmpty) continue;
        final SessionProgress? progress =
            SessionProgress.tryParse(key, entry.value);
        if (progress == null) continue;
        sessions[key] = progress;
      }
    }

    return SebhaSnapshotModel(
      library: library,
      dhikrId: dhikrId,
      counts: counts,
      openCounting: openCounting,
      sessions: sessions,
      reminders: Reminders.parse(json['reminders']),
      notifications: NotificationSettings.parse(json['notifications']),
    );
  }

  final SebhaLibrary library;
  final String dhikrId;
  final Map<String, int> counts;
  final bool openCounting;
  final Map<String, SessionProgress> sessions;
  final Reminders reminders;
  final NotificationSettings notifications;

  Map<String, Object?> toJson() => <String, Object?>{
        'dhikr': dhikrId,
        'target': openCounting
            ? 'free'
            : (library.entryFor(dhikrId)?.count ?? 33),
        'counts': counts,
        'reminders': reminders.toJson(),
        'notifications': notifications.toJson(),
        'sessions': <String, Object?>{
          for (final MapEntry<String, SessionProgress> entry
              in sessions.entries)
            entry.key: entry.value.toJson(),
        },
        'adhkar': <Object?>[
          for (final DhikrEntry entry in library.entries)
            <String, Object?>{
              'id': entry.id,
              'text': entry.dhikr.text,
              'count': entry.count,
              'custom': entry.dhikr.isCustom,
              'audio': _fileName(entry.dhikr.audioAsset),
              // The one field the shared shape has no room for.
              'name': entry.dhikr.name,
            },
        ],
      };

  SebhaState toState({required bool muted}) => SebhaState(
        library: library,
        dhikrId: dhikrId,
        counts: counts,
        muted: muted,
        openCounting: openCounting,
        sessions: sessions,
        reminders: reminders,
        notifications: notifications,
      );

  /// With no `adhkar` key the shipped seven are used: each at 33, except the
  /// dhikr the record was left on when the stored target is a number.
  ///
  /// With the key present the stored order is the owner's own: a dhikr missing
  /// from it was deleted on purpose and stays deleted.
  static SebhaLibrary _readLibrary(
    Object? raw, {
    required DhikrRepository dhikrs,
    required String? selectedId,
    required int? storedTarget,
  }) {
    if (raw is! List) {
      return SebhaLibrary(<DhikrEntry>[
        for (final Dhikr dhikr in dhikrs.all)
          DhikrEntry(
            dhikr: dhikr,
            count: dhikr.id == selectedId && storedTarget != null
                ? storedTarget
                : 33,
          ),
      ]);
    }

    final List<DhikrEntry> entries = <DhikrEntry>[];
    final Set<String> seen = <String>{};

    for (final Object? item in raw) {
      if (item is! Map) continue;
      final Object? id = item['id'];
      if (id is! String || id.isEmpty || !seen.add(id)) continue;

      final Object? storedText = item['text'];
      final String? text =
          storedText is String && storedText.trim().isNotEmpty
              ? storedText.trim()
              : null;
      if (text == null) continue;

      final Object? storedName = item['name'];
      final String? name =
          storedName is String && storedName.trim().isNotEmpty
              ? storedName.trim()
              : null;

      final int count = _positiveInt(item['count']) ?? 33;
      final bool custom = item['custom'] == true;
      final Dhikr? shipped = custom ? null : dhikrs.byId(id);

      if (shipped != null) {
        entries.add(DhikrEntry(
          dhikr: shipped.copyWith(name: name ?? shipped.name, text: text),
          count: count,
        ));
        continue;
      }

      // A dhikr the owner added, or one this build does not ship: it has no
      // clip, so it is counted silently. With no name in the record, the first
      // four words of its text stand in, the way the web app names it.
      final String fallbackName = _shortName(text);
      entries.add(DhikrEntry(
        dhikr: Dhikr(
          id: id,
          name: name ?? fallbackName,
          text: text,
          unit: 'مرة',
          isCustom: true,
        ),
        count: count,
      ));
    }

    if (entries.isEmpty) {
      return SebhaLibrary(<DhikrEntry>[
        for (final Dhikr dhikr in dhikrs.all)
          DhikrEntry(
            dhikr: dhikr,
            count: dhikr.id == selectedId && storedTarget != null
                ? storedTarget
                : 33,
          ),
      ]);
    }
    return SebhaLibrary(entries);
  }

  /// `audio` is the clip's file name, such as `tasbih.mp3`.
  static String? _fileName(String? assetPath) {
    if (assetPath == null) return null;
    final int slash = assetPath.lastIndexOf('/');
    return slash < 0 ? assetPath : assetPath.substring(slash + 1);
  }

  /// A name for a dhikr a record carries no name for: its first four words.
  static String _shortName(String text) {
    final List<String> words = text
        .trim()
        .split(RegExp(r'\s+'))
        .where((String word) => word.isNotEmpty)
        .toList();
    if (words.length <= 4) return words.join(' ');
    return '${words.take(4).join(' ')}…';
  }

  static int? _positiveInt(Object? value) {
    final num? number = switch (value) {
      final num n => n,
      final String s => num.tryParse(s),
      _ => null,
    };
    if (number == null || !number.isFinite || number < 1) return null;
    return number.toInt();
  }
}
