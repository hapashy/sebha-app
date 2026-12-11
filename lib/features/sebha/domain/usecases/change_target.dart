import '../entities/dhikr_entry.dart';
import '../entities/sebha_state.dart';
import '../entities/sebha_target.dart';
import '../repositories/sebha_repository.dart';

/// The outcome of picking a different count from the chips.
class ChangeTargetResult {
  const ChangeTargetResult({required this.state, required this.restarted});

  final SebhaState state;

  /// The count was not zero, so picking this target started the dhikr over.
  final bool restarted;
}

/// What the chips under the counter do.
///
/// 33, 99 and 100 write that number into the count of the dhikr on screen, so
/// the number belongs to the dhikr and comes back with it. ∞ turns open counting
/// on for this session and leaves the stored count alone. Picking the state
/// already in use does nothing, and switching away from a running count starts
/// that dhikr over, which is what the web app does.
class ChangeTarget {
  const ChangeTarget(this._repository);

  final SebhaRepository _repository;

  /// Returns null when nothing changed.
  Future<ChangeTargetResult?> call(SebhaState state, SebhaTarget target) async {
    final DhikrEntry? entry = state.library.entryFor(state.dhikrId);
    if (entry == null) return null;

    if (target.isFree) {
      if (state.openCounting) return null;

      final bool restarted = state.count > 0;
      SebhaState next = state.copyWith(openCounting: true);
      if (restarted) next = next.withCount(0);

      await _repository.save(next);
      return ChangeTargetResult(state: next, restarted: restarted);
    }

    final int wanted = target.count!;
    if (!state.openCounting && entry.count == wanted) return null;

    final bool restarted = state.count > 0;
    SebhaState next = state.copyWith(
      library: state.library.replace(entry.withCount(wanted)),
      openCounting: false,
    );
    if (restarted) next = next.withCount(0);

    await _repository.save(next);
    return ChangeTargetResult(state: next, restarted: restarted);
  }
}
