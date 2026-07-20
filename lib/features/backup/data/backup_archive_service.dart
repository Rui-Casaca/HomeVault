import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:path/path.dart' as p;

/// Builds and reads the ZIP container that sits *inside* an encrypted backup.
///
/// Uses the `archive` package. The whole container is held in memory, which is
/// acceptable for a personal inventory app (compressed photos, modest sizes).
class BackupArchiveService {
  /// Packs [files] (relative path -> bytes) into a ZIP and returns its bytes.
  Uint8List zip(Map<String, List<int>> files) {
    final archive = Archive();
    files.forEach((name, bytes) {
      archive.addFile(ArchiveFile(name, bytes.length, bytes));
    });
    final encoded = ZipEncoder().encode(archive);
    if (encoded == null) {
      throw StateError('Failed to build backup archive.');
    }
    return Uint8List.fromList(encoded);
  }

  /// Returns the bytes of a single entry by [name], or null if absent.
  Uint8List? readEntry(Uint8List zipBytes, String name) {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    for (final file in archive) {
      if (file.isFile && file.name == name) {
        return Uint8List.fromList(file.content as List<int>);
      }
    }
    return null;
  }

  /// Extracts every file to [targetDir], returning the relative paths written.
  Future<List<String>> unzipToDirectory(
    Uint8List zipBytes,
    Directory targetDir,
  ) async {
    final archive = ZipDecoder().decodeBytes(zipBytes);
    final written = <String>[];
    for (final file in archive) {
      if (!file.isFile) continue;
      final outFile = File(p.join(targetDir.path, file.name));
      await outFile.parent.create(recursive: true);
      await outFile.writeAsBytes(file.content as List<int>);
      written.add(file.name);
    }
    return written;
  }
}
