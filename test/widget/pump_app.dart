import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sebha/app.dart';
import 'package:sebha/core/audio/dhikr_audio.dart';
import 'package:sebha/core/haptics/haptics.dart';
import 'package:sebha/core/storage/key_value_store.dart';
import 'package:sebha/features/sebha/data/datasources/sebha_local_datasource.dart';
import 'package:sebha/features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'package:sebha/features/sebha/data/repositories/sebha_repository_impl.dart';
import 'package:sebha/features/sebha/domain/entities/sebha_state.dart';
import 'package:sebha/features/sebha/domain/repositories/dhikr_repository.dart';
import 'package:sebha/features/sebha/domain/repositories/sebha_repository.dart';
import 'package:sebha/features/sebha/presentation/providers/sebha_providers.dart';

/// Pumps the real app against an in-memory store, silent audio and no haptics,
/// with motion switched off so the frame tree can settle.
///
/// Returns the store, so a test can read what was written or restart the app on
/// the same state.
Future<InMemoryKeyValueStore> pumpSebhaApp(
  WidgetTester tester, {
  Map<String, String>? stored,
  InMemoryKeyValueStore? store,
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1.0;
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(() {
    tester.view.reset();
    tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
  });

  final InMemoryKeyValueStore keyValueStore =
      store ?? InMemoryKeyValueStore(stored);
  final DhikrRepository dhikrs = DhikrRepositoryImpl();
  final SebhaRepository repository =
      SebhaRepositoryImpl(SebhaLocalDataSource(keyValueStore), dhikrs);
  final SebhaState initialState = await repository.load();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(keyValueStore),
        dhikrRepositoryProvider.overrideWithValue(dhikrs),
        sebhaRepositoryProvider.overrideWithValue(repository),
        initialStateProvider.overrideWithValue(initialState),
        dhikrAudioProvider.overrideWithValue(const SilentDhikrAudio()),
        hapticsProvider.overrideWithValue(const NoHaptics()),
      ],
      child: const SebhaApp(),
    ),
  );
  await tester.pumpAndSettle();

  return keyValueStore;
}
