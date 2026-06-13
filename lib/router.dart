import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'features/app/app_shell.dart';
import 'features/habits/ui/analytics_page.dart';
import 'features/habits/ui/habits_page.dart';
import 'features/habits/ui/overall_analytics_page.dart';
import 'features/settings/ui/about_page.dart';
import 'features/settings/ui/behaviour_page.dart';
import 'features/settings/ui/look_and_feel_page.dart';
import 'features/settings/ui/settings_page.dart';
import 'features/tasks/ui/tasks_page.dart';

final _tasksNavKey = GlobalKey<NavigatorState>();
final _habitsNavKey = GlobalKey<NavigatorState>();
final _settingsNavKey = GlobalKey<NavigatorState>();

/// App router: a stateful shell with three branches (Tasks / Habits / Settings).
GoRouter createAppRouter({String initialLocation = '/tasks'}) => GoRouter(
  initialLocation: initialLocation,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          AppShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          navigatorKey: _tasksNavKey,
          routes: [
            GoRoute(
              path: '/tasks',
              builder: (context, state) => const TasksPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _habitsNavKey,
          routes: [
            GoRoute(
              path: '/habits',
              builder: (context, state) => const HabitsPage(),
              routes: [
                GoRoute(
                  path: 'overall',
                  builder: (context, state) => const OverallAnalyticsPage(),
                ),
                GoRoute(
                  path: 'analytics/:id',
                  builder: (context, state) => HabitAnalyticsPage(
                    habitId: int.parse(state.pathParameters['id']!),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          navigatorKey: _settingsNavKey,
          routes: [
            GoRoute(
              path: '/settings',
              builder: (context, state) => const SettingsPage(),
              routes: [
                GoRoute(
                  path: 'look-and-feel',
                  builder: (context, state) => const LookAndFeelPage(),
                ),
                GoRoute(
                  path: 'behaviour',
                  builder: (context, state) => const BehaviourPage(),
                ),
                GoRoute(
                  path: 'about',
                  builder: (context, state) => const AboutPage(),
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  ],
);
