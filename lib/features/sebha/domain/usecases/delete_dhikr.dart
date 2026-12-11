import '../entities/dhikr_entry.dart';
import '../entities/sebha_library.dart';
import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Takes a dhikr the owner added out of the list, and its count with it.
///
/// The seven the app ships with cannot be deleted, and neither can the last
/// dhikr left in the list: the app always has something to count.
class DeleteDhikr {
  const DeleteDhikr(this._repository);

  final SebhaRepository _repository;

  /// Returns null when the dhikr is not in the list, is one of the shipped
  /// seven, or is the only one left.
  Future<SebhaState?> call(SebhaState state, String dhikrId) async {
    final DhikrEntry? entry = state.library.entryFor(dhikrId);
    if (entry == null || !entry.isCustom) return null;
    if (state.library.entries.length <= 1) return null;

    final SebhaLibrary library = state.library.remove(dhikrId);
    final Map<String, int> counts = Map<String, int>.of(state.counts)
      ..remove(dhikrId);

    final bool stillThere = library.contains(state.dhikrId);
    final SebhaState next = state.copyWith(
      library: library,
      counts: counts,
      dhikrId: stillThere ? state.dhikrId : library.first.id,
      // The dhikr on screen is gone, so the session counts towards the one it
      // falls back to rather than carrying open counting with it.
      openCounting: stillThere ? state.openCounting : false,
    );
    await _repository.save(next);
    return next;
  }
}
