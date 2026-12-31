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

/// Finds padding, alignment and positions that would stay on the wrong side in
/// right-to-left languages.
class FixedSide extends AnalysisRule {
  new() : super(name: code.lowerCaseName, description: code.problemMessage);

  static const code = LintCode(
    'camber_fixed_side',
    'This stays on the same side in right-to-left languages.',
    correctionMessage: 'Use start and end instead of left and right.',
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this);
    registry
      ..addInstanceCreationExpression(this, visitor)
      ..addDotShorthandConstructorInvocation(this, visitor)
      ..addPrefixedIdentifier(this, visitor)
      ..addDotShorthandPropertyAccess(this, visitor);
  }
}

final _corner = RegExp(r'^(top|center|bottom)(Left|Right)$');

class _Visitor extends SimpleAstVisitor<void> {
  new(this.rule);

  final AnalysisRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final name = node.constructorName;
    final type = name.type.name.lexeme;
    final constructor = name.name?.name;
    if ((type == 'EdgeInsets' && constructor == 'only' ||
            type == 'Positioned' && constructor == null) &&
        _isOneSided(node.argumentList)) {
      rule.reportAtNode(name);
    }
  }

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) {
    if (node.constructorName.name == 'only' && _isOneSided(node.argumentList)) {
      rule.reportAtNode(node.constructorName);
    }
  }

  @override
  void visitPrefixedIdentifier(PrefixedIdentifier node) {
    final name = node.identifier.name;
    final fixed = switch (node.prefix.name) {
      'Alignment' => _corner.hasMatch(name),
      'TextAlign' => name == 'left' || name == 'right',
      _ => false,
    };
    if (fixed) rule.reportAtNode(node);
  }

  @override
  void visitDotShorthandPropertyAccess(DotShorthandPropertyAccess node) {
    final name = node.propertyName.name;
    final type = node.staticType?.element?.name;
    if (_corner.hasMatch(name) && type == 'AlignmentGeometry' ||
        type == 'TextAlign' && (name == 'left' || name == 'right')) {
      rule.reportAtNode(node.propertyName);
    }
  }
}

/// The same on both sides is fine.
bool _isOneSided(ArgumentList list) {
  final sides = {
    for (final argument in list.arguments)
      if (argument is NamedArgument)
        argument.name.lexeme: argument.argumentExpression.toSource(),
  };
  return sides['left'] != sides['right'];
}

/// Uses the variant with start and end.
class FollowReadingDirection extends ResolvedCorrectionProducer {
  new({required super.context});

  static const _kind = FixKind(
    'camber.fix.followReadingDirection',
    DartFixKindPriority.standard,
    'Use start and end',
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.acrossSingleFile;

  @override
  FixKind get fixKind => _kind;

  static String _side(String text) => text
      .replaceFirst('Left', 'Start')
      .replaceFirst('Right', 'End')
      .replaceFirst('left', 'start')
      .replaceFirst('right', 'end');

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final identifier = node.thisOrAncestorOfType<PrefixedIdentifier>();
    if (identifier != null &&
        const {'Alignment', 'TextAlign'}.contains(identifier.prefix.name)) {
      final type = identifier.prefix.name == 'Alignment'
          ? 'AlignmentDirectional'
          : 'TextAlign';
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(
          range.node(identifier),
          '$type.${_side(identifier.identifier.name)}',
        );
      });
      return;
    }
    final shorthand = node.thisOrAncestorOfType<DotShorthandPropertyAccess>();
    if (shorthand != null) {
      final name = shorthand.propertyName;
      await builder.addDartFileEdit(file, (builder) {
        builder.addSimpleReplacement(range.node(name), _side(name.name));
      });
      return;
    }
    // The type or constructor to replace, and with what.
    final (target, replacement, list) = switch (node.thisOrAncestorMatching(
      (node) =>
          node is InstanceCreationExpression ||
          node is DotShorthandConstructorInvocation,
    )) {
      InstanceCreationExpression(:final constructorName, :final argumentList) =>
        (
          range.token(constructorName.type.name),
          '${constructorName.type.name.lexeme}Directional',
          argumentList,
        ),
      DotShorthandConstructorInvocation(
        :final constructorName,
        :final argumentList,
      ) =>
        (range.node(constructorName), 'directional', argumentList),
      _ => (null, '', null),
    };
    if (target == null || list == null) return;
    await builder.addDartFileEdit(file, (builder) {
      builder.addSimpleReplacement(target, replacement);
      for (final argument in list.arguments) {
        if (argument is! NamedArgument) continue;
        final name = argument.name.lexeme;
        if (name == 'left' || name == 'right') {
          builder.addSimpleReplacement(range.token(argument.name), _side(name));
        }
      }
    });
  }
}
