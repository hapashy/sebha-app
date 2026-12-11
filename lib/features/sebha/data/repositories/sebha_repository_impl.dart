import '../../domain/entities/sebha_library.dart';
import '../../domain/entities/sebha_state.dart';
import '../../domain/repositories/dhikr_repository.dart';
import '../../domain/repositories/sebha_repository.dart';
import '../datasources/sebha_local_datasource.dart';
import '../models/sebha_snapshot_model.dart';

/// Keeps the counter in device storage, in the web app's own format plus the
/// owner's list.
class SebhaRepositoryImpl implements SebhaRepository {
  const SebhaRepositoryImpl(this._local, this._dhikrs);

  final SebhaLocalDataSource _local;
  final DhikrRepository _dhikrs;

  @override
  Future<SebhaState> load() async {
    final bool muted = await _local.readMuted();
    final Map<String, Object?>? stored = await _local.readState();

    if (stored == null) {
      return SebhaState.initial(
        library: SebhaLibrary.fromCatalog(_dhikrs.all),
        muted: muted,
      );
    }

    return SebhaSnapshotModel.parse(stored, dhikrs: _dhikrs).toState(muted: muted);
  }

  @override
  Future<void> save(SebhaState state) async {
    await _local.writeState(SebhaSnapshotModel.fromState(state).toJson());
    await _local.writeMuted(state.muted);
  }
}
