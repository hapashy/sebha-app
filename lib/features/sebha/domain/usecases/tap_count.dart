import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// What one tap did, so the presentation layer knows what to show and play.
class TapCountResult {
  const TapCountResult({
    required this.state,
    required this.completedTarget,
    required this.completedFreeCycle,
  });

  final SebhaState state;

  /// The fixed target was just reached: the completion card comes up.
  final bool completedTarget;

  /// Open counting closed a round of 33.
  final bool completedFreeCycle;
}

/// Counts one bead and saves it.
class TapCount {
  const TapCount(this._repository);

  final SebhaRepository _repository;

  Future<TapCountResult> call(SebhaState state) async {
    final SebhaState next = state.withCount(state.count + 1);
    await _repository.save(next);

    final int? target = next.target.count;
    return TapCountResult(
      state: next,
      completedTarget: target != null && next.count == target,
      completedFreeCycle: target == null && next.count % 33 == 0,
    );
  }
}
