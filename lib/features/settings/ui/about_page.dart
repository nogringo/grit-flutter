import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../l10n/app_localizations.dart';
import 'widgets/settings_group.dart';

/// About page: app identity, why the project exists, and credit/source links.
/// Styled after Grit (horizontal app card, grouped tonal rows).
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const _repoUrl = 'https://github.com/nogringo/grit-flutter';
  static const _originalUrl = 'https://github.com/shub39/Grit';
  static const _licenseUrl = 'https://www.gnu.org/licenses/gpl-3.0.html';

  Future<void> _open(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SettingsScaffold(
      title: l10n.about,
      groups: [
        // App identity card (icon + name + version + source button).
        SettingsGroup(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: ShapeDecoration(
                      color: scheme.primaryContainer,
                      shape: const StarBorder(
                        points: 12,
                        innerRadiusRatio: 0.85,
                        pointRounding: 0.5,
                        valleyRounding: 0.5,
                      ),
                    ),
                    child: Icon(
                      Icons.local_fire_department,
                      color: scheme.onPrimaryContainer,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.appTitle,
                          style: theme.textTheme.headlineSmall,
                        ),
                        FutureBuilder<PackageInfo>(
                          future: PackageInfo.fromPlatform(),
                          builder: (context, snapshot) {
                            final info = snapshot.data;
                            return Text(
                              info?.version ?? '',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: scheme.primary,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  IconButton.filledTonal(
                    icon: const Icon(Icons.code),
                    tooltip: l10n.sourceCode,
                    onPressed: () => _open(_repoUrl),
                  ),
                ],
              ),
            ),
          ],
        ),

        // Why it exists.
        SettingsGroup(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                l10n.aboutMotivation,
                style: theme.textTheme.bodyMedium,
              ),
            ),
          ],
        ),

        // Credit + license links.
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.favorite_outline,
              title: l10n.originalApp,
              subtitle: 'github.com/shub39/Grit',
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _open(_originalUrl),
            ),
            SettingsTile(
              icon: Icons.gavel_outlined,
              title: l10n.license,
              subtitle: 'GPL-3.0',
              trailing: const Icon(Icons.open_in_new),
              onTap: () => _open(_licenseUrl),
            ),
          ],
        ),

        Center(
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Built with Flutter',
              style: theme.textTheme.labelSmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
