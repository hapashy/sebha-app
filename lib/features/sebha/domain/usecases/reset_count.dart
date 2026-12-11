import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Puts the dhikr being counted back to zero.
///
/// Other adhkar keep their counts, the way the web app's reset works.
class ResetCount {
  const ResetCount(this._repository);

  final SebhaRepository _repository;

  Future<SebhaState> call(SebhaState state) async {
    final SebhaState next = state.withCount(0);
    await _repository.save(next);
    return next;
  }
}
