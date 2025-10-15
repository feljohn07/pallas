import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:pallas/core/models.dart';

/// An AST Visitor that traverses the code and populates the [ClassModel] map.
class ProjectVisitor extends SimpleAstVisitor<void> {
  final Map<String, ClassModel> classes;

  ProjectVisitor(this.classes);

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final className = node.name.lexeme;
    final classModel = classes.putIfAbsent(className, () => ClassModel(name: className));

    // Check for inheritance (extends)
    if (node.extendsClause != null) {
      classModel.parentClass = node.extendsClause!.superclass.name.name;
    }

    // Check for implementation (implements)
    if (node.implementsClause != null) {
      for (final interface in node.implementsClause!.interfaces) {
        classModel.interfaces.add(interface.name.name);
      }
    }
    
    // Visit fields and methods within this class
    for (final member in node.members) {
      if (member is FieldDeclaration) {
        _visitFieldDeclaration(member, classModel);
      } else if (member is MethodDeclaration) {
        _visitMethodDeclaration(member, classModel);
      }
    }
  }

  void _visitFieldDeclaration(FieldDeclaration node, ClassModel owner) {
    final type = node.fields.type?.toString() ?? 'dynamic';
    for (final variable in node.fields.variables) {
      final fieldName = variable.name.lexeme;
      owner.fields.add(FieldModel(name: fieldName, type: type));
      
      // Basic composition detection
      // Note: This only detects composition with types defined in the same project
      // if the type name matches a class we've already parsed.
      owner.compositions.add(type);
    }
  }

  void _visitMethodDeclaration(MethodDeclaration node, ClassModel owner) {
    final methodName = node.name.lexeme;
    final returnType = node.returnType?.toString() ?? 'void';
    owner.methods.add(MethodModel(name: methodName, returnType: returnType));
  }
}
