import 'dart:convert';

import '../../../../core/storage/key_value_store.dart';

/// The device's own storage for the counter.
///
/// The keys and the JSON shape are the web app's, so a state written by one
/// build reads back in the other.
class SebhaLocalDataSource {
  const SebhaLocalDataSource(this._store);

  /// `sebha.v1`: the dhikr, the target and every dhikr's count.
  static const String stateKey = 'sebha.v1';

  /// `sebha.muted`: `1` or `0`.
  static const String mutedKey = 'sebha.muted';

  final KeyValueStore _store;

  Future<Map<String, Object?>?> readState() async {
    final String? raw = await _store.readString(stateKey);
    if (raw == null) return null;
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return decoded.cast<String, Object?>();
      return null;
    } on FormatException {
      return null;
    }
  }

  Future<void> writeState(Map<String, Object?> json) =>
      _store.writeString(stateKey, jsonEncode(json));

  Future<bool> readMuted() async => await _store.readString(mutedKey) == '1';

  Future<void> writeMuted(bool muted) =>
      _store.writeString(mutedKey, muted ? '1' : '0');
}
