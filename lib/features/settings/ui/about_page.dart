import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';
import 'widgets/settings_group.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsScaffold(
      title: l10n.about,
      groups: [
        Column(
          children: [
            const SizedBox(height: 8),
            Icon(
              Icons.local_fire_department,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
          ],
        ),
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.tag,
              title: l10n.version,
              trailing: const Text('0.1.0'),
            ),
            const SettingsTile(
              icon: Icons.code,
              title: 'Grit',
              subtitle:
                  'A todo list and habit tracker. Flutter rewrite of the '
                  'original Grit app by shub39. Runs on iOS, Android, web, '
                  'macOS, Windows and Linux.',
            ),
          ],
        ),
      ],
    );
  }
}
