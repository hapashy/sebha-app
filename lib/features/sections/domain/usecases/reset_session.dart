import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';
import '../entities/adhkar_category.dart';
import '../entities/session_progress.dart';

/// Starts a section over from its first item.
///
/// Only the section's own progress is touched: the counter's counts, the list
/// of adhkar and the other sections keep everything they had. Returns null when
/// the section was already at its start.
class ResetSession {
  const ResetSession(this._repository);

  final SebhaRepository _repository;

  Future<SebhaState?> call(SebhaState state, AdhkarCategory category) async {
    final SessionProgress current =
        state.sessions[category.id] ?? SessionProgress.start(category.id);
    if (current.isAtStart) return null;

    final SebhaState updated = state.copyWith(
      sessions: <String, SessionProgress>{
        ...state.sessions,
        category.id: SessionProgress.start(category.id),
      },
    );
    await _repository.save(updated);
    return updated;
  }
}
