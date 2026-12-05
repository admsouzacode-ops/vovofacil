import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// High-contrast palette. White-on-color pairs are above WCAG AAA (7:1).
abstract final class AppColors {
  static const Color background = Color(0xFFFFFBF7);
  static const Color ink = Color(0xFF1A1A1A);
  static const Color muted = Color(0xFF3A3A3A);
  static const Color card = Color(0xFFFFFFFF);
  static const Color emergency = Color(0xFF6F0000);
  static const Color checkIn = Color(0xFF0E4A22);
  static const Color medicine = Color(0xFF0D2F6B);
  static const Color family = Color(0xFF3B1464);
  static const Color warning = Color(0xFF5C3B00);
}

enum TextSize {
  grande,
  muitoGrande;

  double get base => this == TextSize.grande ? 22 : 28;

  String get label => this == TextSize.grande ? 'Grande' : 'Muito grande';

  static TextSize parse(String? raw) {
    for (final size in TextSize.values) {
      if (size.name == raw) return size;
    }
    return TextSize.grande;
  }
}

abstract final class AppTheme {
  static ThemeData forSize(TextSize size) {
    final base = size.base;
    const family = 'AtkinsonHyperlegible';
    final text = TextTheme(
      headlineMedium: TextStyle(
        fontFamily: family,
        fontSize: base + 10,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      titleLarge: TextStyle(
        fontFamily: family,
        fontSize: base + 4,
        height: 1.25,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
      bodyLarge: TextStyle(
        fontFamily: family,
        fontSize: base,
        height: 1.35,
        fontWeight: FontWeight.w400,
        color: AppColors.ink,
      ),
      bodyMedium: TextStyle(
        fontFamily: family,
        fontSize: base,
        height: 1.35,
        fontWeight: FontWeight.w400,
        color: AppColors.muted,
      ),
      labelLarge: TextStyle(
        fontFamily: family,
        fontSize: base,
        height: 1.2,
        fontWeight: FontWeight.w700,
        color: AppColors.ink,
      ),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'AtkinsonHyperlegible',
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.medicine,
        onPrimary: Colors.white,
        secondary: AppColors.checkIn,
        onSecondary: Colors.white,
        error: AppColors.emergency,
        onError: Colors.white,
        surface: AppColors.background,
        onSurface: AppColors.ink,
      ),
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.ink,
        elevation: 0,
        centerTitle: false,
        toolbarHeight: 80,
        titleTextStyle: text.headlineMedium,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        titleTextStyle: text.headlineMedium,
        contentTextStyle: text.bodyLarge,
      ),
    );
  }
}

/// WCAG contrast ratio. Channels are the 0–1 sRGB values from [Color].
double contrastRatio(Color foreground, Color background) {
  final lighter = math.max(_luminance(foreground), _luminance(background));
  final darker = math.min(_luminance(foreground), _luminance(background));
  return (lighter + 0.05) / (darker + 0.05);
}

double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}
