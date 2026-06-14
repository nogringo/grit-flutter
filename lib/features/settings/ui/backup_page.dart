import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/app_localizations.dart';
import '../backup/backup_repository.dart';
import '../backup/backup_service.dart';
import 'widgets/settings_group.dart';

/// Backup page: export the database to a JSON file and restore it back, with a
/// filled action button per option, like Grit.
class BackupPage extends ConsumerStatefulWidget {
  const BackupPage({super.key});

  @override
  ConsumerState<BackupPage> createState() => _BackupPageState();
}

enum _ActionState { idle, busy, done }

class _BackupPageState extends ConsumerState<BackupPage> {
  _ActionState _export = _ActionState.idle;
  _ActionState _restore = _ActionState.idle;

  BackupService get _service =>
      BackupService(ref.read(backupRepositoryProvider));

  void _snack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _doExport() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _export = _ActionState.busy);
    try {
      final saved = await _service.export();
      if (!mounted) return;
      setState(() => _export = saved ? _ActionState.done : _ActionState.idle);
      if (saved) _snack(l10n.exportDone);
    } catch (_) {
      if (mounted) setState(() => _export = _ActionState.idle);
    }
  }

  Future<void> _doRestore() async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded),
        content: Text(l10n.restoreWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.restore),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    setState(() => _restore = _ActionState.busy);
    final result = await _service.restore();
    if (!mounted) return;

    if (result == null) {
      setState(() => _restore = _ActionState.idle);
      return;
    }
    setState(() {
      _restore = result == RestoreResult.success
          ? _ActionState.done
          : _ActionState.idle;
    });
    _snack(switch (result) {
      RestoreResult.success => l10n.restoreDone,
      RestoreResult.schemaMismatch => l10n.restoreSchemaMismatch,
      RestoreResult.invalidFile => l10n.restoreInvalid,
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SettingsScaffold(
      title: l10n.backup,
      groups: [
        SettingsGroup(
          children: [
            _BackupOption(
              icon: Icons.drive_folder_upload_rounded,
              title: l10n.export,
              subtitle: l10n.exportDesc,
              state: _export,
              onPressed: _doExport,
            ),
            _BackupOption(
              icon: Icons.download,
              title: l10n.restore,
              subtitle: l10n.restoreDesc,
              state: _restore,
              onPressed: _doRestore,
            ),
          ],
        ),
      ],
    );
  }
}

/// A backup option: title + description, with a full-width filled button below
/// whose icon reflects the action state (start / busy / done), like Grit.
class _BackupOption extends StatelessWidget {
  const _BackupOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.state,
    required this.onPressed,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final _ActionState state;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ListTile(
          leading: Icon(icon),
          title: Text(title),
          subtitle: Text(subtitle),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 52, right: 16, bottom: 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: state == _ActionState.busy ? null : onPressed,
              child: switch (state) {
                _ActionState.idle => const Icon(Icons.play_arrow_rounded),
                _ActionState.busy => const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                _ActionState.done => const Icon(Icons.check_circle),
              },
            ),
          ),
        ),
      ],
    );
  }
}
