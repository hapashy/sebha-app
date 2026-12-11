import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/audio/dhikr_audio.dart';
import '../../../../core/haptics/haptics.dart';
import '../../../../core/storage/key_value_store.dart';
import '../../data/datasources/sebha_local_datasource.dart';
import '../../data/repositories/dhikr_repository_impl.dart';
import '../../data/repositories/sebha_repository_impl.dart';
import '../../domain/entities/sebha_state.dart';
import '../../domain/repositories/dhikr_repository.dart';
import '../../domain/repositories/sebha_repository.dart';
import '../../domain/usecases/add_dhikr.dart';
import '../../domain/usecases/change_target.dart';
import '../../domain/usecases/delete_dhikr.dart';
import '../../domain/usecases/reorder_dhikr.dart';
import '../../domain/usecases/reset_count.dart';
import '../../domain/usecases/reset_library.dart';
import '../../domain/usecases/restore_state.dart';
import '../../domain/usecases/select_dhikr.dart';
import '../../domain/usecases/set_muted.dart';
import '../../domain/usecases/tap_count.dart';
import '../../domain/usecases/update_dhikr.dart';
import '../controller/sebha_controller.dart';
import '../controller/sebha_ui_state.dart';

/// Wiring for the feature. Every dependency is a provider so a test can put a
/// fake in its place without touching the widgets.

/// Overridden in `main` with the opened device store, and in tests with
/// `InMemoryKeyValueStore`.
final Provider<KeyValueStore> keyValueStoreProvider = Provider<KeyValueStore>(
  (Ref ref) => throw UnimplementedError(
    'keyValueStoreProvider must be overridden with the opened store',
  ),
);

/// Overridden in `main` with the state loaded before the first frame, so the
/// app opens on the counter rather than on a spinner.
final Provider<SebhaState> initialStateProvider = Provider<SebhaState>(
  (Ref ref) => throw UnimplementedError(
    'initialStateProvider must be overridden with the loaded state',
  ),
);

final Provider<DhikrRepository> dhikrRepositoryProvider =
    Provider<DhikrRepository>((Ref ref) => DhikrRepositoryImpl());

final Provider<SebhaRepository> sebhaRepositoryProvider =
    Provider<SebhaRepository>((Ref ref) {
  return SebhaRepositoryImpl(
    SebhaLocalDataSource(ref.watch(keyValueStoreProvider)),
    ref.watch(dhikrRepositoryProvider),
  );
});

final Provider<DhikrAudio> dhikrAudioProvider = Provider<DhikrAudio>((Ref ref) {
  final RecordedDhikrAudio audio = RecordedDhikrAudio();
  ref.onDispose(audio.dispose);
  return audio;
});

final Provider<Haptics> hapticsProvider =
    Provider<Haptics>((Ref ref) => const SystemHaptics());

// Use cases.

final Provider<TapCount> tapCountProvider =
    Provider<TapCount>((Ref ref) => TapCount(ref.watch(sebhaRepositoryProvider)));

final Provider<ResetCount> resetCountProvider = Provider<ResetCount>(
  (Ref ref) => ResetCount(ref.watch(sebhaRepositoryProvider)),
);

final Provider<ChangeTarget> changeTargetProvider = Provider<ChangeTarget>(
  (Ref ref) => ChangeTarget(ref.watch(sebhaRepositoryProvider)),
);

final Provider<SelectDhikr> selectDhikrProvider = Provider<SelectDhikr>(
  (Ref ref) => SelectDhikr(ref.watch(sebhaRepositoryProvider)),
);

final Provider<SetMuted> setMutedProvider = Provider<SetMuted>(
  (Ref ref) => SetMuted(ref.watch(sebhaRepositoryProvider)),
);

final Provider<RestoreState> restoreStateProvider = Provider<RestoreState>(
  (Ref ref) => RestoreState(ref.watch(sebhaRepositoryProvider)),
);

// Managing the list.

final Provider<AddDhikr> addDhikrProvider =
    Provider<AddDhikr>((Ref ref) => AddDhikr(ref.watch(sebhaRepositoryProvider)));

final Provider<UpdateDhikr> updateDhikrProvider = Provider<UpdateDhikr>(
  (Ref ref) => UpdateDhikr(ref.watch(sebhaRepositoryProvider)),
);

final Provider<DeleteDhikr> deleteDhikrProvider = Provider<DeleteDhikr>(
  (Ref ref) => DeleteDhikr(ref.watch(sebhaRepositoryProvider)),
);

final Provider<ReorderDhikr> reorderDhikrProvider = Provider<ReorderDhikr>(
  (Ref ref) => ReorderDhikr(ref.watch(sebhaRepositoryProvider)),
);

final Provider<ResetLibrary> resetLibraryProvider = Provider<ResetLibrary>(
  (Ref ref) => ResetLibrary(
    ref.watch(sebhaRepositoryProvider),
    ref.watch(dhikrRepositoryProvider),
  ),
);

/// The screen's state.
final NotifierProvider<SebhaController, SebhaUiState> sebhaControllerProvider =
    NotifierProvider<SebhaController, SebhaUiState>(SebhaController.new);
