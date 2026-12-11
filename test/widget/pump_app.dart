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
import 'package:sebha/core/constants/app_strings.dart';
import 'package:sebha/features/sebha/presentation/providers/sebha_providers.dart';
import 'package:sebha/features/sebha/presentation/widgets/app_icons.dart';
import 'package:sebha/features/reminders/domain/entities/reminder_slot.dart';
import 'package:sebha/features/reminders/domain/repositories/reminder_scheduler.dart';
import 'package:sebha/features/reminders/presentation/providers/reminders_providers.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_category.dart';
import 'package:sebha/features/sections/domain/entities/adhkar_item.dart';
import 'package:sebha/features/sections/presentation/providers/sections_providers.dart';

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
  List<AdhkarCategory>? categories,
  ReminderScheduler? scheduler,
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
  // Reading the section files is real I/O, so it runs outside the test's fake
  // clock; the app itself reads them before the first frame in `main`.
  final List<AdhkarCategory> sections = categories ?? fixtureSections;

  await tester.pumpWidget(
    ProviderScope(
      // A new key on every pump, so pumping the app again is a real restart:
      // the routes and the providers start over instead of being reused.
      key: UniqueKey(),
      overrides: [
        keyValueStoreProvider.overrideWithValue(keyValueStore),
        dhikrRepositoryProvider.overrideWithValue(dhikrs),
        sebhaRepositoryProvider.overrideWithValue(repository),
        initialStateProvider.overrideWithValue(initialState),
        dhikrAudioProvider.overrideWithValue(const SilentDhikrAudio()),
        hapticsProvider.overrideWithValue(const NoHaptics()),
        adhkarCategoriesProvider.overrideWith((Ref ref) => sections),
        reminderSchedulerProvider
            .overrideWithValue(scheduler ?? FakeReminderScheduler()),
      ],
      child: const SebhaApp(),
    ),
  );
  await tester.pumpAndSettle();

  return keyValueStore;
}

/// A scheduler that records what the app asked of the device.
class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.permission = true});

  bool permission;
  int permissionAsked = 0;
  final List<ReminderSlot> scheduled = <ReminderSlot>[];
  final List<String> cancelled = <String>[];

  @override
  Future<bool> ensurePermission() async {
    permissionAsked++;
    return permission;
  }

  @override
  Future<void> schedule(ReminderSlot slot) async => scheduled.add(slot);

  @override
  Future<void> cancel(String slotId) async => cancelled.add(slotId);
}

/// A section to drive the screens with, so a widget test does not depend on the
/// bundled text. The real files have their own test.
AdhkarCategory fixtureSection({
  String id = 'morning',
  String name = 'أذكار الصباح',
  List<int> counts = const <int>[1, 3],
}) =>
    AdhkarCategory(
      id: id,
      name: name,
      items: <AdhkarItem>[
        for (int i = 0; i < counts.length; i++)
          AdhkarItem(
            id: '$id-${i + 1}',
            order: i + 1,
            text: '$name — البند ${i + 1}',
            count: counts[i],
            source: 'حصن المسلم — ورد الصباح والمساء، البند ${i + 1}',
          ),
      ],
    );

/// The sections the widget tests run on: the morning one, and nothing for the
/// evening, so the not-ready card is on screen too.
final List<AdhkarCategory> fixtureSections = <AdhkarCategory>[fixtureSection()];

/// Opens the counter from the sections screen the app starts on.
///
/// The sections are read from the bundle asynchronously, so this waits for the
/// card to be there before tapping it.
Future<void> openTasbih(WidgetTester tester) async {
  final Finder card = find.text(AppStrings.openCounter);
  for (int i = 0; i < 40 && card.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 20));
  }
  await tester.tap(card);
  await tester.pumpAndSettle();
}

/// The top-bar buttons, found by what they say rather than by their place in
/// the row, so adding a button does not break a test.
Finder tileWith(String semanticLabel) => find.byWidgetPredicate(
      (Widget widget) =>
          widget is IconTile && widget.semanticLabel == semanticLabel,
    );

Finder resetButton() => tileWith(AppStrings.resetCounter);
Finder muteButton() => tileWith(AppStrings.mute);
Finder unmuteButton() => tileWith(AppStrings.unmute);
Finder pickerButton() => tileWith(AppStrings.changeDhikr);
Finder backButton() => tileWith(AppStrings.back);

/// The labelled way back to the list of adhkar, on a section or on the counter.
Finder backToSections() => find.text(AppStrings.sectionsTitle);
