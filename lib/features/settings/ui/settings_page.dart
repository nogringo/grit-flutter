import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../l10n/app_localizations.dart';

/// Root settings menu linking to the sub-pages.
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.palette_outlined),
            title: Text(l10n.lookAndFeel),
            subtitle: Text(l10n.lookAndFeelDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/look-and-feel'),
          ),
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text(l10n.behaviour),
            subtitle: Text(l10n.behaviourDesc),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/behaviour'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l10n.about),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.go('/settings/about'),
          ),
        ],
      ),
    );
  }
}
