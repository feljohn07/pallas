import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:pallas/core/models.dart';

/// An AST visitor that traverses the source code tree and populates the
/// [ClassModel] map with discovered classes, fields, methods, and relationships.
class ProjectVisitor extends SimpleAstVisitor<void> {
  final Map<String, ClassModel> classes;

  ProjectVisitor(this.classes);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.name.lexeme;
    final classModel =
        classes.putIfAbsent(className, () => ClassModel(name: className));

    // Handle inheritance (extends)
    if (node.extendsClause != null) {
      // Correctly access the type name using .name2.lexeme
      classModel.parentClass = node.extendsClause!.superclass.name2.lexeme;
    }

    // Handle interfaces (implements)
    if (node.implementsClause != null) {
      for (final interface in node.implementsClause!.interfaces) {
        // Correctly access the type name using .name2.lexeme
        classModel.interfaces.add(interface.name2.lexeme);
      }
    }

    // Visit all members (fields and methods) within the class
    for (final member in node.members) {
      if (member is FieldDeclaration) {
        _visitFieldDeclaration(member, classModel);
      } else if (member is MethodDeclaration) {
        _visitMethodDeclaration(member, classModel);
      }
    }
  }

  /// Extracts information from a field declaration.
  void _visitFieldDeclaration(FieldDeclaration node, ClassModel owner) {
    // The type of the field (e.g., 'String', 'UserRepository')
    final type = node.fields.type?.toString() ?? 'dynamic';
    for (final variable in node.fields.variables) {
      final fieldName = variable.name.lexeme;
      owner.fields.add(FieldModel(name: fieldName, type: type));

      // Register the type as a potential composition relationship
      owner.compositions.add(type);
    }
  }

  /// Extracts information from a method declaration.
  void _visitMethodDeclaration(MethodDeclaration node, ClassModel owner) {
    final methodName = node.name.lexeme;
    final returnType = node.returnType?.toString() ?? 'void';
    owner.methods.add(MethodModel(name: methodName, returnType: returnType));
  }
}

