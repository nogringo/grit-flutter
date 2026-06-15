import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_enums.dart';
import 'settings_state.dart';

/// Provides the [SharedPreferences] instance. Overridden in [main] with the
/// already-loaded instance so reads/writes are synchronous-feeling.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider not overridden'),
);

/// Holds and persists all user settings.
final settingsControllerProvider =
    NotifierProvider<SettingsController, SettingsState>(SettingsController.new);

class SettingsController extends Notifier<SettingsState> {
  static const _kAppTheme = 'app_theme';
  static const _kSeedColor = 'seed_color';
  static const _kIsAmoled = 'is_amoled';
  static const _kPaletteStyle = 'palette_style';
  static const _kIsMaterialYou = 'is_material_you';
  static const _kFont = 'font';
  static const _kStartOfWeek = 'start_of_week';
  static const _kStartingPage = 'starting_page';
  static const _kIs24Hr = 'is_24hr';
  static const _kCompactView = 'compact_view';
  static const _kNotifications = 'notifications_enabled';
  static const _kBiometric = 'biometric_lock_enabled';
  static const _kTaskReorder = 'task_reorder_enabled';
  static const _kLocale = 'locale_code';

  SharedPreferences get _prefs => ref.read(sharedPreferencesProvider);

  @override
  SettingsState build() => _load();

  SettingsState _load() {
    final p = _prefs;
    const defaults = SettingsState();
    return SettingsState(
      appTheme:
          AppTheme.values[p.getInt(_kAppTheme) ?? defaults.appTheme.index],
      seedColor: p.getInt(_kSeedColor) ?? defaults.seedColor,
      isAmoled: p.getBool(_kIsAmoled) ?? defaults.isAmoled,
      paletteStyle: PaletteStyle
          .values[p.getInt(_kPaletteStyle) ?? defaults.paletteStyle.index],
      isMaterialYou: p.getBool(_kIsMaterialYou) ?? defaults.isMaterialYou,
      font: AppFont.values[p.getInt(_kFont) ?? defaults.font.index],
      startOfWeek: p.getInt(_kStartOfWeek) ?? defaults.startOfWeek,
      startingPage: AppSection
          .values[p.getInt(_kStartingPage) ?? defaults.startingPage.index],
      is24Hr: p.getBool(_kIs24Hr) ?? defaults.is24Hr,
      compactView: p.getBool(_kCompactView) ?? defaults.compactView,
      notificationsEnabled:
          p.getBool(_kNotifications) ?? defaults.notificationsEnabled,
      biometricLockEnabled:
          p.getBool(_kBiometric) ?? defaults.biometricLockEnabled,
      taskReorderEnabled:
          p.getBool(_kTaskReorder) ?? defaults.taskReorderEnabled,
      localeCode: p.getString(_kLocale),
    );
  }

  /// Sets the app language; pass null to follow the system locale.
  Future<void> setLocale(String? code) async {
    state = state.copyWith(localeCode: code, clearLocale: code == null);
    if (code == null) {
      await _prefs.remove(_kLocale);
    } else {
      await _prefs.setString(_kLocale, code);
    }
  }

  Future<void> setAppTheme(AppTheme value) async {
    state = state.copyWith(appTheme: value);
    await _prefs.setInt(_kAppTheme, value.index);
  }

  Future<void> setSeedColor(Color value) async {
    final argb = value.toARGB32();
    state = state.copyWith(seedColor: argb);
    await _prefs.setInt(_kSeedColor, argb);
  }

  Future<void> setAmoled(bool value) async {
    state = state.copyWith(isAmoled: value);
    await _prefs.setBool(_kIsAmoled, value);
  }

  Future<void> setPaletteStyle(PaletteStyle value) async {
    state = state.copyWith(paletteStyle: value);
    await _prefs.setInt(_kPaletteStyle, value.index);
  }

  Future<void> setMaterialYou(bool value) async {
    state = state.copyWith(isMaterialYou: value);
    await _prefs.setBool(_kIsMaterialYou, value);
  }

  Future<void> setFont(AppFont value) async {
    state = state.copyWith(font: value);
    await _prefs.setInt(_kFont, value.index);
  }

  Future<void> setStartOfWeek(int weekday) async {
    state = state.copyWith(startOfWeek: weekday);
    await _prefs.setInt(_kStartOfWeek, weekday);
  }

  Future<void> setStartingPage(AppSection value) async {
    state = state.copyWith(startingPage: value);
    await _prefs.setInt(_kStartingPage, value.index);
  }

  Future<void> set24Hr(bool value) async {
    state = state.copyWith(is24Hr: value);
    await _prefs.setBool(_kIs24Hr, value);
  }

  Future<void> setCompactView(bool value) async {
    state = state.copyWith(compactView: value);
    await _prefs.setBool(_kCompactView, value);
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await _prefs.setBool(_kNotifications, value);
    // Reschedule (or clear) every reminder to reflect the new setting.
    await ref.read(notificationServiceProvider).reconcileAll();
  }

  Future<void> setBiometricLockEnabled(bool value) async {
    state = state.copyWith(biometricLockEnabled: value);
    await _prefs.setBool(_kBiometric, value);
  }

  Future<void> setTaskReorderEnabled(bool value) async {
    state = state.copyWith(taskReorderEnabled: value);
    await _prefs.setBool(_kTaskReorder, value);
  }
}
