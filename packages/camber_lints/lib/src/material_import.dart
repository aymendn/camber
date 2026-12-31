import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

const _camber = 'package:camber/camber.dart';
const _libraries = {
  'package:flutter/material.dart',
  'package:flutter/cupertino.dart',
};

/// Finds files that import all of Material next to Camber, which is how a
/// Material widget slips into a page.
class MaterialImport extends AnalysisRule {
  new() : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'camber_material_import',
    'Camber needs only the widgets library.',
    correctionMessage:
        "Import 'package:flutter/widgets.dart', or say what you need with "
        "'show'.",
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addCompilationUnit(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AnalysisRule rule;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    final imports = node.directives.whereType<ImportDirective>().toList();
    if (!imports.any((import) => import.uri.stringValue == _camber)) return;
    for (final import in imports) {
      if (_libraries.contains(import.uri.stringValue) &&
          !import.combinators.any((part) => part is ShowCombinator)) {
        rule.reportAtNode(import.uri);
      }
    }
  }
}

/// Imports the widgets library instead.
class ImportWidgets extends ResolvedCorrectionProducer {
  new({required super.context});

  static const _kind = FixKind(
    'camber.fix.importWidgets',
    DartFixKindPriority.standard,
    "Import 'package:flutter/widgets.dart'",
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _kind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final import = node.thisOrAncestorOfType<ImportDirective>();
    if (import == null) return;
    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(
        range.node(import.uri),
        "'package:flutter/widgets.dart'",
      );
    });
  }
}
