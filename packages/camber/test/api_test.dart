import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The naming law of the package. One idea has one name everywhere, so knowing
/// one component is knowing them all.
void main() {
  final sources = [
    for (final file in Directory('lib').listSync(recursive: true))
      if (file is File && file.path.endsWith('.dart'))
        (path: file.path, code: file.readAsStringSync()),
  ];
  final code = sources.map((source) => source.code).join('\n');
  final classes = {
    for (final match in RegExp(
      '^(?:abstract |final |sealed |base |interface )*'
      r'(?:class|enum|typedef|extension type) (?:const )?(\w+)',
      multiLine: true,
    ).allMatches(code))
      match[1]!,
  };

  /// The names and types of the fields of every public class.
  final fields = <({String path, String owner, String type, String name})>[];
  for (final (:path, :code) in sources) {
    var owner = '';
    for (final line in code.split('\n')) {
      final type = RegExp(r'^[a-z ]*(?:class|enum) (\w+)').firstMatch(line);
      if (type != null) owner = type[1]!;
      final field = RegExp(r'^  final (.+?) (\w+);$').firstMatch(line);
      if (field == null || owner.startsWith('_') || !owner.startsWith('C')) {
        continue;
      }
      fields.add((path: path, owner: owner, type: field[1]!, name: field[2]!));
    }
  }

  test('finds the public API', () {
    expect(classes, containsAll(['CButton', 'CButtonStyle', 'CTime']));
    expect(
      classes,
      containsAll([
        'CSidebarGroup',
        'CResizablePanel',
        'CResizablePanelsController',
        'CRefreshController',
        'CRefreshVariant',
        'CRefreshPhase',
        'CSpinnerVariant',
        'CSkeletonEffect',
      ]),
    );
    expect(fields.length, greaterThan(400));
  });

  test('controllers, variants and effects use their component types', () {
    final types = {
      for (final field in fields) '${field.owner}.${field.name}': field.type,
    };
    const expected = {
      'CRefresh.controller': 'CRefreshController?',
      'CResizablePanels.controller': 'CResizablePanelsController?',
      'CRefresh.variant': 'CRefreshVariant?',
      'CRefreshStyle.variant': 'CRefreshVariant?',
      'CSpinner.variant': 'CSpinnerVariant?',
      'CSpinnerStyle.variant': 'CSpinnerVariant?',
      'CSkeletonStyle.effect': 'CSkeletonEffect?',
      'CSidebar.onCollapsedChanged': 'ValueChanged<bool>?',
      'CSidebar.onWidthChanged': 'ValueChanged<double>?',
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(types[key], value, reason: key);
    }
  });

  test('one idea has one name', () {
    const instead = {
      'onCollapse': 'onCollapsedChanged',
      'onWidthChange': 'onWidthChanged',
      'isCollapsed': 'collapsed',
      'isResizable': 'resizable',
      'onTap': 'onPressed',
      'onClick': 'onPressed',
      'onPress': 'onPressed',
      'onChange': 'onChanged',
      'onSelect': 'onSelected',
      'onClear': 'onCleared',
      'onRemove': 'onRemoved',
      'hint': 'placeholder',
      'hintText': 'placeholder',
      'helper': 'description',
      'subtitle': 'description',
      'errorText': 'error',
      'prefix': 'leading',
      'suffix': 'trailing',
      'start': 'leading',
      'end': 'trailing',
      'text': 'label',
      'disabled': 'enabled',
      'isEnabled': 'enabled',
      'tooltip': 'label',
      'tone': 'color',
      'borderRadius': 'radius',
      'elevation': 'shadow',
    };
    // Where the word means something else.
    const fine = {
      // The two sides of a row, each with its own list of actions.
      'CSwipeActions.start',
      'CSwipeActions.end',
      // Text styles.
      'CThemeValues.text',
    };
    expect([
      for (final field in fields)
        if (instead[field.name] case final name?
            when !field.owner.endsWith('Style') &&
                !fine.contains('${field.owner}.${field.name}'))
          '${field.owner}.${field.name} should be `$name` (${field.path})',
    ], isEmpty);
  });

  test('the same name always has the same type', () {
    const types = {
      'color': {'CColor', 'CColor?'},
      'size': {'CSize', 'CSize?', 'CTitleSize'},
      'enabled': {'bool'},
      'error': {'String?'},
      'description': {'String?'},
      'placeholder': {'String?'},
      'leading': {'Widget?'},
      'trailing': {'Widget?'},
      'semanticLabel': {'String?'},
      'axis': {'Axis'},
      'side': {'CSide'},
      'collapsed': {'bool'},
      'collapsible': {'bool'},
      'expandable': {'bool'},
      'fixed': {'bool'},
      'initiallyCollapsed': {'bool'},
      'resizable': {'bool'},
      'collapsedWidth': {'double?'},
      'initialSize': {'double?'},
      'collapsedSize': {'double'},
      'minSize': {'double'},
      'maxSize': {'double'},
      'collapsedHeader': {'Widget?'},
      'collapsedFooter': {'Widget?'},
      'onCollapsedChanged': {'ValueChanged<bool>?'},
      'onWidthChanged': {'ValueChanged<double>?'},
      'indicatorBuilder': {'CRefreshIndicatorBuilder?'},
      'onRefresh': {'Future<void> Function()', 'Future<void> Function()?'},
    };
    expect([
      for (final field in fields)
        if (types[field.name] case final allowed?
            when !field.owner.endsWith('Style') &&
                !allowed.contains(field.type))
          '${field.owner}.${field.name} is a ${field.type} (${field.path})',
    ], isEmpty);
  });

  test('CFoo takes a CFooStyle', () {
    for (final owner in [
      'CSidebar',
      'CResizablePanels',
      'CRefresh',
      'CSpinner',
      'CSkeleton',
      'CLoadingOverlay',
      'CProgress',
    ]) {
      expect(
        fields
            .where((f) => f.owner == owner && f.name == 'style')
            .map((f) => f.type),
        ['${owner}Style?'],
        reason: owner,
      );
    }
    final wrong = <String>[];
    for (final field in fields) {
      if (field.name != 'style' || !field.type.startsWith('C')) continue;
      final style = field.type.replaceFirst('?', '');
      if (!classes.contains(style)) wrong.add('$style does not exist');
      // Several widgets can share one, such as `CDateField` and its range.
      if (style != '${field.owner}Style' &&
          classes.contains('${field.owner}Style')) {
        wrong.add('${field.owner}.style is a $style');
      }
    }
    expect(wrong, isEmpty);
    expect([
      for (final name in classes)
        if (RegExp(r'^C\w+Style$').hasMatch(name) &&
            !{
              'CPartStyle',
              'CStateStyle',
              'CStyle',
              // Shared by everything that looks like a field.
              'CFieldStyle',
            }.contains(name) &&
            !classes.contains(name.replaceFirst(RegExp(r'Style$'), '')))
          name,
    ], isEmpty);
  });

  test('nothing is fixed to the left or right', () {
    final fixed = RegExp(
      r'BorderRadius\.horizontal\(|Alignment\.(center|top|bottom)(Left|Right)\b|'
      r'TextAlign\.(left|right)\b|EdgeInsets\.only\((left(?!.*right)|right(?!.*left)):',
    );
    expect([
      for (final (:path, :code) in sources)
        for (final (i, line) in code.split('\n').indexed)
          if (fixed.hasMatch(line) &&
              !line.trimLeft().startsWith('//') &&
              !line.contains('Alignment.topLeft,')) // The corner of a layer.
            '$path:${i + 1}: ${line.trim()}',
    ], isEmpty);
  });
}
