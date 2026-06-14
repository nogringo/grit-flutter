import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';

import 'backup_repository.dart';
import 'file_writer_stub.dart' if (dart.library.io) 'file_writer_io.dart';

/// Bridges the [BackupRepository] (pure JSON) with the platform file pickers
/// for saving and loading a backup file.
class BackupService {
  const BackupService(this._repo);

  final BackupRepository _repo;

  bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.macOS ||
          defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux);

  /// Exports the database and prompts the user to save the JSON file.
  /// Returns true if a file was saved, false if cancelled.
  Future<bool> export() async {
    final json = await _repo.exportJson();
    final bytes = Uint8List.fromList(utf8.encode(json));
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp(r'[:.]'), '-')
        .split('-')
        .take(6)
        .join('-');

    final path = await FilePicker.saveFile(
      dialogTitle: 'Grit backup',
      fileName: 'grit-export-$stamp.json',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      bytes: bytes,
    );
    if (path == null) return false;

    // On desktop, saveFile only returns the chosen path; write the file.
    if (_isDesktop) {
      await writeBytesToPath(path, bytes);
    }
    return true;
  }

  /// Prompts the user to pick a backup file and restores it.
  /// Returns null if the user cancelled, otherwise the [RestoreResult].
  Future<RestoreResult?> restore() async {
    final result = await FilePicker.pickFiles(
      dialogTitle: 'Restore backup',
      type: FileType.custom,
      allowedExtensions: const ['json'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return null;

    final bytes = result.files.first.bytes;
    if (bytes == null) return RestoreResult.invalidFile;

    return _repo.importJson(utf8.decode(bytes));
  }
}
