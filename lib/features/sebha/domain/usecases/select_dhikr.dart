import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Switches to another dhikr, keeping every dhikr's own count.
class SelectDhikr {
  const SelectDhikr(this._repository);

  final SebhaRepository _repository;

  /// Returns null when the id is not in the list or already selected.
  Future<SebhaState?> call(SebhaState state, String dhikrId) async {
    if (!state.library.contains(dhikrId) || state.dhikrId == dhikrId) {
      return null;
    }

    final SebhaState next = state.copyWith(dhikrId: dhikrId);
    await _repository.save(next);
    return next;
  }
}
