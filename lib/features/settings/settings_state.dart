import 'package:flutter/foundation.dart';

import '../../core/theme/app_enums.dart';

/// Snapshot of all user preferences. Mirrors the original ThemeDatastore +
/// SettingsDatastore fields.
@immutable
class SettingsState {
  const SettingsState({
    this.appTheme = AppTheme.system,
    this.seedColor = 0xFFFFB780,
    this.isAmoled = false,
    this.paletteStyle = PaletteStyle.tonalSpot,
    this.isMaterialYou = false,
    this.font = AppFont.figtree,
    this.startOfWeek = DateTime.monday,
    this.startingPage = AppSection.tasks,
    this.is24Hr = false,
    this.compactView = false,
    this.notificationsEnabled = true,
    this.biometricLockEnabled = false,
    this.taskReorderEnabled = true,
    this.localeCode,
  });

  final AppTheme appTheme;
  final int seedColor;
  final bool isAmoled;
  final PaletteStyle paletteStyle;
  final bool isMaterialYou;
  final AppFont font;

  /// Weekday the week starts on (Mon = 1 .. Sun = 7).
  final int startOfWeek;
  final AppSection startingPage;
  final bool is24Hr;
  final bool compactView;
  final bool notificationsEnabled;
  final bool biometricLockEnabled;
  final bool taskReorderEnabled;

  /// Selected app language code (e.g. 'en'), or null to follow the system.
  final String? localeCode;

  SettingsState copyWith({
    AppTheme? appTheme,
    int? seedColor,
    bool? isAmoled,
    PaletteStyle? paletteStyle,
    bool? isMaterialYou,
    AppFont? font,
    int? startOfWeek,
    AppSection? startingPage,
    bool? is24Hr,
    bool? compactView,
    bool? notificationsEnabled,
    bool? biometricLockEnabled,
    bool? taskReorderEnabled,
    String? localeCode,
    bool clearLocale = false,
  }) {
    return SettingsState(
      appTheme: appTheme ?? this.appTheme,
      seedColor: seedColor ?? this.seedColor,
      isAmoled: isAmoled ?? this.isAmoled,
      paletteStyle: paletteStyle ?? this.paletteStyle,
      isMaterialYou: isMaterialYou ?? this.isMaterialYou,
      font: font ?? this.font,
      startOfWeek: startOfWeek ?? this.startOfWeek,
      startingPage: startingPage ?? this.startingPage,
      is24Hr: is24Hr ?? this.is24Hr,
      compactView: compactView ?? this.compactView,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      taskReorderEnabled: taskReorderEnabled ?? this.taskReorderEnabled,
      localeCode: clearLocale ? null : (localeCode ?? this.localeCode),
    );
  }
}
