// Theme and settings enums, ported 1:1 from the original Grit Kotlin app
// (core/theme/*.kt and core/settings/Sections.kt).

/// All the theme options available in-app.
enum AppTheme { system, dark, light }

/// Tonal palette styles supported by material_color_utilities' [DynamicScheme].
enum PaletteStyle {
  tonalSpot,
  neutral,
  vibrant,
  expressive,
  rainbow,
  fruitSalad,
  monochrome,
  fidelity,
  content,
}

/// All the font options available in-app.
enum AppFont {
  poppins,
  inter,
  manrope,
  montserrat,
  figtree,
  outfit,
  googleSans,
  systemDefault,
}

/// Which main page the app opens on.
enum AppSection { tasks, habits }

/// Time period for the weekly comparison chart.
enum WeeklyTimePeriod {
  months2,
  months4,
  months8,
  years1;

  int get weeks => switch (this) {
    WeeklyTimePeriod.months2 => 8,
    WeeklyTimePeriod.months4 => 16,
    WeeklyTimePeriod.months8 => 32,
    WeeklyTimePeriod.years1 => 52,
  };

  String get label => switch (this) {
    WeeklyTimePeriod.months2 => '2M',
    WeeklyTimePeriod.months4 => '4M',
    WeeklyTimePeriod.months8 => '8M',
    WeeklyTimePeriod.years1 => '1Y',
  };
}

/// Calendar view type for the heat map.
enum CalendarType { month, year }
