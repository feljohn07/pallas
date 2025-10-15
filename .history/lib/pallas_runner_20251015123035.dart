import 'dart:io';
import 'package:pallas/file_finder.dart';
import 'package:pallas/core/analysis_engine.dart';
import 'package:pallas/core/plantuml_generator.dart';
import 'package:pallas/core/json_generator.dart'; // ADDED

/// Orchestrates the entire UML generation process.
class PallasRunner {
  final FileFinder _fileFinder;
  final AnalysisEngine _analysisEngine;
  final PlantUmlGenerator _plantUmlGenerator;
  final JsonGenerator _jsonGenerator; // ADDED

  PallasRunner()
      : _fileFinder = FileFinder(),
        _analysisEngine = AnalysisEngine(),
        _plantUmlGenerator = PlantUmlGenerator(),
        _jsonGenerator = JsonGenerator(); // ADDED

  /// UPDATED: Now accepts a 'format' to determine the output type.
  Future<void> run(String inputPath, String outputPath, String format) async {
    // Phase 1.1: Discover all Dart files (No changes here)
    print('🔎 Searching for Dart files...');
    final files = await _fileFinder.findDartFiles(inputPath);
    print('   Found ${files.length} Dart files to analyze.');
    if (files.isEmpty) {
      print('⚠️ No Dart files found in the specified directory.');
      return;
    }

    // Phase 1.3: Analyze files and populate the code model (No changes here)
    print('🧠 Analyzing code structure...');
    final classModels = await _analysisEngine.analyze(files);
    print('   Identified ${classModels.length} classes.');

    // Phase 1.4: Generate output based on the chosen format
    String outputContent;
    if (format == 'json') {
      print('✍️ Generating JSON output...');
      outputContent = _jsonGenerator.generate(classModels);
    } else {
      print('✍️ Generating PlantUML diagram code...');
      outputContent = _plantUmlGenerator.generate(classModels);
    }

    // Write the output to a file
    final outputFile = File(outputPath);
    await outputFile.create(recursive: true);
    await outputFile.writeAsString(outputContent);
  }
}

