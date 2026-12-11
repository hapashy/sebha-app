import '../entities/sebha_library.dart';
import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Drags a dhikr to another place in the list.
///
/// [newIndex] is where the entry ends up once it has been lifted out of the
/// list, which is what a reorderable list's `onReorderItem` hands over.
class ReorderDhikr {
  const ReorderDhikr(this._repository);

  final SebhaRepository _repository;

  /// Returns null when the order did not change.
  Future<SebhaState?> call(
    SebhaState state, {
    required int oldIndex,
    required int newIndex,
  }) async {
    final SebhaLibrary library = state.library.move(oldIndex, newIndex);
    if (library == state.library) return null;

    final SebhaState next = state.copyWith(library: library);
    await _repository.save(next);
    return next;
  }
}
