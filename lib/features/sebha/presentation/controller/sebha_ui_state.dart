import 'package:sebha/features/reminders/domain/entities/reminders.dart';
import 'package:sebha/features/sections/domain/entities/session_progress.dart';

import '../../domain/entities/dhikr.dart';
import '../../domain/entities/dhikr_entry.dart';
import '../../domain/entities/sebha_library.dart';
import '../../domain/entities/sebha_state.dart';
import '../../domain/entities/sebha_target.dart';
import '../strand/stone_palette.dart';

/// Everything the screen draws: the remembered state, plus what is open and
/// what the hint line is saying right now.
class SebhaUiState {
  const SebhaUiState({
    required this.state,
    required this.sheetOpen,
    required this.completionVisible,
    required this.hint,
    required this.hintLive,
    required this.undoAvailable,
    required this.tapTick,
  });

  factory SebhaUiState.initial({
    required SebhaState state,
    required String hint,
  }) =>
      SebhaUiState(
        state: state,
        sheetOpen: false,
        completionVisible: false,
        hint: hint,
        hintLive: false,
        undoAvailable: false,
        tapTick: 0,
      );

  final SebhaState state;
  final bool sheetOpen;
  final bool completionVisible;

  /// The line under the target chips: the standing hint, or a short message.
  final String hint;
  final bool hintLive;
  final bool undoAvailable;

  /// Goes up by one on every change worth animating, so the number pops on a
  /// tap and not when the app is merely rebuilt.
  final int tapTick;

  SebhaLibrary get library => state.library;

  List<DhikrEntry> get entries => state.library.entries;

  /// The dhikr on screen. Falls back to the first entry if the stored id no
  /// longer exists, so the screen always has something to draw.
  Dhikr get dhikr => state.dhikr ?? state.library.first.dhikr;

  DhikrEntry? get entry => state.library.entryFor(state.dhikrId);

  int get count => state.count;

  /// How far each adhkar section has been read.
  Map<String, SessionProgress> get sessions => state.sessions;

  /// The two daily reminders.
  Reminders get reminders => state.reminders;

  int get progress => state.progress;

  int get beadCount => state.target.beadCount;

  SebhaTarget get target => state.target;

  bool get muted => state.muted;

  String get targetLabel =>
      state.target.isFree ? '∞' : '/ ${state.target.count}';

  /// The stone named under the strand, such as «كهرمان مدخّن · 2/8».
  String get stoneLabel {
    final int index = StonePalette.indexForProgress(progress, beadCount);
    return '${StonePalette.stones[index].name} · ${index + 1}/8';
  }

  double get progressFraction => (progress / beadCount).clamp(0.0, 1.0);

  SebhaUiState copyWith({
    SebhaState? state,
    bool? sheetOpen,
    bool? completionVisible,
    String? hint,
    bool? hintLive,
    bool? undoAvailable,
    int? tapTick,
  }) =>
      SebhaUiState(
        state: state ?? this.state,
        sheetOpen: sheetOpen ?? this.sheetOpen,
        completionVisible: completionVisible ?? this.completionVisible,
        hint: hint ?? this.hint,
        hintLive: hintLive ?? this.hintLive,
        undoAvailable: undoAvailable ?? this.undoAvailable,
        tapTick: tapTick ?? this.tapTick,
      );
}
