import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';
import '../entities/adhkar_category.dart';
import '../entities/session_progress.dart';

/// Skips to another item in the section, without counting anything.
///
/// The count of the item moved to starts at zero: the owner is saying it from
/// the beginning. Returns null when the index is outside the section or the
/// owner is already there.
class MoveSession {
  const MoveSession(this._repository);

  final SebhaRepository _repository;

  Future<SebhaState?> call(
    SebhaState state,
    AdhkarCategory category,
    int index,
  ) async {
    if (!category.hasIndex(index)) return null;

    final SessionProgress current =
        state.sessions[category.id] ?? SessionProgress.start(category.id);
    if (current.index == index && current.count == 0) return null;

    final SessionProgress next = SessionProgress(
      categoryId: category.id,
      index: index,
      count: 0,
    );
    final SebhaState updated = state.copyWith(
      sessions: <String, SessionProgress>{
        ...state.sessions,
        category.id: next,
      },
    );
    await _repository.save(updated);
    return updated;
  }
}
