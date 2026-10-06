import 'package:flutter/material.dart';

/// The app's visual language: warm paper, soft pastels, rounded everything.
///
/// Nothing here is Material's default look — surfaces are cream rather than
/// grey, corners are unusually large, and elevation is expressed as a soft
/// coloured shadow instead of a tonal overlay.
class AppTheme {
  const AppTheme._();

  // Warm neutrals. The light surface is a paper cream, not white, so the
  // white-bordered note "stickers" have something to sit on.
  static const _creamSurface = Color(0xFFFBF6F0);
  static const _creamRaised = Color(0xFFFFFDF9);
  static const _inkLight = Color(0xFF3F3648);

  static const _plumSurface = Color(0xFF1A171F);
  static const _plumRaised = Color(0xFF241F2B);
  static const _inkDark = Color(0xFFEDE6F2);

  static const _lavender = Color(0xFF9A85C9);
  static const _peach = Color(0xFFF0A08C);

  /// Corner radius used by nearly everything. Large enough to read as soft
  /// without turning rectangles into pills.
  static const radius = 22.0;

  static ThemeData of(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    final ink = isDark ? _inkDark : _inkLight;
    final surface = isDark ? _plumSurface : _creamSurface;
    final raised = isDark ? _plumRaised : _creamRaised;

    final scheme =
        ColorScheme.fromSeed(
          seedColor: _lavender,
          brightness: brightness,
        ).copyWith(
          surface: surface,
          onSurface: ink,
          surfaceContainerLow: raised,
          surfaceContainer: raised,
          surfaceContainerHigh: raised,
          secondary: _peach,
          outlineVariant: isDark
              ? const Color(0xFF3A3444)
              : const Color(0xFFE7DED4),
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: surface,
      fontFamily: 'Quicksand',
      textTheme: AppTypography.textTheme(ink),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: AppTypography.style(18, 700, ink),
        iconTheme: IconThemeData(color: ink),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: raised,
        hintStyle: AppTypography.style(15, 500, ink.withValues(alpha: 0.38)),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 16,
        ),
        border: _inputBorder(scheme.outlineVariant),
        enabledBorder: _inputBorder(scheme.outlineVariant),
        focusedBorder: _inputBorder(_lavender, width: 2),
        errorBorder: _inputBorder(scheme.error),
        focusedErrorBorder: _inputBorder(scheme.error, width: 2),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          backgroundColor: _lavender,
          foregroundColor: Colors.white,
          elevation: 0,
          textStyle: AppTypography.style(16, 700, Colors.white),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(54),
          foregroundColor: ink,
          side: BorderSide(color: scheme.outlineVariant, width: 1.6),
          textStyle: AppTypography.style(15, 600, ink),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: _lavender,
          textStyle: AppTypography.style(14, 600, _lavender),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? _creamRaised : const Color(0xFF3F3648),
        contentTextStyle: AppTypography.style(
          14,
          600,
          isDark ? _inkLight : Colors.white,
        ),
        actionTextColor: _peach,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
        ),
        titleTextStyle: AppTypography.style(19, 700, ink),
        contentTextStyle: AppTypography.style(
          14,
          500,
          ink.withValues(alpha: 0.72),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: raised,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: _lavender,
        foregroundColor: Colors.white,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }

  static OutlineInputBorder _inputBorder(Color color, {double width = 1.6}) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(radius),
        borderSide: BorderSide(color: color, width: width),
      );

  /// A soft, slightly coloured drop shadow — the "sticker lifted off paper"
  /// look that replaces Material's grey elevation everywhere in this app.
  static List<BoxShadow> softShadow(
    Brightness brightness, {
    double y = 6,
    double blur = 16,
    double opacity = 0.10,
  }) => [
    BoxShadow(
      color: brightness == Brightness.dark
          ? Colors.black.withValues(alpha: opacity * 2.4)
          : const Color(0xFF6B5B7B).withValues(alpha: opacity),
      offset: Offset(0, y),
      blurRadius: blur,
    ),
  ];
}

/// Quicksand is a variable font, so every weight is requested through the
/// `wght` axis. [fontWeight] is set as well so the engine still picks a
/// sensible fallback if the axis is ever unavailable.
class AppTypography {
  const AppTypography._();

  static TextStyle style(double size, int weight, Color color) => TextStyle(
    fontFamily: 'Quicksand',
    fontSize: size,
    height: 1.35,
    letterSpacing: 0.1,
    color: color,
    fontWeight: FontWeight.values[(weight ~/ 100) - 1],
    fontVariations: [FontVariation('wght', weight.toDouble())],
  );

  static TextTheme textTheme(Color ink) {
    final muted = ink.withValues(alpha: 0.62);
    return TextTheme(
      displaySmall: style(34, 700, ink),
      headlineMedium: style(28, 700, ink),
      headlineSmall: style(24, 700, ink),
      titleLarge: style(20, 700, ink),
      titleMedium: style(16, 600, ink),
      titleSmall: style(14, 600, ink),
      bodyLarge: style(16, 500, ink),
      bodyMedium: style(14, 500, ink),
      bodySmall: style(12, 500, muted),
      labelLarge: style(15, 600, ink),
      labelMedium: style(13, 600, muted),
      labelSmall: style(11, 600, muted),
    );
  }
}
