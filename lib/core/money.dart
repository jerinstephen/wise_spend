import 'package:decimal/decimal.dart';
import 'package:intl/intl.dart';

/// Exact integer-paise money utilities (₹1 = 100 paise).
/// Never uses IEEE 754 `double` for monetary arithmetic.
class MoneyFormat {
  MoneyFormat._();

  static const String trueMinus = '\u2212';

  static final NumberFormat _wholeInr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 0,
  );

  /// Parses a user-entered rupee string (e.g. "1,234.50" or "5999.99") into exact paise.
  static int? parseRupeesToPaise(String raw) {
    final cleaned = raw.replaceAll(',', '').replaceAll('₹', '').trim();
    if (cleaned.isEmpty) return null;
    final parsed = Decimal.tryParse(cleaned);
    if (parsed == null) return null;
    final paiseDecimal = (parsed * Decimal.fromInt(100)).round();
    return paiseDecimal.toBigInt().toInt();
  }

  /// Converts paise into exact [Decimal] rupees.
  static Decimal paiseToDecimal(int paise) {
    return (Decimal.fromInt(paise) / Decimal.fromInt(100)).toDecimal();
  }

  /// Formats [paise] using Indian grouping (`en_IN`) and preserves meaningful paise.
  ///
  /// When [useTrueMinus] is true and [paise] > 0 (for spend displays), prefixes `−`.
  /// Negative values always use the true minus sign `−`.
  static String formatPaise(
    int paise, {
    bool useTrueMinusForPositive = false,
    bool showPlusForPositive = false,
    bool masked = false,
  }) {
    if (masked) return '••••';

    final isNegative = paise < 0;
    final absPaise = paise.abs();
    final exactFormatted = _formatExactAbsPaise(absPaise);

    if (isNegative || (useTrueMinusForPositive && paise > 0)) {
      return '$trueMinus$exactFormatted';
    }
    if (showPlusForPositive && paise > 0) {
      return '+$exactFormatted';
    }
    return exactFormatted;
  }

  static String _formatExactAbsPaise(int absPaise) {
    final rupees = absPaise ~/ 100;
    final remPaise = absPaise % 100;
    if (remPaise == 0) {
      return _wholeInr.format(rupees);
    }
    // Use intl grouping for integer part + exact 2-digit paise suffix
    // so IEEE 754 rounding never alters fractional paise.
    final groupedRupees = _wholeInr.format(rupees);
    final paiseStr = remPaise.toString().padLeft(2, '0');
    return '$groupedRupees.$paiseStr';
  }

  /// Neutral accessibility label that avoids leaking amounts when masked.
  static String semanticsAmount(int? paise, {required bool masked}) {
    if (masked) return 'Hidden Amount';
    if (paise == null) return 'Amount Unavailable';
    return formatPaise(paise);
  }
}
