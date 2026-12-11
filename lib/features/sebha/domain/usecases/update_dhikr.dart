import '../entities/dhikr_entry.dart';
import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// Changes a dhikr in the list: its name, its own count, and for a dhikr the
/// owner added, its words.
///
/// The words of a shipped dhikr stay as shipped, and the running count keeps
/// running: this is the list's settings, not the counter.
class UpdateDhikr {
  const UpdateDhikr(this._repository);

  final SebhaRepository _repository;

  /// Returns null when nothing changed or the dhikr is not in the list.
  Future<SebhaState?> call(
    SebhaState state, {
    required String dhikrId,
    String? name,
    String? text,
    int? count,
  }) async {
    final DhikrEntry? entry = state.library.entryFor(dhikrId);
    if (entry == null) return null;

    DhikrEntry updated = entry;

    final String? cleanName = name?.trim();
    if (cleanName != null &&
        cleanName.isNotEmpty &&
        cleanName != entry.dhikr.name) {
      updated = updated.withDhikr(updated.dhikr.copyWith(name: cleanName));
    }

    final String? cleanText = text?.trim();
    if (cleanText != null &&
        cleanText.isNotEmpty &&
        entry.dhikr.isCustom &&
        cleanText != entry.dhikr.text) {
      updated = updated.withDhikr(updated.dhikr.copyWith(text: cleanText));
    }

    if (count != null && count >= 1 && count != entry.count) {
      updated = updated.withCount(count);
    }

    if (updated == entry) return null;

    final SebhaState next =
        state.copyWith(library: state.library.replace(updated));
    await _repository.save(next);
    return next;
  }
}
