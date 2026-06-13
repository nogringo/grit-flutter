import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_color_utilities/material_color_utilities.dart';

import 'app_enums.dart';

/// Builds [ThemeData] from the user's preferences, mirroring the original
/// app's theming (seed color + 9 palette styles + AMOLED + fonts), with
/// optional OS "Material You" dynamic color.
class ThemeBuilder {
  const ThemeBuilder._();

  /// Builds a [ColorScheme] for the given [seedColor] and [paletteStyle].
  static ColorScheme schemeFor({
    required int seedColor,
    required PaletteStyle paletteStyle,
    required Brightness brightness,
  }) {
    final source = Hct.fromInt(seedColor);
    final isDark = brightness == Brightness.dark;
    final scheme = _dynamicScheme(source, paletteStyle, isDark);
    return _toColorScheme(scheme, brightness);
  }

  /// Produces the final [ThemeData]. When [dynamicScheme] is provided (OS
  /// Material You enabled and available), it is used as the base; otherwise the
  /// seed/palette is used.
  static ThemeData build({
    required Brightness brightness,
    required int seedColor,
    required PaletteStyle paletteStyle,
    required AppFont font,
    required bool amoled,
    ColorScheme? dynamicScheme,
  }) {
    var colorScheme =
        dynamicScheme ??
        schemeFor(
          seedColor: seedColor,
          paletteStyle: paletteStyle,
          brightness: brightness,
        );

    if (amoled && brightness == Brightness.dark) {
      colorScheme = colorScheme.copyWith(
        surface: Colors.black,
        surfaceContainerLowest: Colors.black,
        surfaceContainerLow: const Color(0xFF0A0A0A),
      );
    }

    final base = ThemeData(
      colorScheme: colorScheme,
      useMaterial3: true,
      scaffoldBackgroundColor: amoled && brightness == Brightness.dark
          ? Colors.black
          : null,
    );

    return base.copyWith(textTheme: _applyFont(font, base.textTheme));
  }

  static DynamicScheme _dynamicScheme(
    Hct source,
    PaletteStyle style,
    bool isDark,
  ) {
    const contrast = 0.0;
    return switch (style) {
      PaletteStyle.tonalSpot => SchemeTonalSpot(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.neutral => SchemeNeutral(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.vibrant => SchemeVibrant(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.expressive => SchemeExpressive(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.rainbow => SchemeRainbow(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.fruitSalad => SchemeFruitSalad(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.monochrome => SchemeMonochrome(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.fidelity => SchemeFidelity(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
      PaletteStyle.content => SchemeContent(
        sourceColorHct: source,
        isDark: isDark,
        contrastLevel: contrast,
      ),
    };
  }

  static ColorScheme _toColorScheme(DynamicScheme s, Brightness brightness) {
    Color c(DynamicColor dc) => Color(dc.getArgb(s));
    return ColorScheme(
      brightness: brightness,
      primary: c(MaterialDynamicColors.primary),
      onPrimary: c(MaterialDynamicColors.onPrimary),
      primaryContainer: c(MaterialDynamicColors.primaryContainer),
      onPrimaryContainer: c(MaterialDynamicColors.onPrimaryContainer),
      secondary: c(MaterialDynamicColors.secondary),
      onSecondary: c(MaterialDynamicColors.onSecondary),
      secondaryContainer: c(MaterialDynamicColors.secondaryContainer),
      onSecondaryContainer: c(MaterialDynamicColors.onSecondaryContainer),
      tertiary: c(MaterialDynamicColors.tertiary),
      onTertiary: c(MaterialDynamicColors.onTertiary),
      tertiaryContainer: c(MaterialDynamicColors.tertiaryContainer),
      onTertiaryContainer: c(MaterialDynamicColors.onTertiaryContainer),
      error: c(MaterialDynamicColors.error),
      onError: c(MaterialDynamicColors.onError),
      errorContainer: c(MaterialDynamicColors.errorContainer),
      onErrorContainer: c(MaterialDynamicColors.onErrorContainer),
      surface: c(MaterialDynamicColors.surface),
      onSurface: c(MaterialDynamicColors.onSurface),
      surfaceDim: c(MaterialDynamicColors.surfaceDim),
      surfaceBright: c(MaterialDynamicColors.surfaceBright),
      surfaceContainerLowest: c(MaterialDynamicColors.surfaceContainerLowest),
      surfaceContainerLow: c(MaterialDynamicColors.surfaceContainerLow),
      surfaceContainer: c(MaterialDynamicColors.surfaceContainer),
      surfaceContainerHigh: c(MaterialDynamicColors.surfaceContainerHigh),
      surfaceContainerHighest: c(MaterialDynamicColors.surfaceContainerHighest),
      onSurfaceVariant: c(MaterialDynamicColors.onSurfaceVariant),
      outline: c(MaterialDynamicColors.outline),
      outlineVariant: c(MaterialDynamicColors.outlineVariant),
      shadow: c(MaterialDynamicColors.shadow),
      scrim: c(MaterialDynamicColors.scrim),
      inverseSurface: c(MaterialDynamicColors.inverseSurface),
      onInverseSurface: c(MaterialDynamicColors.inverseOnSurface),
      inversePrimary: c(MaterialDynamicColors.inversePrimary),
      surfaceTint: c(MaterialDynamicColors.primary),
    );
  }

  static TextTheme _applyFont(AppFont font, TextTheme base) {
    switch (font) {
      case AppFont.poppins:
        return GoogleFonts.poppinsTextTheme(base);
      case AppFont.inter:
        return GoogleFonts.interTextTheme(base);
      case AppFont.manrope:
        return GoogleFonts.manropeTextTheme(base);
      case AppFont.montserrat:
        return GoogleFonts.montserratTextTheme(base);
      case AppFont.figtree:
        return GoogleFonts.figtreeTextTheme(base);
      case AppFont.outfit:
        return GoogleFonts.outfitTextTheme(base);
      case AppFont.googleSans:
        // No exact Google Sans on Google Fonts; Product Sans-like fallback.
        return GoogleFonts.interTextTheme(base);
      case AppFont.systemDefault:
        return base;
    }
  }
}
