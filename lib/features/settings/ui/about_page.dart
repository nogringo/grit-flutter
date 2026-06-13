import 'package:flutter/material.dart';

import '../../../l10n/app_localizations.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.about)),
      body: ListView(
        children: [
          const SizedBox(height: 24),
          Center(
            child: Icon(
              Icons.local_fire_department,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              l10n.appTitle,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),
          const SizedBox(height: 24),
          ListTile(
            leading: const Icon(Icons.tag),
            title: Text(l10n.version),
            trailing: const Text('0.1.0'),
          ),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Grit'),
            subtitle: Text(
              'A todo list and habit tracker. Flutter rewrite of the original '
              'Grit app by shub39 — runs on iOS, Android, web, macOS, Windows '
              'and Linux.',
            ),
          ),
        ],
      ),
    );
  }
}
