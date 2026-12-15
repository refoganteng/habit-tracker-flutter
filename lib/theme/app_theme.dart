import 'package:flutter/material.dart';

/// Design tokens for the Warm Paper / Editorial Journal visual language.
/// Palette: 2 core neutrals (warm paper + charcoal ink) + 1 deliberate terracotta accent.
class JournalPalette extends ThemeExtension<JournalPalette> {
  final Color canvas;
  final Color surface;
  final Color subtleSurface;
  final Color hairline;
  final Color inkPrimary;
  final Color inkSecondary;
  final Color accent;
  final Color onAccent;
  final Color error;

  const JournalPalette({
    required this.canvas,
    required this.surface,
    required this.subtleSurface,
    required this.hairline,
    required this.inkPrimary,
    required this.inkSecondary,
    required this.accent,
    required this.onAccent,
    required this.error,
  });

  // Light Mode: unbleached warm paper, charcoal ink, terracotta accent (WCAG AA verified)
  static const light = JournalPalette(
    canvas: Color(0xFFF6F2EA),
    surface: Color(0xFFFFFCF7),
    subtleSurface: Color(0xFFEAE3D5),
    hairline: Color(0xFFDDD4C3),
    inkPrimary: Color(0xFF1D1B18),
    inkSecondary: Color(0xFF5E584E),
    accent: Color(0xFFB84A27),
    onAccent: Color(0xFFFFFCF7),
    error: Color(0xFFA62626),
  );

  // Dark Mode: warm charcoal night journal, parchment ink, warm terracotta accent (WCAG AA verified)
  static const dark = JournalPalette(
    canvas: Color(0xFF161513),
    surface: Color(0xFF201E1B),
    subtleSurface: Color(0xFF2C2924),
    hairline: Color(0xFF38342E),
    inkPrimary: Color(0xFFF3EFE6),
    inkSecondary: Color(0xFFB3AA9B),
    accent: Color(0xFFE0714D),
    onAccent: Color(0xFF161513),
    error: Color(0xFFF07A7A),
  );

  @override
  JournalPalette copyWith({
    Color? canvas,
    Color? surface,
    Color? subtleSurface,
    Color? hairline,
    Color? inkPrimary,
    Color? inkSecondary,
    Color? accent,
    Color? onAccent,
    Color? error,
  }) {
    return JournalPalette(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      subtleSurface: subtleSurface ?? this.subtleSurface,
      hairline: hairline ?? this.hairline,
      inkPrimary: inkPrimary ?? this.inkPrimary,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      error: error ?? this.error,
    );
  }

  @override
  JournalPalette lerp(ThemeExtension<JournalPalette>? other, double t) {
    if (other is! JournalPalette) return this;
    return JournalPalette(
      canvas: Color.lerp(canvas, other.canvas, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      inkPrimary: Color.lerp(inkPrimary, other.inkPrimary, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      accent: Color.lerp(accent, other.accent, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      error: Color.lerp(error, other.error, t)!,
    );
  }
}

class AppTheme {
  static const String editorialSerif = 'serif';

  static ThemeData light() => _build(Brightness.light, JournalPalette.light);
  static ThemeData dark() => _build(Brightness.dark, JournalPalette.dark);

  static ThemeData _build(Brightness brightness, JournalPalette p) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: p.accent,
      onPrimary: p.onAccent,
      secondary: p.inkPrimary,
      onSecondary: p.canvas,
      error: p.error,
      onError: p.surface,
      surface: p.surface,
      onSurface: p.inkPrimary,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: p.canvas,
      extensions: [p],
      appBarTheme: AppBarTheme(
        backgroundColor: p.canvas,
        foregroundColor: p.inkPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerColor: p.hairline,
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.inkPrimary,
        contentTextStyle: TextStyle(color: p.canvas, fontSize: 14),
        actionTextColor: p.accent,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.canvas,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: p.accent, width: 1.5),
        ),
      ),
    );
  }
}

extension JournalPaletteX on BuildContext {
  JournalPalette get journal => Theme.of(this).extension<JournalPalette>()!;
}
