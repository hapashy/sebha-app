import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Mutes or unmutes the recordings; the choice outlives the app.
class SetMuted {
  const SetMuted(this._repository);

  final SebhaRepository _repository;

  Future<SebhaState> call(SebhaState state, bool muted) async {
    if (state.muted == muted) return state;
    final SebhaState next = state.copyWith(muted: muted);
    await _repository.save(next);
    return next;
  }
}
