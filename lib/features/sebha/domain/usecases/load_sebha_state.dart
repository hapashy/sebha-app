import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Reads the state the app left behind last time.
class LoadSebhaState {
  const LoadSebhaState(this._repository);

  final SebhaRepository _repository;

  Future<SebhaState> call() => _repository.load();
}
