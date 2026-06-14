import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';

/// Adaptive navigation scaffold hosting the three main branches
/// (Tasks / Habits / Settings).
///
/// On narrow windows (phones) it shows a bottom [NavigationBar]; on wider
/// windows (tablets, desktop, large web) it shows a side [NavigationRail],
/// which is the idiomatic layout for those form factors.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  /// Below this width a bottom bar is used; at or above it, a side rail.
  static const double _railBreakpoint = 600;

  /// At or above this width the rail is extended (labels inline with icons).
  static const double _extendedRailBreakpoint = 1100;

  void _goBranch(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Icons mirror the original Grit section icons: checklist (Tasks),
    // alarm (Habits), settings (Settings).
    final destinations = <_Destination>[
      _Destination(
        icon: Icons.checklist,
        selectedIcon: Icons.checklist,
        label: l10n.tasks,
      ),
      _Destination(
        icon: Icons.alarm,
        selectedIcon: Icons.alarm,
        label: l10n.habits,
      ),
      _Destination(
        icon: Icons.settings,
        selectedIcon: Icons.settings,
        label: l10n.settings,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final useRail = constraints.maxWidth >= _railBreakpoint;
        if (!useRail) {
          return Scaffold(
            body: navigationShell,
            bottomNavigationBar: NavigationBar(
              // Show the label only for the selected destination, like Grit.
              labelBehavior:
                  NavigationDestinationLabelBehavior.onlyShowSelected,
              selectedIndex: navigationShell.currentIndex,
              onDestinationSelected: _goBranch,
              destinations: [
                for (final d in destinations)
                  NavigationDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: d.label,
                  ),
              ],
            ),
          );
        }

        final extended = constraints.maxWidth >= _extendedRailBreakpoint;
        return Scaffold(
          body: Row(
            children: [
              NavigationRail(
                extended: extended,
                // Extended shows labels inline; when compact, show the label
                // only for the selected destination, like Grit.
                labelType: extended
                    ? NavigationRailLabelType.none
                    : NavigationRailLabelType.selected,
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: _goBranch,
                destinations: [
                  for (final d in destinations)
                    NavigationRailDestination(
                      icon: Icon(d.icon),
                      selectedIcon: Icon(d.selectedIcon),
                      label: Text(d.label),
                    ),
                ],
              ),
              const VerticalDivider(width: 1, thickness: 1),
              Expanded(child: navigationShell),
            ],
          ),
        );
      },
    );
  }
}

class _Destination {
  const _Destination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}
