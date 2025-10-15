/// Data model representing a class found in the source code.
class ClassModel {
  final String name;
  String? parentClass;
  final List<String> interfaces = [];
  final List<String> compositions = [];
  final List<FieldModel> fields = [];
  final List<MethodModel> methods = [];

  ClassModel({required this.name});

  /// ADDED: Converts this object into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'extends': parentClass,
      'implements': interfaces,
      'compositions': compositions.toSet().toList(), // Remove duplicates
      'fields': fields.map((f) => f.toJson()).toList(),
      'methods': methods.map((m) => m.toJson()).toList(),
    };
  }
}

/// Data model representing a field within a class.
class FieldModel {
  final String name;
  final String type;

  FieldModel({required this.name, required this.type});
  
  /// ADDED: Converts this object into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'type': type,
      'visibility': name.startsWith('_') ? 'private' : 'public',
    };
  }
}

/// Data model representing a method within a class.
class MethodModel {
  final String name;
  final String returnType;

  MethodModel({required this.name, required this.returnType});

  /// ADDED: Converts this object into a JSON-compatible map.
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'returnType': returnType,
      'visibility': name.startsWith('_') ? 'private' : 'public',
    };
  }
}

  