import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_enums.dart';
import '../../../l10n/app_localizations.dart';
import '../settings_controller.dart';
import 'enum_labels.dart';

class BehaviourPage extends ConsumerWidget {
  const BehaviourPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.behaviour)),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.schedule),
            title: Text(l10n.use24Hr),
            subtitle: Text(l10n.use24HrDesc),
            value: settings.is24Hr,
            onChanged: controller.set24Hr,
          ),
          SwitchListTile(
            secondary: const Icon(Icons.calendar_view_week),
            title: Text(l10n.startingDay),
            value: settings.startOfWeek == DateTime.sunday,
            onChanged: (sunday) => controller.setStartOfWeek(
              sunday ? DateTime.sunday : DateTime.monday,
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home_outlined),
            title: Text(l10n.showHabits),
            subtitle: Text(l10n.showHabitsDesc),
            trailing: DropdownButton<AppSection>(
              value: settings.startingPage,
              underline: const SizedBox.shrink(),
              items: [
                for (final s in AppSection.values)
                  DropdownMenuItem(
                    value: s,
                    child: Text(appSectionLabel(s, l10n)),
                  ),
              ],
              onChanged: (v) =>
                  v == null ? null : controller.setStartingPage(v),
            ),
          ),
        ],
      ),
    );
  }
}
