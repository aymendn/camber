// Every control starts with its label and value, also when that is a bool.
// ignore_for_file: avoid_positional_boolean_parameters

import 'package:camber/camber.dart';
import 'package:camber_gallery/code_block.dart';
import 'package:camber_gallery/demo.dart';
import 'package:flutter/widgets.dart';

/// Something to change about a component. Its [label] is different from the
/// others in the same [Playground].
sealed class PlaygroundControl<T> {
  const new(
    this.label,
    this.initial, {
    this.param,
    this.argument,
    this._omit = _initial,
  });

  static const Object _initial = Object();

  final String label;
  final T initial;

  /// The parameter it sets, for the code. Null leaves it out.
  final String? param;

  /// Writes the whole argument, for what [param] can't express. Null leaves it
  /// out.
  final String? Function(T value)? argument;

  /// What the component does by itself, which isn't written. [initial] unless
  /// it says otherwise.
  final Object? _omit;

  String? _write(Object? value) {
    if (argument case final argument?) return argument(value as T);
    final omit = identical(_omit, _initial) ? initial : _omit;
    if (param == null || value == omit) return null;
    return '$param: ${_literal(value)}';
  }

  Widget _build(BuildContext context, T value, ValueChanged<T> onChanged);

  // Keeps the type together with the value.
  Widget _control(BuildContext context, PlaygroundValues values) =>
      _build(context, values(this), (value) => values.set(this, value));
}

String _literal(Object? value) => switch (value) {
  final Enum value => '.${value.name}',
  final double value => playgroundNumber(value),
  final CColor value => '.${_names[value]}',
  final String value => "'$value'",
  _ => '$value',
};

/// A number the way it is written in code: `.5`, `2` or `1.25`.
String playgroundNumber(double value) => value
    .toStringAsFixed(2)
    .replaceFirst(RegExp(r'\.?0+$'), '')
    .replaceFirst(RegExp(r'^0\.'), '.')
    .replaceFirst(RegExp(r'^-0\.'), '-.');

/// One of a few options, by name.
class PlaygroundChoice<T> extends PlaygroundControl<T> {
  const new(
    super.label,
    super.initial,
    this.options, {
    super.param,
    super.argument,
    super.omit,
  });

  final Map<String, T> options;

  @override
  Widget _build(BuildContext context, T value, ValueChanged<T> onChanged) {
    final length = options.keys.join().length;
    // The same type for every choice, as T may be nullable.
    final names = options.keys.toList();
    final name = names.firstWhere((name) => options[name] == value);
    void change(String name) => onChanged(options[name] as T);
    if (names.length <= 4 && length <= 24) {
      return _Labeled(
        label,
        child: CTabs<String>(
          expand: true,
          size: .sm,
          value: name,
          onChanged: change,
          tabs: [for (final name in names) CTab(name, value: name)],
        ),
      );
    }
    return CSelect<String>(
      label: label,
      presentation: .menu,
      value: name,
      onChanged: change,
      options: [for (final name in names) COption(name, value: name)],
    );
  }
}

/// The values of an enum to choose from.
PlaygroundChoice<T> playgroundEnum<T extends Enum>(
  String label,
  List<T> values,
  T initial, {
  String? param,
}) => PlaygroundChoice(label, initial, {
  for (final value in values) titleOf(value): value,
}, param: param);

/// On or off.
class PlaygroundToggle extends PlaygroundControl<bool> {
  const new(super.label, super.initial, {super.param, super.argument});

  /// Writes [on] while it is on, such as an icon.
  new on(String label, String on, {bool initial = false})
    : super(label, initial, argument: (value) => value ? on : null);

  @override
  Widget _build(
    BuildContext context,
    bool value,
    ValueChanged<bool> onChanged,
  ) => CSwitch(label: label, value: value, onChanged: onChanged);
}

/// A number from a range.
class PlaygroundSlider extends PlaygroundControl<double> {
  const new(
    super.label,
    super.initial, {
    required this.max,
    this.min = 0,
    this.divisions,
    super.param,
    super.argument,
    super.omit,
  });

  final double min;
  final double max;
  final int? divisions;

  @override
  Widget _build(
    BuildContext context,
    double value,
    ValueChanged<double> onChanged,
  ) => CSlider(
    label: label,
    value: value,
    min: min,
    max: max,
    divisions: divisions ?? (max - min <= 2 ? 20 : (max - min).round()),
    format: (value) =>
        max - min <= 2 ? value.toStringAsFixed(2) : playgroundNumber(value),
    onChanged: onChanged,
  );
}

final Map<CColor, String> _names = {
  CColor.accent: 'accent',
  CColor.neutral: 'neutral',
  CColor.success: 'success',
  CColor.warning: 'warning',
  CColor.danger: 'danger',
  CColor.violet: 'violet',
  CColor.pink: 'pink',
};

/// A color, or the one the component has by itself.
class PlaygroundColor extends PlaygroundControl<CColor?> {
  const new({CColor? initial, this.nullable = true})
    : super('Color', initial, param: 'color', omit: nullable ? null : initial);

  /// Whether the component picks a color without one.
  final bool nullable;

