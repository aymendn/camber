import 'dart:io';
import 'dart:isolate';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

/// Reads declarations without resolving Flutter or running package code.
class Api {
  new() {
    for (final package in ['camber', 'camber_ai']) {
      final src = Directory('../../packages/$package/lib/src');
      for (final file in src.listSync(recursive: true).whereType<File>()) {
        if (file.path.endsWith('.dart')) _read(file);
      }
    }
    _read(File('../../packages/camber_charts/lib/camber_charts.dart'));
    _read(File('../../packages/camber_charts/lib/src/common.dart'));
    _read(File('../../packages/camber_charts/lib/src/donut.dart'));
    // Follow super parameters such as Page.key and PageRoute.settings.
    for (final file in ['form', 'framework', 'navigator', 'pages', 'routes']) {
      final uri = Uri.parse('package:flutter/src/widgets/$file.dart');
      _read(File.fromUri(Isolate.resolvePackageUriSync(uri)!));
    }
  }

  final _classes = <String, ClassDeclaration>{};
  final _enums = <String, EnumDeclaration>{};
  final _functions = <String, FunctionDeclaration>{};

  void _read(File file) {
    final unit = parseString(
      content: file.readAsStringSync(),
      throwIfDiagnostics: false,
    ).unit;
    for (final node in unit.declarations) {
      switch (node) {
        case ClassDeclaration():
          _classes[node.namePart.typeName.lexeme] = node;
        case EnumDeclaration():
          _enums[node.namePart.typeName.lexeme] = node;
        case FunctionDeclaration():
          _functions[node.name.lexeme] = node;
      }
    }
  }

  String _doc(AnnotatedNode? node) =>
      node?.documentationComment?.tokens
          .map((token) => token.lexeme.substring(3).trim())
          .takeWhile((line) => !line.startsWith('```'))
          .join(' ')
          .trim()
          .replaceAllMapped(RegExp(r'\[([\w.]+)\]'), (m) => '`${m[1]}`')
          .replaceAll('|', r'\|') ??
      '';

  /// Expands a declaration into portable Markdown, with constructors.
  String describe(String name) {
    final out = StringBuffer();
    if (_enums[name] case final node?) {
      out.writeln(
        '### $name\n\n${_doc(node)}\n\n| Value | Meaning |\n| --- | --- |',
      );
      for (final value in node.body.constants) {
        out.writeln('| `${value.name.lexeme}` | ${_doc(value)} |');
      }
    } else if (_functions[name] case final node?) {
      out.writeln('### $name\n\n${_doc(node)}\n');
      _table(out, node.functionExpression.parameters!, null);
    } else if (_classes[name] case final node?) {
      out.writeln('### $name\n\n${_doc(node)}\n');
      for (final ctor
          in node.body.members.whereType<ConstructorDeclaration>()) {
        final suffix = ctor.name?.lexeme;
        if (suffix != null && suffix.startsWith('_')) continue;
        if (suffix != null && suffix != 'new') {
          out.writeln('#### $name.$suffix\n');
        }
        if (_doc(ctor).isNotEmpty) out.writeln('${_doc(ctor)}\n');
        _table(out, ctor.parameters, node);
      }
    } else {
      throw StateError('Unknown API: $name');
    }
    return out.toString();
  }

  void _table(
    StringBuffer out,
    FormalParameterList list,
    ClassDeclaration? owner,
  ) {
    if (list.parameters.isEmpty) return;
    out.writeln('| Parameter | Default | Description |\n| --- | --- | --- |');
    for (final param in list.parameters) {
      final name = param.name!.lexeme;
      final (type, value, note) = _details(owner, param);
      final fallback = param.isRequired
          ? '**Required**'
          : '`${value ?? 'null'}`';
      out.writeln('| `$name`<br>`$type` | $fallback | $note |');
    }
    out.writeln();
  }

  (String, String?, String) _details(
    ClassDeclaration? owner,
    FormalParameter param,
  ) {
    final name = param.name!.lexeme;
    final plain = param is DefaultFormalParameter ? param.parameter : param;
    final value = param is DefaultFormalParameter
        ? param.defaultValue?.toSource()
        : null;
    if (plain is SuperFormalParameter) {
      var parent = _classes[owner?.extendsClause?.superclass.name.lexeme];
      while (parent != null) {
        for (final ctor
            in parent.body.members.whereType<ConstructorDeclaration>()) {
          if (ctor.name != null) continue;
          for (final inherited in ctor.parameters.parameters) {
            if (inherited.name?.lexeme == name) {
              final (type, fallback, doc) = _details(parent, inherited);
              return (type, value ?? fallback, doc.split('  ').first);
            }
          }
        }
        parent = _classes[parent.extendsClause?.superclass.name.lexeme];
      }
    }
    // A named constructor may store a parameter under a different name.
    // For example, CCalendar.range stores value in the range field.
    var fieldName = name;
    if (param.parent?.parent case final ConstructorDeclaration ctor) {
      for (final init
          in ctor.initializers.whereType<ConstructorFieldInitializer>()) {
        if (init.expression.toSource() == name) {
          fieldName = init.fieldName.name;
        }
      }
    }
    final field = owner?.body.members
        .whereType<FieldDeclaration>()
        .where((f) => f.fields.variables.any((v) => v.name.lexeme == fieldName))
        .firstOrNull;
    final type = switch (plain) {
      SimpleFormalParameter() => plain.type,
      FieldFormalParameter() => plain.type ?? field?.fields.type,
      _ => field?.fields.type,
    };
    if (type == null) throw StateError('Cannot infer ${owner?.namePart}.$name');
    return (type.toSource(), value, _doc(field));
  }
}
