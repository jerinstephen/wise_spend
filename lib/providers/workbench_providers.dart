import 'dart:convert';
import 'dart:io';

import 'package:clock/clock.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/flavor.dart';
import '../core/time_utils.dart';
import '../data/database/workbench_database.dart';
import '../data/repositories/workbench_store.dart';
import '../data/security/backup_service.dart';
import '../data/security/security_service.dart';
import '../domain/engines/ledger_isolate_resolver.dart';
import '../domain/engines/spending_ledger.dart';
import '../domain/models/financial_models.dart';
import '../features/widget_bridge/money_widget_bridge.dart';

const MethodChannel _platformSmsChannel = MethodChannel('com.wisespend/sms');
const MethodChannel _platformFlavorChannel = MethodChannel('com.wisespend/flavor');

final clockProvider = Provider<Clock>((ref) => clock);

final useBackgroundIsolateProvider = Provider<bool>((ref) => true);

final flavorCapabilitiesProvider = FutureProvider<FlavorCapabilities>((ref) async {
  if (!kIsWeb && Platform.isAndroid) {
    try {
      final nativeFlavor =
          await _platformFlavorChannel.invokeMethod<String>('getFlavor');
      if (nativeFlavor != null && nativeFlavor.isNotEmpty) {
        return FlavorCapabilities.fromEnvironment(overrideFlavor: nativeFlavor);
      }
    } catch (_) {
      // Fallback to dart-define in unit tests.
    }
  }
  return FlavorCapabilities.fromEnvironment();
});

final databaseProvider = Provider<WorkbenchDatabase>((ref) {
  final db = WorkbenchDatabase();
  ref.onDispose(db.close);
  return db;
});

final workbenchStoreProvider = Provider<WorkbenchStore>((ref) {
  return WorkbenchStore(
    db: ref.watch(databaseProvider),
    activeClock: ref.watch(clockProvider),
  );
});

final securityServiceProvider = Provider<SecurityService>((ref) {
  return SecurityService();
});

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService();
});

final widgetUpdaterProvider = Provider<WidgetUpdater>((ref) {
  return WidgetUpdater(WidgetStateRepository());
});

final pinUnlockedProvider = NotifierProvider<PinUnlockedNotifier, bool>(
  PinUnlockedNotifier.new,
);

class PinUnlockedNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  void lock() => state = false;
  void unlock() => state = true;
}

class InsightsMonthNotifier extends Notifier<({int year, int month})> {
  @override
  ({int year, int month}) build() {
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
    return (year: now.year, month: now.month);
  }

  void previousMonth() {
    if (state.month == 1) {
      state = (year: state.year - 1, month: 12);
    } else {
      state = (year: state.year, month: state.month - 1);
    }
  }

  void nextMonth() {
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
    if (state.year > now.year ||
        (state.year == now.year && state.month >= now.month)) {
      return; // Stop forward navigation at the current month.
    }
    if (state.month == 12) {
      state = (year: state.year + 1, month: 1);
    } else {
      state = (year: state.year, month: state.month + 1);
    }
  }
}

final insightsMonthProvider =
    NotifierProvider<InsightsMonthNotifier, ({int year, int month})>(
  InsightsMonthNotifier.new,
);

class PreferencesNotifier extends AsyncNotifier<WorkbenchPreferences> {
  @override
  Future<WorkbenchPreferences> build() async {
    return ref.watch(workbenchStoreProvider).loadPreferences();
  }

  Future<void> setThemeName(String themeName) async {
    await ref.read(workbenchStoreProvider).setPreference('themeName', themeName);
    ref.invalidateSelf();
    await future;
    await _refreshWidget();
  }

