import 'dart:io';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:pallas/core/models.dart';
import 'package:pallas/core/project_visitor.dart';

/// The main engine that uses `package:analyzer` to parse Dart files and
/// extract structural information.
class AnalysisEngine {
  /// Analyzes a list of Dart [files] and returns a map of populated
  /// [ClassModel] objects.
  Future<Map<String, ClassModel>> analyze(List<File> files) async {
    final allClassModels = <String, ClassModel>{};
    final visitor = ProjectVisitor(allClassModels);

    for (final file in files) {
      try {
        final result = await resolveFile2(path: file.path);

        // Check if the result is a valid, fully resolved unit.
        if (result is ResolvedUnitResult) {
          // Check for parsing errors before visiting.
          if (result.errors.isEmpty) {
            result.unit.visitChildren(visitor);
          } else {
            print('⚠️ Skipping file with errors: ${file.path}');
          }
        }
      } catch (e) {
        print('⚠️ Could not analyze file ${file.path}: $e');
      }
    }
    return allClassModels;
  }
}
