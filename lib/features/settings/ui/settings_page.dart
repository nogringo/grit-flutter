import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';
import 'widgets/settings_group.dart';

/// Root settings menu linking to the sub-pages, styled like Grit (grouped
/// tonal cards under a large title app bar).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsScaffold(
      title: l10n.settings,
      groups: [
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.palette_outlined,
              title: l10n.lookAndFeel,
              subtitle: l10n.lookAndFeelDesc,
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => context.go('/settings/look-and-feel'),
            ),
            SettingsTile(
              icon: Icons.tune,
              title: l10n.behaviour,
              subtitle: l10n.behaviourDesc,
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => context.go('/settings/behaviour'),
            ),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.info_outline,
              title: l10n.about,
              trailing: const Icon(Icons.arrow_forward),
              onTap: () => context.go('/settings/about'),
            ),
          ],
        ),
      ],
    );
  }
}