  Future<void> toggleAmountsHidden(bool hidden) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('amountsHidden', hidden.toString());
    ref.invalidateSelf();
    await future;
    await _refreshWidget();
  }

  Future<void> setMonthlyLimitPaise(int limitPaise) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('monthlyLimitPaise', limitPaise.toString());
    ref.invalidateSelf();
    await future;
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
  }

  Future<void> setWeeklyLimitPaise(int limitPaise) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('weeklyLimitPaise', limitPaise.toString());
    ref.invalidateSelf();
    await future;
    await ref.read(ledgerSnapshotProvider.notifier).refresh();
  }

  Future<void> setPinEnabled(bool enabled) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('pinEnabled', enabled.toString());
    ref.invalidateSelf();
    await future;
    await _refreshWidget();
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('biometricEnabled', enabled.toString());
    ref.invalidateSelf();
    await future;
  }

  Future<void> setProEntitlement(bool active) async {
    await ref
        .read(workbenchStoreProvider)
        .setPreference('proEntitlementActive', active.toString());
    ref.invalidateSelf();
    await future;
  }

  Future<void> _refreshWidget() async {
    final snapshot = ref.read(ledgerSnapshotProvider).asData?.value;
    if (snapshot == null) return;
    final store = ref.read(workbenchStoreProvider);
    final prefs = await future;
    final accounts = await store.getAccounts();
    final placements = await store.getWidgetPlacements();
    final loc = WorkbenchTime.istLocation();
    final now = WorkbenchTime.now(loc, ref.read(clockProvider));
    final isMasked = prefs.amountsHidden || prefs.pinEnabled;
    await ref.read(widgetUpdaterProvider).refreshAll(
          snapshot: snapshot,
          accounts: accounts,
          placements: placements,
          now: now,
          isMasked: isMasked,
          themeMode: prefs.themeName,
          defaultMonthlyLimitPaise: prefs.monthlyLimitPaise,
        );
  }
}

final preferencesProvider =
    AsyncNotifierProvider<PreferencesNotifier, WorkbenchPreferences>(
  PreferencesNotifier.new,
);

class LedgerSnapshotNotifier extends AsyncNotifier<LedgerResolutionSnapshot> {
  int _activeEpoch = 0;

  @override
  Future<LedgerResolutionSnapshot> build() async {
    final store = ref.watch(workbenchStoreProvider);
    final month = ref.watch(insightsMonthProvider);
    final useIsolate = ref.watch(useBackgroundIsolateProvider);
    final epoch = ++_activeEpoch;

    final snapshot = await store.resolveLedger(
      insightsYear: month.year,
      insightsMonth: month.month,
      useIsolate: useIsolate,
    );

    if (epoch != _activeEpoch) {
      // Ignore stale async response if superseded.
      return state.value ?? snapshot;
    }

    // Push updated Money Widget payload asynchronously without blocking UI.
    _pushWidgetUpdate(snapshot);
    return snapshot;
  }

  Future<void> refresh() async {
    final previous = state;
    final store = ref.read(workbenchStoreProvider);
    final month = ref.read(insightsMonthProvider);
    final useIsolate = ref.read(useBackgroundIsolateProvider);
    final epoch = ++_activeEpoch;

    try {
      final fresh = await store.resolveLedger(
        insightsYear: month.year,
        insightsMonth: month.month,
        useIsolate: useIsolate,
      );
      if (epoch != _activeEpoch) return;
      state = AsyncData(fresh);
      _pushWidgetUpdate(fresh);
    } catch (e, st) {
      if (epoch != _activeEpoch) return;
      if (!previous.hasValue) {
        state = AsyncError(e, st);
      }
    }
  }

  Future<void> _pushWidgetUpdate(LedgerResolutionSnapshot snapshot) async {
    try {
      final store = ref.read(workbenchStoreProvider);
      final prefs = await store.loadPreferences();
      final accounts = await store.getAccounts();
      final placements = await store.getWidgetPlacements();
      final loc = WorkbenchTime.istLocation();
      final now = WorkbenchTime.now(loc, ref.read(clockProvider));
      final isMasked = prefs.amountsHidden || prefs.pinEnabled;
      await ref.read(widgetUpdaterProvider).refreshAll(
            snapshot: snapshot,
            accounts: accounts,
            placements: placements,
            now: now,
            isMasked: isMasked,
            themeMode: prefs.themeName,
            defaultMonthlyLimitPaise: prefs.monthlyLimitPaise,
          );
    } catch (_) {
      // Non-fatal in test/headless environments.
    }
  }
}

