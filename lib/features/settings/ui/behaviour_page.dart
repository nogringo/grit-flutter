import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_enums.dart';
import '../../../l10n/app_localizations.dart';
import '../settings_controller.dart';
import 'widgets/settings_group.dart';

class BehaviourPage extends ConsumerWidget {
  const BehaviourPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return SettingsScaffold(
      title: l10n.behaviour,
      groups: [
        SettingsGroup(
          children: [
            SettingsTile(
              icon: Icons.schedule,
              title: l10n.use24Hr,
              subtitle: l10n.use24HrDesc,
              trailing: Switch(
                value: settings.is24Hr,
                onChanged: controller.set24Hr,
              ),
            ),
            SettingsTile(
              icon: Icons.calendar_view_week,
              title: l10n.startingDay,
              trailing: Switch(
                value: settings.startOfWeek == DateTime.sunday,
                onChanged: (sunday) => controller.setStartOfWeek(
                  sunday ? DateTime.sunday : DateTime.monday,
                ),
              ),
            ),
            SettingsTile(
              icon: Icons.home_outlined,
              title: l10n.showHabits,
              subtitle: l10n.showHabitsDesc,
              trailing: Switch(
                value: settings.startingPage == AppSection.habits,
                onChanged: (habits) => controller.setStartingPage(
                  habits ? AppSection.habits : AppSection.tasks,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
