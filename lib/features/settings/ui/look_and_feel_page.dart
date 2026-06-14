import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/app_enums.dart';
import '../../../core/theme/theme_builder.dart';
import '../../../core/widgets/grit_choice_chip.dart';
import '../../../l10n/app_localizations.dart';
import '../settings_controller.dart';
import 'enum_labels.dart';
import 'widgets/palette_circle.dart';
import 'widgets/settings_group.dart';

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
    final dynamicLocked = settings.isMaterialYou && _osColorsSupported;

    return SettingsScaffold(
      title: l10n.lookAndFeel,
      groups: [
        SettingsGroup(
          children: [
            _SelectorTile(
              icon: Icons.brightness_6_outlined,
              title: l10n.appTheme,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final t in AppTheme.values)
                    GritChoiceChip(
                      label: appThemeLabel(t, l10n),
                      selected: settings.appTheme == t,
                      onSelected: () => controller.setAppTheme(t),
                    ),
                ],
              ),
            ),
            SettingsTile(
              title: l10n.materialTheme,
              subtitle: _osColorsSupported
                  ? l10n.materialThemeDesc
                  : l10n.materialThemeUnavailable,
              trailing: Switch(
                value: settings.isMaterialYou && _osColorsSupported,
                onChanged: _osColorsSupported
                    ? controller.setMaterialYou
                    : null,
              ),
            ),
            _SelectorTile(
              icon: Icons.font_download_outlined,
              title: l10n.font,
              child: Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final f in AppFont.values)
                    GritChoiceChip(
                      label: appFontLabel(f, l10n),
                      labelStyle: _fontStyle(f),
                      selected: settings.font == f,
                      onSelected: () => controller.setFont(f),
                    ),
                ],
              ),
            ),
            // When Material You drives the colors from the OS, the manual color
            // options are hidden, like Grit.
            if (!dynamicLocked) ...[
              SettingsTile(
                title: l10n.useAmoled,
                subtitle: l10n.useAmoledDesc,
                trailing: Switch(
                  value: settings.isAmoled,
                  onChanged: controller.setAmoled,
                ),
              ),
              SettingsTile(
                title: l10n.selectSeed,
                subtitle: l10n.selectSeedDesc,
                trailing: CircleAvatar(
                  backgroundColor: Color(settings.seedColor),
                  radius: 14,
                ),
                onTap: () => _pickSeedColor(context, ref, settings.seedColor),
              ),
              _SelectorTile(
                icon: Icons.style_outlined,
                title: l10n.paletteStyle,
                subtitle: paletteStyleLabel(settings.paletteStyle),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final p in PaletteStyle.values)
                      Builder(
                        builder: (context) {
                          final scheme = ThemeBuilder.schemeFor(
                            seedColor: settings.seedColor,
                            paletteStyle: p,
                            brightness: Theme.of(context).brightness,
                          );
                          return PaletteCircle(
                            selected: settings.paletteStyle == p,
                            onTap: () => controller.setPaletteStyle(p),
                            overlayColor: scheme.primary,
                            checkColor: scheme.onPrimary,
                            colors: [
                              scheme.primary,
                              scheme.primaryContainer,
                              scheme.secondary,
                              scheme.secondaryContainer,
                              scheme.tertiary,
                              scheme.tertiaryContainer,
                            ],
                          );
                        },
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ],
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

/// Renders each font's name in its own typeface, like Grit.
TextStyle? _fontStyle(AppFont font) {
  switch (font) {
    case AppFont.poppins:
      return GoogleFonts.poppins();
    case AppFont.inter:
      return GoogleFonts.inter();
    case AppFont.manrope:
      return GoogleFonts.manrope();
    case AppFont.montserrat:
      return GoogleFonts.montserrat();
    case AppFont.figtree:
      return GoogleFonts.figtree();
    case AppFont.outfit:
      return GoogleFonts.outfit();
    case AppFont.googleSans:
      return GoogleFonts.inter();
    case AppFont.systemDefault:
      return null;
  }
}

/// A settings row whose control is a full-width selector placed below the
/// title (theme/font), matching Grit's layout.
class _SelectorTile extends StatelessWidget {
  const _SelectorTile({
    required this.icon,
    required this.title,
    required this.child,
    this.subtitle,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle!),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 52, right: 16, bottom: 12),
          child: Align(alignment: Alignment.centerLeft, child: child),
        ),
      ],
    );
  }
}
