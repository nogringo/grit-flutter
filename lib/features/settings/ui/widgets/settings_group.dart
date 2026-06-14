import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Settings UI primitives styled like the original Grit: a large title app bar
/// and rows rendered as connected tonal cards (surfaceContainerHigh, 16dp outer
/// corners, 4dp inner corners, 2dp gaps within a group, 16dp between groups).

/// Scaffold with a large, bold title app bar and a scrollable body of groups.
class SettingsScaffold extends StatelessWidget {
  const SettingsScaffold({
    super.key,
    required this.title,
    required this.groups,
  });

  final String title;
  final List<Widget> groups;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            // On sub-pages the back arrow sits on a filled tonal circle, like
            // Grit's FilledTonalIconButton; the root settings tab has nothing
            // to pop, so no leading button is shown.
            automaticallyImplyLeading: false,
            leading: context.canPop()
                ? Align(
                    child: IconButton.filledTonal(
                      onPressed: () => context.pop(),
                      icon: const Icon(Icons.arrow_back),
                      tooltip: MaterialLocalizations.of(
                        context,
                      ).backButtonTooltip,
                    ),
                  )
                : null,
            title: Text(title),
            titleTextStyle: Theme.of(
              context,
            ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 60),
            sliver: SliverList.separated(
              itemCount: groups.length,
              separatorBuilder: (_, _) => const SizedBox(height: 16),
              itemBuilder: (_, i) => groups[i],
            ),
          ),
        ],
      ),
    );
  }
}

/// A group of [SettingsTile]s rendered as connected tonal cards.
class SettingsGroup extends StatelessWidget {
  const SettingsGroup({super.key, required this.children});

  final List<Widget> children;

  static const _outer = Radius.circular(16);
  static const _inner = Radius.circular(4);

  BorderRadius _radius(int index, int count) {
    if (count <= 1) return const BorderRadius.all(_outer);
    if (index == 0) {
      return const BorderRadius.vertical(top: _outer, bottom: _inner);
    }
    if (index == count - 1) {
      return const BorderRadius.vertical(top: _inner, bottom: _outer);
    }
    return const BorderRadius.all(_inner);
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;
    return Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: 2),
          Material(
            color: color,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: _radius(i, children.length),
            ),
            child: children[i],
          ),
        ],
      ],
    );
  }
}

/// A single settings row (icon, title, optional description, trailing control).
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.enabled = true,
  });

  final IconData? icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      enabled: enabled,
      onTap: onTap,
      leading: icon == null ? null : Icon(icon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: trailing,
    );
  }
}
