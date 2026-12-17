import 'package:flutter/material.dart';

@immutable
class WorkbenchColors extends ThemeExtension<WorkbenchColors> {
  const WorkbenchColors({
    required this.canvas,
    required this.card,
    required this.tonalPill,
    required this.pinkAccent,
    required this.onPinkAccent,
    required this.mintAccent,
    required this.amberAccent,
    required this.amberSurface,
    required this.lavenderAccent,
    required this.debtRed,
    required this.textPrimary,
    required this.textMuted,
    required this.hairline,
  });

  final Color canvas;
  final Color card;
  final Color tonalPill;
  final Color pinkAccent;
  final Color onPinkAccent;
  final Color mintAccent;
  final Color amberAccent;
  final Color amberSurface;
  final Color lavenderAccent;
  final Color debtRed;
  final Color textPrimary;
  final Color textMuted;
  final Color hairline;

  static const dark = WorkbenchColors(
    canvas: Color(0xFF0F0D13),
    card: Color(0xFF19161E),
    tonalPill: Color(0xFF26222D),
    pinkAccent: Color(0xFFF3B2C5),
    onPinkAccent: Color(0xFF2B121B),
    mintAccent: Color(0xFF75D5AE),
    amberAccent: Color(0xFFE5BC68),
    amberSurface: Color(0xFF211B13),
    lavenderAccent: Color(0xFFB99DF7),
    debtRed: Color(0xFFFF8A80),
    textPrimary: Color(0xFFF4EFF6),
    textMuted: Color(0xFFA29BA9),
    hairline: Color(0xFF2B2633),
  );

  static const amoled = WorkbenchColors(
    canvas: Color(0xFF000000),
    card: Color(0xFF0E0D12),
    tonalPill: Color(0xFF1C1922),
    pinkAccent: Color(0xFFF3B2C5),
    onPinkAccent: Color(0xFF2B121B),
    mintAccent: Color(0xFF75D5AE),
    amberAccent: Color(0xFFE5BC68),
    amberSurface: Color(0xFF1C160E),
    lavenderAccent: Color(0xFFB99DF7),
    debtRed: Color(0xFFFF8A80),
    textPrimary: Color(0xFFF7F4FA),
    textMuted: Color(0xFF9C96A4),
    hairline: Color(0xFF231F2B),
  );

  static const light = WorkbenchColors(
    canvas: Color(0xFFF7F5F9),
    card: Color(0xFFFFFFFF),
    tonalPill: Color(0xFFECE8F1),
    pinkAccent: Color(0xFFC25E7D),
    onPinkAccent: Color(0xFFFFFFFF),
    mintAccent: Color(0xFF147A58),
    amberAccent: Color(0xFFB07814),
    amberSurface: Color(0xFFFFF6E5),
    lavenderAccent: Color(0xFF7356B8),
    debtRed: Color(0xFFB3261E),
    textPrimary: Color(0xFF1C1B1F),
    textMuted: Color(0xFF5D5866),
    hairline: Color(0xFFE3DEE8),
  );

  static WorkbenchColors of(BuildContext context) {
    return Theme.of(context).extension<WorkbenchColors>() ??
        (Theme.of(context).brightness == Brightness.dark ? dark : light);
  }

  @override
  WorkbenchColors copyWith({
    Color? canvas,
    Color? card,
    Color? tonalPill,
    Color? pinkAccent,
    Color? onPinkAccent,
    Color? mintAccent,
    Color? amberAccent,
    Color? amberSurface,
    Color? lavenderAccent,
    Color? debtRed,
    Color? textPrimary,
    Color? textMuted,
    Color? hairline,
  }) {
    return WorkbenchColors(
      canvas: canvas ?? this.canvas,
      card: card ?? this.card,
      tonalPill: tonalPill ?? this.tonalPill,
      pinkAccent: pinkAccent ?? this.pinkAccent,
      onPinkAccent: onPinkAccent ?? this.onPinkAccent,
      mintAccent: mintAccent ?? this.mintAccent,
      amberAccent: amberAccent ?? this.amberAccent,
      amberSurface: amberSurface ?? this.amberSurface,
      lavenderAccent: lavenderAccent ?? this.lavenderAccent,
      debtRed: debtRed ?? this.debtRed,
      textPrimary: textPrimary ?? this.textPrimary,
      textMuted: textMuted ?? this.textMuted,
      hairline: hairline ?? this.hairline,
    );
  }

  @override
  WorkbenchColors lerp(ThemeExtension<WorkbenchColors>? other, double t) {
    if (other is! WorkbenchColors) return this;
    return WorkbenchColors(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      card: Color.lerp(card, other.card, t)!,
      tonalPill: Color.lerp(tonalPill, other.tonalPill, t)!,
      pinkAccent: Color.lerp(pinkAccent, other.pinkAccent, t)!,
      onPinkAccent: Color.lerp(onPinkAccent, other.onPinkAccent, t)!,
      mintAccent: Color.lerp(mintAccent, other.mintAccent, t)!,
      amberAccent: Color.lerp(amberAccent, other.amberAccent, t)!,
      amberSurface: Color.lerp(amberSurface, other.amberSurface, t)!,
      lavenderAccent: Color.lerp(lavenderAccent, other.lavenderAccent, t)!,
      debtRed: Color.lerp(debtRed, other.debtRed, t)!,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t)!,
      textMuted: Color.lerp(textMuted, other.textMuted, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
    );
  }
}

ThemeData buildWorkbenchTheme({
  required Brightness brightness,
  bool isAmoled = false,
}) {
  final tokens = brightness == Brightness.light
      ? WorkbenchColors.light
      : (isAmoled ? WorkbenchColors.amoled : WorkbenchColors.dark);

  final scheme = ColorScheme.fromSeed(
    seedColor: tokens.pinkAccent,
    brightness: brightness,
  ).copyWith(
    surface: tokens.canvas,
    surfaceContainer: tokens.card,
    surfaceContainerHigh: tokens.tonalPill,
    primary: tokens.pinkAccent,
    onPrimary: tokens.onPinkAccent,
    secondary: tokens.mintAccent,
    error: tokens.debtRed,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: tokens.canvas,
    cardTheme: CardThemeData(
      color: tokens.card,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: tokens.hairline, width: 0.75),
      ),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: tokens.canvas,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      titleTextStyle: TextStyle(
        color: tokens.textPrimary,
        fontSize: 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: tokens.canvas,
      surfaceTintColor: Colors.transparent,
      indicatorColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 12,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
          color: selected ? tokens.pinkAccent : tokens.textMuted,
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? tokens.pinkAccent : tokens.textMuted,
        );
      }),
    ),
    extensions: [tokens],
  );
}
