import 'dart:typed_data';

/// No-op fallback for platforms without `dart:io` (web). On web, file_picker's
/// saveFile already triggers the download, so nothing else is needed.
Future<void> writeBytesToPath(String path, Uint8List bytes) async {}
