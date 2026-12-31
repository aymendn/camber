import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analysis_server_plugin/edit/dart/dart_fix_kind_priority.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:analyzer_plugin/utilities/range_factory.dart';

/// Explains how to use a Flutter color where Camber wants a `CColor`.
class RawColor extends AnalysisRule {
  new() : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'camber_raw_color',
    'Camber takes a CColor here, not a Flutter color.',
    correctionMessage:
        'Use a name such as .red or .accent, or wrap the color in '
        'CColor.from().',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) => registry.addArgumentList(this, _Visitor(this));
}

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AnalysisRule rule;

  @override
  void visitArgumentList(ArgumentList node) {
    for (final argument in node.arguments) {
      final value = argument.argumentExpression;
      if (_isNamed(argument.correspondingParameter?.type, 'CColor') &&
          _isFlutterColor(value.staticType)) {
        rule.reportAtNode(value);
      }
    }
  }
}

bool _isNamed(DartType? type, String name) =>
    type is InterfaceType && type.element.name == name;

bool _isFlutterColor(DartType? type) =>
    type is InterfaceType &&
    [type, ...type.allSupertypes].any(
      (type) =>
          type.element.name == 'Color' &&
          type.element.library.uri.toString() == 'dart:ui',
    );

/// Turns `Colors.red` into `.red`, and other colors into `.from(color)`.
class WrapColor extends ResolvedCorrectionProducer {
  new({required super.context});

  static const _kind = FixKind(
    'camber.fix.wrapColor',
    DartFixKindPriority.standard,
    'Use a CColor',
  );

  static const _names = {
    'transparent', 'black', 'white', 'red', 'orange', 'amber', 'yellow', //
    'green', 'teal', 'blue', 'indigo', 'pink',
  };

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossSingleFile;

  @override
  FixKind get fixKind => _kind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final color = node;
    if (color is! Expression) return;
    final replacement = switch (color) {
      PrefixedIdentifier(
        prefix: SimpleIdentifier(name: 'Colors'),
        :final identifier,
      )
          when _names.contains(identifier.name) =>
        '.${identifier.name}',
      _ => '.from(${utils.getNodeText(color)})',
    };
    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(range.node(color), replacement);
    });
  }
}
