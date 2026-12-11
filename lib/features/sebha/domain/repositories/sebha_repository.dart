import '../entities/sebha_state.dart';

/// Reading and writing the remembered state.
///
/// This is the whole persistence contract: the implementation decides how, the
/// domain only says that a state survives a restart.
abstract interface class SebhaRepository {
  /// Never throws: a missing, corrupt or outdated record loads as a fresh
  /// state, the way the web app falls back to defaults.
  Future<SebhaState> load();

  Future<void> save(SebhaState state);
}
