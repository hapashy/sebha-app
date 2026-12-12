import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/storage/key_value_store.dart';
import 'core/theme/app_colors.dart';
import 'features/reminders/data/system_zone.dart';
import 'features/sebha/data/datasources/sebha_local_datasource.dart';
import 'features/sebha/data/repositories/dhikr_repository_impl.dart';
import 'features/sebha/data/repositories/sebha_repository_impl.dart';
import 'features/sebha/domain/entities/sebha_state.dart';
import 'features/sebha/domain/repositories/dhikr_repository.dart';
import 'features/sebha/domain/repositories/sebha_repository.dart';
import 'features/sebha/domain/usecases/load_sebha_state.dart';
import 'features/sebha/presentation/providers/sebha_providers.dart';
import 'features/sections/data/repositories/adhkar_content_repository_impl.dart';
import 'features/sections/domain/entities/adhkar_category.dart';
import 'features/sections/presentation/providers/sections_providers.dart';

/// The composition root: the only place that knows which implementation goes
/// behind each port. Everything below it takes its dependencies from a
/// provider, so the widgets never build a repository themselves.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations(<DeviceOrientation>[
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: AppColors.ink,
    systemNavigationBarIconBrightness: Brightness.light,
  ));

  final KeyValueStore store = await SharedPreferencesStore.open();

  // The device's own zone, before anything is scheduled: a reminder is a wall
  // clock on his phone, and a zone assumed to be UTC puts every one of them
  // hours off.
  await prepareDeviceTimeZone();

  final DhikrRepository dhikrs = DhikrRepositoryImpl();
  final SebhaRepository sebha = SebhaRepositoryImpl(
    SebhaLocalDataSource(store),
    dhikrs,
  );

  // Read before the first frame, so the app opens on the count the owner left
  // and on its sections rather than on a spinner.
  final SebhaState initialState = await LoadSebhaState(sebha)();
  final List<AdhkarCategory> categories =
      await AdhkarContentRepositoryImpl().categories();

  runApp(
    ProviderScope(
      overrides: [
        keyValueStoreProvider.overrideWithValue(store),
        dhikrRepositoryProvider.overrideWithValue(dhikrs),
        sebhaRepositoryProvider.overrideWithValue(sebha),
        initialStateProvider.overrideWithValue(initialState),
        adhkarCategoriesProvider
            .overrideWith((Ref ref) => categories),
      ],
      child: const SebhaApp(),
    ),
  );
}
