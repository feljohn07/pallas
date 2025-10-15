import 'dart:io';
import 'package:args/args.dart';
import 'package:pallas/pallas_runner.dart';
import 'package:path/path.dart' as p;

const String version = '1.0.1'; // Bump version

void main(List<String> arguments) async {
  final parser = ArgParser()
    ..addOption('input', abbr: 'i', help: 'Required. The source directory to scan.')
    ..addOption('output', abbr: 'o', help: 'The path to save the output file.')
    ..addOption( // ADDED: New format option
      'format',
      abbr: 'f',
      help: 'The output format.',
      allowed: ['puml', 'json'],
      defaultsTo: 'puml',
    )
    ..addFlag('version', negatable: false, help: "Print the tool's version.")
    ..addFlag('help', abbr: 'h', negatable: false, help: 'Show this help message.');

  try {
    final argResults = parser.parse(arguments);

    if (argResults['help']) {
      print('--- Project Pallas: Automated Dart Project Analyzer ---'); // Updated title
      print(parser.usage);
      exit(0);
    }
    
    if (argResults['version']) {
      print('Pallas version: $version');
      exit(0);
    }

    final inputPath = argResults['input'];
    if (inputPath == null || inputPath.isEmpty) {
      throw ArgumentError('The --input option is required.');
    }
    
    // UPDATED: Smartly default the output path if not provided
    final format = argResults['format'] as String;
    final outputPath = argResults['output'] ?? 'output.$format';

    final inputDir = Directory(inputPath);
    if (!await inputDir.exists()) {
      throw FileSystemException('Input directory not found:', inputPath);
    }
    
    print('🚀 Starting analysis of directory: ${p.normalize(inputDir.absolute.path)}');

    final runner = PallasRunner();
    // UPDATED: Pass the format to the runner
    await runner.run(inputDir.path, outputPath, format);
    
    print('✅ Success! Output generated at: ${p.normalize(outputPath)}');

  } on FormatException catch (e) {
    print('❌ Error: Invalid arguments. ${e.message}');
    print(parser.usage);
    exit(1);
  } on ArgumentError catch (e) {
    print('❌ Error: ${e.message}');
    print(parser.usage);
    exit(1);
  } on FileSystemException catch (e) {
    print('❌ Error: ${e.message} ${e.path}');
    exit(1);
  } catch (e) {
    print('❌ An unexpected error occurred: $e');
    exit(1);
  }
}

