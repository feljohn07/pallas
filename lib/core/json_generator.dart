import 'dart:convert';
import 'package:pallas/core/models.dart';

/// Generates a JSON string from the analyzed code models.
class JsonGenerator {
  /// Converts the map of class models into a formatted JSON string.
  String generate(Map<String, ClassModel> classes) {
    // Use JsonEncoder for pretty-printing the output.
    const encoder = JsonEncoder.withIndent('  ');

    // Convert all ClassModel objects to their JSON map representation.
    final classList = classes.values.map((c) => c.toJson()).toList();

    // The top-level structure of our JSON output.
    final jsonOutput = {
      'generated_at': DateTime.now().toIso8601String(),
      'class_count': classList.length,
      'classes': classList,
    };

    return encoder.convert(jsonOutput);
  }
}
