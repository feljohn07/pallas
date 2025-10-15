import 'dart:io';
import 'package:path/path.dart' as p;

/// A utility to discover all relevant Dart files within a project directory.
class FileFinder {
  final _excludedPaths = const ['.dart_tool', 'build', 'test'];

  /// Recursively finds all `.dart` files in a given [directoryPath],
  /// ignoring common excluded directories.
  Future<List<File>> findDartFiles(String directoryPath) async {
    final directory = Directory(directoryPath);
    final files = <File>[];

    await for (var entity in directory.list(recursive: true, followLinks: false)) {
      if (entity is File && entity.path.endsWith('.dart') && !_isExcluded(entity.path)) {
        files.add(entity);
      }
    }
    return files;
  }

  bool _isExcluded(String path) {
    final parts = p.split(path);
    return parts.any((part) => _excludedPaths.contains(part));
  }
}
