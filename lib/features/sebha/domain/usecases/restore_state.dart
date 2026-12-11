import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Puts back a state that was live a moment ago: the «تراجع» after a reset or
/// a target change.
class RestoreState {
  const RestoreState(this._repository);

  final SebhaRepository _repository;

  Future<void> call(SebhaState state) => _repository.save(state);
}
