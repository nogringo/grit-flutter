import 'dart:io';
import 'dart:typed_data';

/// Writes [bytes] to [path] on platforms that have a real filesystem
/// (desktop), where file_picker's saveFile only returns a path.
Future<void> writeBytesToPath(String path, Uint8List bytes) {
  return File(path).writeAsBytes(bytes);
}
