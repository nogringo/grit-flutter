import '../../../core/theme/app_enums.dart';
import '../../../l10n/app_localizations.dart';

/// Human-readable labels for the theme/settings enums.

String appThemeLabel(AppTheme t, AppLocalizations l10n) => switch (t) {
  AppTheme.system => l10n.system,
  AppTheme.dark => l10n.dark,
  AppTheme.light => l10n.light,
};

String appSectionLabel(AppSection s, AppLocalizations l10n) => switch (s) {
  AppSection.tasks => l10n.tasks,
  AppSection.habits => l10n.habits,
};

/// Palette style names (proper nouns, not localised).
String paletteStyleLabel(PaletteStyle p) => switch (p) {
  PaletteStyle.tonalSpot => 'Tonal Spot',
  PaletteStyle.neutral => 'Neutral',
  PaletteStyle.vibrant => 'Vibrant',
  PaletteStyle.expressive => 'Expressive',
  PaletteStyle.rainbow => 'Rainbow',
  PaletteStyle.fruitSalad => 'Fruit Salad',
  PaletteStyle.monochrome => 'Monochrome',
  PaletteStyle.fidelity => 'Fidelity',
  PaletteStyle.content => 'Content',
};

String appFontLabel(AppFont f, AppLocalizations l10n) => switch (f) {
  AppFont.poppins => 'Poppins',
  AppFont.inter => 'Inter',
  AppFont.manrope => 'Manrope',
  AppFont.montserrat => 'Montserrat',
  AppFont.figtree => 'Figtree',
  AppFont.outfit => 'Outfit',
  AppFont.googleSans => 'Google Sans',
  AppFont.systemDefault => l10n.systemDefault,
};