final ledgerSnapshotProvider =
    AsyncNotifierProvider<LedgerSnapshotNotifier, LedgerResolutionSnapshot>(
  LedgerSnapshotNotifier.new,
);

/// Independent SQL-indexed Top 10 Spends query with stale-month cancellation.
final top10SpendsProvider =
    FutureProvider.autoDispose<List<TopSpendRow>>((ref) async {
  final month = ref.watch(insightsMonthProvider);
  ref.watch(ledgerSnapshotProvider);
  var cancelled = false;
  ref.onDispose(() => cancelled = true);

  final db = ref.watch(databaseProvider);
  final loc = WorkbenchTime.istLocation();
  final rows = await db.queryTop10Spends(
    year: month.year,
    month: month.month,
    location: loc,
  );
  if (cancelled) {
    throw StateError('Stale Top 10 Spends response discarded');
  }
  return rows;
});

@immutable
class ActivityFilter {
  const ActivityFilter({
    this.searchQuery = '',
    this.flow,
    this.category,
    this.year,
    this.month,
  });

  final String searchQuery;
  final FlowType? flow;
  final String? category;
  final int? year;
  final int? month;

  ActivityFilter copyWith({
    String? searchQuery,
    FlowType? flow,
    bool clearFlow = false,
    String? category,
    bool clearCategory = false,
    int? year,
    int? month,
    bool clearPeriod = false,
  }) {
    return ActivityFilter(
      searchQuery: searchQuery ?? this.searchQuery,
      flow: clearFlow ? null : (flow ?? this.flow),
      category: clearCategory ? null : (category ?? this.category),
      year: clearPeriod ? null : (year ?? this.year),
      month: clearPeriod ? null : (month ?? this.month),
    );
  }
}

class ActivityFilterNotifier extends Notifier<ActivityFilter> {
  @override
  ActivityFilter build() => const ActivityFilter();

  void update(ActivityFilter filter) => state = filter;
}

final activityFilterProvider =
    NotifierProvider<ActivityFilterNotifier, ActivityFilter>(
  ActivityFilterNotifier.new,
);

final activityTransactionsProvider =
    FutureProvider.autoDispose<List<FinancialTransaction>>((ref) async {
  final filter = ref.watch(activityFilterProvider);
  ref.watch(ledgerSnapshotProvider);
  final db = ref.watch(databaseProvider);
  final loc = WorkbenchTime.istLocation();

  DateTime? start;
  DateTime? end;
  if (filter.year != null && filter.month != null) {
    start = WorkbenchTime.startOfMonth(loc, filter.year!, filter.month!).toUtc();
    end = WorkbenchTime.nextMonthStart(loc, filter.year!, filter.month!).toUtc();
  }

  return db.queryActivity(
    startInclusive: start,
    endExclusive: end,
    searchQuery: filter.searchQuery,
    flow: filter.flow,
    category: filter.category,
    limit: 50,
  );
});

/// Helper to query Android SMS inbox on authorized editions (`sideload`, `playBankSms`).
Future<List<Map<String, dynamic>>> fetchNativeSmsInbox({
  int limit = 200,
}) async {
  if (kIsWeb || !Platform.isAndroid) return const [];
  final raw = await _platformSmsChannel.invokeMethod<String>(
    'queryInbox',
    {'limit': limit},
  );
  if (raw == null || raw.isEmpty) return const [];
  final decoded = jsonDecode(raw) as List<dynamic>;
  return decoded.map((e) => Map<String, dynamic>.from(e as Map)).toList();
}
