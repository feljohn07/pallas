import 'dart:io';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:pallas/core/models.dart';
import 'package:pallas/core/project_visitor.dart';

/// The core component that parses Dart files and builds the semantic model.
class AnalysisEngine {
  /// Analyzes a list of [files] and returns a map of all found [ClassModel]s.
  Future<Map<String, ClassModel>> analyze(List<File> files) async {
    final allClassModels = <String, ClassModel>{};
    final visitor = ProjectVisitor(allClassModels);

    for (final file in files) {
      try {
        final result = await resolveFile2(path: file.path);
        if (result.errors.isEmpty) {
          result.unit.visitChildren(visitor);
        } else {
          // Silently ignore files with parsing errors for now.
          // In a more robust version, we could log these.
        }
      } catch (e) {
        print('⚠️ Could not analyze file ${file.path}: $e');
      }
    }
    return allClassModels;
  }
}
