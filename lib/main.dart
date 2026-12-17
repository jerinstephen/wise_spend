import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:workmanager/workmanager.dart';

import 'core/time_utils.dart';
import 'core/workbench_theme.dart';
import 'data/database/workbench_database.dart';
import 'data/notifications/bill_reminder_service.dart';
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
          isMasked: prefs.widgetAmountsHidden || prefs.pinEnabled,
          isPinLocked: prefs.pinEnabled,
          themeMode: prefs.themeName,
          defaultMonthlyLimitPaise: prefs.monthlyLimitPaise,
        );
        await BillReminderService.notifyUpcomingIfNeeded(
          store: store,
          snapshot: snapshot,
          now: now,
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

    final lightTheme = buildWorkbenchTheme(brightness: Brightness.light);
    final darkTheme = buildWorkbenchTheme(
      brightness: Brightness.dark,
      isAmoled: themeName == 'amoled',
    );

    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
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
