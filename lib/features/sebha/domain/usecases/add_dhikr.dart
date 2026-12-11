import 'dart:math' as math;

import '../entities/dhikr.dart';
import '../entities/dhikr_entry.dart';
import '../entities/sebha_state.dart';
import '../repositories/sebha_repository.dart';

/// What adding a dhikr did.
class AddDhikrResult {
  const AddDhikrResult({required this.state, required this.addedId});

  final SebhaState state;

  /// The new dhikr's id, or null when the name or the words were empty.
  final String? addedId;
}

/// Adds a dhikr of the owner's own to the end of the list.
///
/// A custom dhikr has no recording: the app never synthesises speech, so it is
/// counted silently. Its own count is the number the owner typed.
class AddDhikr {
  const AddDhikr(this._repository);

  final SebhaRepository _repository;

  static final math.Random _random = math.Random();

  Future<AddDhikrResult> call(
    SebhaState state, {
    required String name,
    required String text,
    required int count,
    String Function()? idFactory,
  }) async {
    final String cleanName = name.trim();
    final String cleanText = text.trim();
    if (cleanName.isEmpty || cleanText.isEmpty || count < 1) {
      return AddDhikrResult(state: state, addedId: null);
    }

    final String id = _newId(state, idFactory);
    final Dhikr dhikr = Dhikr(
      id: id,
      name: cleanName,
      text: cleanText,
      unit: cleanName,
      isCustom: true,
    );

    final SebhaState next = state.copyWith(
      library: state.library.add(DhikrEntry(dhikr: dhikr, count: count)),
      dhikrId: id,
    );
    await _repository.save(next);
    return AddDhikrResult(state: next, addedId: id);
  }

  /// `c` + the time in base 36 + a little randomness, so two dhikr added in the
  /// same second cannot collide and the id can never look like a shipped one.
  String _newId(SebhaState state, String Function()? idFactory) {
    if (idFactory != null) return idFactory();

    final String time = DateTime.now().millisecondsSinceEpoch.toRadixString(36);
    String id = 'c$time${_random.nextInt(1 << 20).toRadixString(36)}';
    while (state.library.contains(id)) {
      id = 'c$time${_random.nextInt(1 << 20).toRadixString(36)}';
    }
    return id;
  }
}
