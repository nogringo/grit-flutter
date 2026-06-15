import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../core/theme/app_enums.dart';
import '../../../core/widgets/adaptive_modal.dart';
import '../../../l10n/app_localizations.dart';
import '../settings_controller.dart';
import 'widgets/settings_group.dart';

/// Selectable app languages: null = follow the system. Labels are the
/// languages' own native names.
const _languageOptions = <(String?, String)>[
  (null, ''), // label resolved from l10n at build time
  ('en', 'English'),
  ('fr', 'Français'),
  ('es', 'Español'),
];

String _languageLabel(String? code, AppLocalizations l10n) {
  if (code == null) return l10n.systemDefault;
  for (final (c, label) in _languageOptions) {
    if (c == code) return label;
  }
  return code;
}

/// Root settings page: behaviour toggles inline, plus links to the sub-pages,
/// styled like Grit (large title, grouped tonal cards).
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsScaffold(
      title: l10n.settings,
      groups: [
        // Behaviour toggles, shown directly on the root like Grit.
        SettingsGroup(
          children: [
            SettingsTile(
              title: l10n.use24Hr,
              subtitle: l10n.use24HrDesc,
              trailing: Switch(
                value: settings.is24Hr,
                onChanged: controller.set24Hr,
              ),
            ),
            SettingsTile(
              title: l10n.startingDay,
              trailing: Switch(
                value: settings.startOfWeek == DateTime.sunday,
                onChanged: (sunday) => controller.setStartOfWeek(
                  sunday ? DateTime.sunday : DateTime.monday,
                ),
              ),
            ),
            SettingsTile(
              title: l10n.showHabits,
              subtitle: l10n.showHabitsDesc,
              trailing: Switch(
                value: settings.startingPage == AppSection.habits,
                onChanged: (habits) => controller.setStartingPage(
                  habits ? AppSection.habits : AppSection.tasks,
                ),
              ),
            ),
            // "Pause" inverts the stored "enabled" flag, like Grit.
            SettingsTile(
              title: l10n.pauseNotifications,
              subtitle: l10n.pauseNotificationsDesc,
              trailing: Switch(
                value: !settings.notificationsEnabled,
                onChanged: (paused) =>
                    controller.setNotificationsEnabled(!paused),
              ),
            ),
          ],
        ),

        // Navigation to the other settings pages.
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.palette,
              title: l10n.lookAndFeel,
              subtitle: l10n.lookAndFeelDesc,
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => context.go('/settings/look-and-feel'),
            ),
            SettingsTile(
              icon: Icons.download,
              title: l10n.backup,
              subtitle: l10n.backupDesc,
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => context.go('/settings/backup'),
            ),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final info = snapshot.data;
                return SettingsTile(
                  icon: Icons.info,
                  title: l10n.about,
                  subtitle: info?.version,
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => context.go('/settings/about'),
                );
              },
            ),
          ],
        ),

        // Language picker, alone at the end of the page.
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.language,
              title: l10n.language,
              subtitle: _languageLabel(settings.localeCode, l10n),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () => _pickLanguage(context, ref, settings.localeCode),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) {
    final l10n = AppLocalizations.of(context);
    final controller = ref.read(settingsControllerProvider.notifier);
    final scheme = Theme.of(context).colorScheme;

    const outer = Radius.circular(16);
    const inner = Radius.circular(4);
    BorderRadius groupedRadius(int i, int n) {
      if (n == 1) return const BorderRadius.all(outer);
      if (i == 0) return const BorderRadius.vertical(top: outer, bottom: inner);
      if (i == n - 1) {
        return const BorderRadius.vertical(top: inner, bottom: outer);
      }
      return const BorderRadius.all(inner);
    }

    final langs = [
      for (final (code, label) in _languageOptions)
        if (code != null) (code, label),
    ];

    return showAdaptiveModal<void>(
      context,
      // Builder gives a context under the modal route so we pop the modal
      // (not the underlying settings page).
      child: Builder(
        builder: (modalContext) {
          // Selected option morphs to a stadium with a theme color; unselected
          // stays a tonal card with the group's connected corners, like Grit.
          Widget tile(
            String? code,
            String label,
            BorderRadius unselectedRadius,
          ) {
            final selected = current == code;
            return Material(
              color: selected
                  ? scheme.secondaryContainer
                  : scheme.surfaceContainerHigh,
              clipBehavior: Clip.antiAlias,
              shape: selected
                  ? const StadiumBorder()
                  : RoundedRectangleBorder(borderRadius: unselectedRadius),
              child: ListTile(
                title: Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? scheme.onSecondaryContainer
                        : scheme.onSurface,
                  ),
                ),
                onTap: () {
                  controller.setLocale(code);
                  Navigator.of(modalContext).pop();
                },
              ),
            );
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // System default, on its own (like Grit).
              tile(null, l10n.systemDefault, const BorderRadius.all(outer)),
              const SizedBox(height: 12),
              // Supported languages, as a connected group.
              for (var i = 0; i < langs.length; i++) ...[
                if (i > 0) const SizedBox(height: 2),
                tile(langs[i].$1, langs[i].$2, groupedRadius(i, langs.length)),
              ],
            ],
          );
        },
      ),
    );
  }
}
