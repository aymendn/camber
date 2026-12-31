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

/// Finds a `color` that has no effect, because the `style` next to it sets the
/// background.
class ColorTwice extends AnalysisRule {
  new() : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'camber_color_twice',
    "The background in 'style' replaces this color.",
    correctionMessage:
        "Keep 'color' for a meaning such as .danger, or 'style' for an exact "
        'background.',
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
    final color = _named(node, 'color');
    final style = _named(node, 'style')?.argumentExpression;
    if (color == null || style == null || !_isCamber(color)) return;
    final parts = switch (style) {
      InstanceCreationExpression(:final argumentList) => argumentList,
      DotShorthandConstructorInvocation(:final argumentList) => argumentList,
      _ => null,
    };
    if (parts != null && _named(parts, 'background') != null) {
      rule.reportAtNode(color);
    }
  }
}

NamedArgument? _named(ArgumentList list, String name) => list.arguments
    .whereType<NamedArgument>()
    .where((argument) => argument.name.lexeme == name)
    .firstOrNull;

bool _isCamber(NamedArgument argument) =>
    argument.correspondingParameter?.type.element?.name == 'CColor';

/// Removes the color that has no effect.
class RemoveColor extends ResolvedCorrectionProducer {
  new({required super.context});

  static const _kind = FixKind(
    'camber.fix.removeColor',
    DartFixKindPriority.standard,
    "Remove 'color'",
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossSingleFile;

  @override
  FixKind get fixKind => _kind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final color = node.thisOrAncestorOfType<NamedArgument>();
    final list = color?.parent;
    if (color == null || list is! ArgumentList) return;
    await builder.addDartFileEdit(file, (builder) {
      builder.addDeletion(range.nodeInList(list.arguments, color));
    });
  }
}
