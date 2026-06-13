import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_enums.dart';
import '../../../l10n/app_localizations.dart';
import '../settings_controller.dart';
import 'enum_labels.dart';

class LookAndFeelPage extends ConsumerWidget {
  const LookAndFeelPage({super.key});

  /// Dynamic OS color is meaningful on Android and the desktop platforms; on
  /// web and iOS it falls back to the seed color.
  bool get _osColorsSupported {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.macOS ||
        defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.lookAndFeel)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.brightness_6_outlined),
            title: Text(l10n.appTheme),
            trailing: DropdownButton<AppTheme>(
              value: settings.appTheme,
              underline: const SizedBox.shrink(),
              items: [
                for (final t in AppTheme.values)
                  DropdownMenuItem(
                    value: t,
                    child: Text(appThemeLabel(t, l10n)),
                  ),
              ],
              onChanged: (v) => v == null ? null : controller.setAppTheme(v),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.auto_awesome),
            title: Text(l10n.materialTheme),
            subtitle: Text(
              _osColorsSupported
                  ? l10n.materialThemeDesc
                  : l10n.materialThemeUnavailable,
            ),
            value: settings.isMaterialYou && _osColorsSupported,
            onChanged: _osColorsSupported ? controller.setMaterialYou : null,
          ),
          ListTile(
            leading: const Icon(Icons.colorize_outlined),
            title: Text(l10n.selectSeed),
            subtitle: Text(l10n.selectSeedDesc),
            enabled: !(settings.isMaterialYou && _osColorsSupported),
            trailing: CircleAvatar(
              backgroundColor: Color(settings.seedColor),
              radius: 14,
            ),
            onTap: () => _pickSeedColor(context, ref, settings.seedColor),
          ),
          ListTile(
            leading: const Icon(Icons.style_outlined),
            title: Text(l10n.paletteStyle),
            enabled: !(settings.isMaterialYou && _osColorsSupported),
            trailing: DropdownButton<PaletteStyle>(
              value: settings.paletteStyle,
              underline: const SizedBox.shrink(),
              items: [
                for (final p in PaletteStyle.values)
                  DropdownMenuItem(value: p, child: Text(paletteStyleLabel(p))),
              ],
              onChanged: (v) =>
                  v == null ? null : controller.setPaletteStyle(v),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.font_download_outlined),
            title: Text(l10n.font),
            trailing: DropdownButton<AppFont>(
              value: settings.font,
              underline: const SizedBox.shrink(),
              items: [
                for (final f in AppFont.values)
                  DropdownMenuItem(
                    value: f,
                    child: Text(appFontLabel(f, l10n)),
                  ),
              ],
              onChanged: (v) => v == null ? null : controller.setFont(v),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: Text(l10n.useAmoled),
            subtitle: Text(l10n.useAmoledDesc),
            value: settings.isAmoled,
            onChanged: controller.setAmoled,
          ),
        ],
      ),
    );
  }

  Future<void> _pickSeedColor(
    BuildContext context,
    WidgetRef ref,
    int current,
  ) async {
    final l10n = AppLocalizations.of(context);
    var picked = Color(current);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.selectSeed),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: Color(current),
            onColorChanged: (c) => picked = c,
            enableAlpha: false,
            labelTypes: const [],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.save),
          ),
        ],
      ),
    );
    if (confirmed ?? false) {
      await ref.read(settingsControllerProvider.notifier).setSeedColor(picked);
    }
  }
}
