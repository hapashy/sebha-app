import '../entities/dhikr.dart';
import '../entities/dhikr_entry.dart';
import '../entities/sebha_library.dart';
import '../entities/sebha_state.dart';
import '../repositories/dhikr_repository.dart';
import '../repositories/sebha_repository.dart';

/// Puts the list back to the seven the app ships with, in the shipped order.
///
/// The shipped seven keep the count each of them was counted to and the progress
/// already made on it. Dhikr the owner added are dropped, and their counts with
/// them. If the dhikr on screen was one of those, the app falls back to the
/// first of the seven and counts towards its own count.
class ResetLibrary {
  const ResetLibrary(this._repository, this._dhikrs);

  final SebhaRepository _repository;
  final DhikrRepository _dhikrs;

  /// Returns null when the list was already the original one.
  Future<SebhaState?> call(SebhaState state) async {
    final List<Dhikr> catalog = _dhikrs.all;
    final SebhaLibrary shipped = SebhaLibrary.fromCatalog(catalog);

    final List<DhikrEntry> entries = <DhikrEntry>[
      for (final Dhikr dhikr in catalog)
        state.library.entryFor(dhikr.id) ?? shipped.entryFor(dhikr.id)!,
    ];
    final SebhaLibrary library = SebhaLibrary(entries);

    if (library == state.library) return null;

    final Map<String, int> counts = <String, int>{
      for (final MapEntry<String, int> entry in state.counts.entries)
        if (library.contains(entry.key)) entry.key: entry.value,
    };

    final bool stillThere = library.contains(state.dhikrId);
    final SebhaState next = state.copyWith(
      library: library,
      counts: counts,
      dhikrId: stillThere ? state.dhikrId : library.first.id,
      openCounting: stillThere ? state.openCounting : false,
    );
    await _repository.save(next);
    return next;
  }
}