  @override
  Widget _build(
    BuildContext context,
    CColor? value,
    ValueChanged<CColor?> onChanged,
  ) => _Labeled(
    label,
    child: Wrap(
      children: [
        if (nullable)
          Swatch(
            name: 'Default',
            color: null,
            selected: value == null,
            onPressed: () => onChanged(null),
          ),
        for (final MapEntry(key: color, value: name) in _names.entries)
          Swatch(
            name: name,
            color: color.resolve(CTheme.of(context).colors),
            selected: value == color,
            onPressed: () => onChanged(color),
          ),
      ],
    ),
  );
}

/// A value without a control, which only the preview changes.
class PlaygroundState<T> extends PlaygroundControl<T> {
  const new(super.label, super.initial);

  @override
  Widget _build(BuildContext context, T value, ValueChanged<T> onChanged) =>
      const SizedBox.shrink();
}

/// What the controls are set to: `values(size)`.
class PlaygroundValues {
  new(this.controls, [this._onChanged]) {
    reset();
  }

  final List<PlaygroundControl<Object?>> controls;
  final VoidCallback? _onChanged;
  final _values = <String, Object?>{};

  T call<T>(PlaygroundControl<T> control) => _values[control.label] as T;

  void set<T>(PlaygroundControl<T> control, T value) {
    _values[control.label] = value;
    _onChanged?.call();
  }

  /// Whether a control isn't the way it was.
  bool get changed => controls.any(
    (control) =>
        control is! PlaygroundState &&
        _values[control.label] != control.initial,
  );

  void reset() {
    for (final control in controls) {
      _values[control.label] = control.initial;
    }
    _onChanged?.call();
  }

  /// The arguments of the controls that differ from the component's defaults.
  List<String> arguments([List<PlaygroundControl<Object?>>? of]) => [
    for (final control in of ?? controls)
      ?control._write(_values[control.label]),
  ];

  /// A call of [name], with the arguments of all controls, or [of] some.
  String write(
    String name,
    List<String> arguments, {
    List<PlaygroundControl<Object?>>? of,
  }) => writeCall(name, [...arguments, ...this.arguments(of)]);
}

/// Writes a call on one line if it fits, and formats it otherwise.
String writeCall(String name, List<String> arguments) {
  final line = '$name(${arguments.join(', ')})';
  if (line.length <= 60 && !line.contains('\n')) return line;
  final lines = [
    for (final argument in arguments) '  ${argument.replaceAll('\n', '\n  ')},',
  ];
  return '$name(\n${lines.join('\n')}\n)';
}

/// A component to try: live, with controls below it and its code.
class Playground extends StatefulWidget {
  const new({
    required this.controls,
    required this.builder,
    required this.code,
    this.maxWidth = 460,
    super.key,
  });

  final List<PlaygroundControl<Object?>> controls;
  final Widget Function(BuildContext context, PlaygroundValues values) builder;
  final String Function(PlaygroundValues values) code;

  /// How wide the component may get.
  final double maxWidth;

  @override
  State<Playground> createState() => PlaygroundWidgetState();
}

class PlaygroundWidgetState extends State<Playground> {
  late final values = PlaygroundValues(widget.controls, () {
    if (mounted) setState(() {});
  });
  int _resets = 0;

  void _reset() {
    // Starts the component over too, with what was typed or dragged.
    _resets++;
    values.reset();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final controls = [
      for (final control in widget.controls)
        if (control is! PlaygroundState) control,
    ];
    return CCard(
      clip: true,
      style: const .new(padding: EdgeInsets.zero),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 8, 8, 8),
            child: Row(
              children: [
                Expanded(child: Text('Try it', style: theme.text.sm.medium)),
                CButton('Reset', size: .sm, variant: .ghost, onPressed: _reset),
              ],
            ),
          ),
          ColoredBox(
            color: theme.colors.background,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 160),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 28,
                  horizontal: 16,
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxWidth: widget.maxWidth),
                    child: KeyedSubtree(
                      key: ValueKey(_resets),
                      child: Builder(
                        builder: (context) => widget.builder(context, values),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final columns = width < 480 ? 1 : (width < 780 ? 2 : 3);
                return Wrap(
                  spacing: 24,
                  runSpacing: 16,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    for (final control in controls)
                      SizedBox(
                        key: ValueKey(control.label),
                        width: (width - 24 * (columns - 1)) / columns - .01,
                        child: control._control(context, values),
                      ),
                  ],
                );
              },
            ),
          ),
          CodeBlock(widget.code(values), attached: true),
        ],
      ),
    );
  }
}

class _Labeled extends StatelessWidget {
  const new(this.label, {required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 6,
    children: [
      Text(label, style: CTheme.of(context).text.sm.medium),
      child,
    ],
  );
}

/// Writes a list argument with an element on each line.
String writeItems(List<String> items, {String name = 'items'}) {
  final lines = [
    for (final item in items) '  ${item.replaceAll('\n', '\n  ')},',
  ];
  return '$name: [\n${lines.join('\n')}\n]';
}

/// Writes the style argument with some properties.
String writeStyle(List<String> properties) =>
    'style: ${writeCall('const .new', properties)}';
