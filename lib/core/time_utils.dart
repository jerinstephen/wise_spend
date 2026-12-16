import 'package:clock/clock.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Timezone-aware calendar and statement cycle helpers using `timezone` and `clock`.
class WorkbenchTime {
  WorkbenchTime._();

  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;
    tzdata.initializeTimeZones();
    _initialized = true;
  }

  static tz.Location istLocation() {
    ensureInitialized();
    return tz.getLocation('Asia/Kolkata');
  }

  static tz.Location resolveLocation([String? timeZoneName]) {
    ensureInitialized();
    if (timeZoneName != null && timeZoneName.isNotEmpty) {
      try {
        return tz.getLocation(timeZoneName);
      } catch (_) {
        // Fallback to Asia/Kolkata when an unknown zone name is supplied.
      }
    }
    return istLocation();
  }

  static tz.TZDateTime now(tz.Location location, [Clock? activeClock]) {
    final instant = (activeClock ?? clock).now().toUtc();
    return tz.TZDateTime.from(instant, location);
  }

  static tz.TZDateTime toLocal(DateTime dt, tz.Location location) {
    return tz.TZDateTime.from(dt.toUtc(), location);
  }

  static tz.TZDateTime startOfDay(tz.TZDateTime dt) {
    return tz.TZDateTime(dt.location, dt.year, dt.month, dt.day);
  }

  static tz.TZDateTime startOfMonth(tz.Location location, int year, int month) {
    return tz.TZDateTime(location, year, month, 1);
  }

  static tz.TZDateTime nextMonthStart(tz.Location location, int year, int month) {
    return month == 12
        ? tz.TZDateTime(location, year + 1, 1, 1)
        : tz.TZDateTime(location, year, month + 1, 1);
  }

  /// Monday 00:00:00 in [location] for the week containing [dt].
  static tz.TZDateTime startOfWeekMonday(tz.TZDateTime dt) {
    final dayStart = startOfDay(dt);
    final daysSinceMonday = dayStart.weekday - DateTime.monday;
    return tz.TZDateTime(
      dt.location,
      dayStart.year,
      dayStart.month,
      dayStart.day - daysSinceMonday,
    );
  }

  static int daysInMonth(int year, int month) {
    if (month == 12) return 31;
    return DateTime(year, month + 1, 0).day;
  }

  /// Clamps configured statement close days (including 29-31) to the month's last valid day.
  static int clampDay(int year, int month, int configuredDay) {
    final clampedLow = configuredDay < 1 ? 1 : configuredDay;
    final maxDay = daysInMonth(year, month);
    return clampedLow > maxDay ? maxDay : clampedLow;
  }

  /// Computes previous close, active cycle start, and upcoming close for [asOf].
  ///
  /// Per Spec.md Section 04:
  /// A close on the 19th includes that day in the ending cycle.
  /// The new cycle begins on the 20th.
  static StatementCycleWindow statementCycleFor({
    required tz.TZDateTime asOf,
    required int configuredCloseDay,
  }) {
    final loc = asOf.location;
    final thisMonthCloseDay = clampDay(asOf.year, asOf.month, configuredCloseDay);
    final thisMonthCloseDate =
        tz.TZDateTime(loc, asOf.year, asOf.month, thisMonthCloseDay);
    final asOfDay = startOfDay(asOf);

    late final tz.TZDateTime previousCloseDay;
    late final tz.TZDateTime nextCloseDay;

    if (!asOfDay.isAfter(thisMonthCloseDate)) {
      // Still in the cycle ending on thisMonthCloseDate.
      final prevYear = asOf.month == 1 ? asOf.year - 1 : asOf.year;
      final prevMonth = asOf.month == 1 ? 12 : asOf.month - 1;
      final prevClose = clampDay(prevYear, prevMonth, configuredCloseDay);
      previousCloseDay = tz.TZDateTime(loc, prevYear, prevMonth, prevClose);
      nextCloseDay = thisMonthCloseDate;
    } else {
      // Past this month's close; new cycle started day after thisMonthCloseDate.
      previousCloseDay = thisMonthCloseDate;
      final nextYear = asOf.month == 12 ? asOf.year + 1 : asOf.year;
      final nextMonth = asOf.month == 12 ? 1 : asOf.month + 1;
      final nextClose = clampDay(nextYear, nextMonth, configuredCloseDay);
      nextCloseDay = tz.TZDateTime(loc, nextYear, nextMonth, nextClose);
    }

    final cycleStart = tz.TZDateTime(
      loc,
      previousCloseDay.year,
      previousCloseDay.month,
      previousCloseDay.day + 1,
    );
    final cycleEndExclusive = tz.TZDateTime(
      loc,
      nextCloseDay.year,
      nextCloseDay.month,
      nextCloseDay.day + 1,
    );
    final daysRemaining = nextCloseDay.difference(asOfDay).inDays;

    return StatementCycleWindow(
      previousCloseDate: previousCloseDay,
      cycleStart: cycleStart,
      nextCloseDate: nextCloseDay,
      cycleEndExclusive: cycleEndExclusive,
      daysUntilClose: daysRemaining < 0 ? 0 : daysRemaining,
    );
  }
}

class StatementCycleWindow {
  const StatementCycleWindow({
    required this.previousCloseDate,
    required this.cycleStart,
    required this.nextCloseDate,
    required this.cycleEndExclusive,
    required this.daysUntilClose,
  });

  final tz.TZDateTime previousCloseDate;
  final tz.TZDateTime cycleStart;
  final tz.TZDateTime nextCloseDate;
  final tz.TZDateTime cycleEndExclusive;
  final int daysUntilClose;

  String get billInLabel {
    if (daysUntilClose == 0) return 'Today';
    if (daysUntilClose == 1) return 'Tomorrow';
    return '$daysUntilClose Days';
  }
}
