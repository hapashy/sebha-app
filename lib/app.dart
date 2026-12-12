import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/constants/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/reminders/presentation/providers/reminders_providers.dart';
import 'features/sebha/presentation/providers/sebha_providers.dart';
import 'features/sebha/presentation/screens/sebha_screen.dart';
import 'features/sections/presentation/screens/category_screen.dart';
import 'features/sections/presentation/screens/sections_screen.dart';

/// The app itself: the sections, Arabic, right to left.
///
/// It also owns the two things a notification needs from the app: a tap while
/// it runs, and a launch from a tap while it was closed, both of which open the
/// section the reminder was about. And it re-syncs the queue whenever it comes
/// back to the foreground, which is what rolls the seven-day window forward and
/// picks up a changed timezone.
class SebhaApp extends ConsumerStatefulWidget {
  const SebhaApp({super.key});

  @override
  ConsumerState<SebhaApp> createState() => _SebhaAppState();
}

class _SebhaAppState extends ConsumerState<SebhaApp>
    with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigator = GlobalKey<NavigatorState>();
  StreamSubscription<String>? _taps;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    _taps = ref.read(reminderSchedulerProvider).taps.listen(openSection);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // A tap that started the app, then the first sync of this run.
      final String? launched =
          await ref.read(reminderSchedulerProvider).takeLaunchCategory();
      if (launched != null) openSection(launched);
      await ref.read(sebhaControllerProvider.notifier).resyncReminders();
    });
  }

  @override
  void dispose() {
    _taps?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ref.read(sebhaControllerProvider.notifier).resyncReminders();
    }
  }

  /// Opens the section a reminder was about: the counter for a prayer, and the
  /// morning or evening adhkar for theirs.
  void openSection(String categoryId) {
    final NavigatorState? navigator = _navigator.currentState;
    if (navigator == null) return;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => categoryId == 'tasbih'
            ? const SebhaScreen()
            : CategoryScreen(categoryId: categoryId),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppStrings.appTitle,
      debugShowCheckedModeBanner: false,
      navigatorKey: _navigator,
      theme: buildAppTheme(),
      locale: const Locale('ar'),
      supportedLocales: const <Locale>[Locale('ar')],
      localizationsDelegates: const <LocalizationsDelegate<Object>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (BuildContext context, Widget? child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const SectionsScreen(),
    );
  }
}
