import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';
import '../entities/adhkar_category.dart';
import '../entities/adhkar_item.dart';
import '../entities/session_progress.dart';

/// What one tap in a section did.
class TapSessionResult {
  const TapSessionResult({
    required this.state,
    required this.itemCompleted,
    required this.sessionCompleted,
  });

  final SebhaState state;

  /// The item reached its own count and the section moved on to the next one.
  final bool itemCompleted;

  /// That item was the last one in the section.
  final bool sessionCompleted;
}

/// One tap on the stage while a section is open.
///
/// The item is counted to its own number; when it reaches that number the
/// section moves to the next item and its count starts again at zero. The last
/// item leaves the section finished rather than wrapping round.
class TapSession {
  const TapSession(this._repository);

  final SebhaRepository _repository;

  Future<TapSessionResult> call(
    SebhaState state,
    AdhkarCategory category,
  ) async {
    final SessionProgress progress =
        state.sessions[category.id] ?? SessionProgress.start(category.id);

    final AdhkarItem? item = category.itemOrNull(progress.index);
    if (item == null) {
      return TapSessionResult(
        state: state,
        itemCompleted: false,
        sessionCompleted: true,
      );
    }

    final int counted = progress.count + 1;
    final bool itemCompleted = counted >= item.count;
    final SessionProgress next = itemCompleted
        ? SessionProgress(
            categoryId: category.id,
            index: progress.index + 1,
            count: 0,
          )
        : progress.copyWith(count: counted);

    final SebhaState updated = state.copyWith(
      sessions: <String, SessionProgress>{
        ...state.sessions,
        category.id: next,
      },
    );
    await _repository.save(updated);

    return TapSessionResult(
      state: updated,
      itemCompleted: itemCompleted,
      sessionCompleted: next.isDone(category),
    );
  }
}
