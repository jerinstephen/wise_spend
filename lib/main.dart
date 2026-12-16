import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmanager/workmanager.dart';

import 'core/time_utils.dart';
import 'data/database/workbench_database.dart';
import 'data/repositories/workbench_store.dart';
import 'features/shared/workbench_widgets.dart';
import 'features/widget_bridge/money_widget_bridge.dart';
import 'providers/workbench_providers.dart';
import 'router/app_router.dart';

@pragma('vm:entry-point')
void workbenchBackgroundDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WorkbenchTime.ensureInitialized();
      final db = WorkbenchDatabase();
      try {
        final store = WorkbenchStore(db: db);
        final loc = WorkbenchTime.istLocation();
        final now = WorkbenchTime.now(loc);
        final snapshot = await store.resolveLedger(
          insightsYear: now.year,
          insightsMonth: now.month,
          useIsolate: false,
        );
        final prefs = await store.loadPreferences();
        final accounts = await store.getAccounts();
        final placements = await store.getWidgetPlacements();
        await WidgetUpdater(WidgetStateRepository()).refreshAll(
          snapshot: snapshot,
          accounts: accounts,
          placements: placements,
          now: now,
          isMasked: prefs.amountsHidden || prefs.pinEnabled,
          themeMode: prefs.themeName,
          defaultMonthlyLimitPaise: prefs.monthlyLimitPaise,
        );
      } finally {
        await db.close();
      }
      return true;
    } catch (_) {
      return false;
    }
  });
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  WorkbenchTime.ensureInitialized();

  if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
    try {
      await Workmanager().initialize(workbenchBackgroundDispatcher);
      if (Platform.isAndroid) {
        await Workmanager().registerPeriodicTask(
          'swb_periodic_widget_refresh',
          'refreshMoneyWidget',
          frequency: const Duration(hours: 1),
          existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
        );
      }
    } catch (_) {
      // Safe fallback in environments without native WorkManager registration.
    }
  }

  runApp(
    const ProviderScope(
      child: SmsWorkbenchApp(),
    ),
  );
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final router = createAppRouter();
  ref.onDispose(router.dispose);
  return router;
});

class SmsWorkbenchApp extends ConsumerWidget {
  const SmsWorkbenchApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefs = ref.watch(preferencesProvider).asData?.value;
    final router = ref.watch(appRouterProvider);
    final themeName = prefs?.themeName ?? 'system';

    final ThemeMode themeMode = switch (themeName) {
      'light' => ThemeMode.light,
      'dark' || 'amoled' => ThemeMode.dark,
      _ => ThemeMode.system,
    };

    final lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF0F6B5B),
        brightness: Brightness.light,
      ),
    );

    final baseDark = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: const Color(0xFF56D4BE),
        brightness: Brightness.dark,
      ),
    );

    final darkTheme = themeName == 'amoled'
        ? baseDark.copyWith(
            scaffoldBackgroundColor: Colors.black,
            colorScheme: baseDark.colorScheme.copyWith(
              surface: Colors.black,
              surfaceContainerLow: const Color(0xFF0B0B0B),
            ),
          )
        : baseDark;

    return MaterialApp.router(
      title: 'SMS Workbench',
      theme: lightTheme,
      darkTheme: darkTheme,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        return PinLockGate(child: child ?? const SizedBox.shrink());
      },
    );
  }
}
