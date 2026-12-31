import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CRadioGroup] and the options in it.
@immutable
class CRadioGroupStyle extends CStyle<CRadioGroupStyle> {
  /// Creates a partial style.
  const new({this.circle, this.dot, this.label, this.gap});

  /// The circle. It is `selected` for the chosen option.
  final CPartStyle? circle;

  /// The dot of the chosen option. Readable on the circle by default.
  final CColor? dot;

  /// The font of the label of each option.
  final TextStyle? label;

  /// The space between options.
  final double? gap;

  @override
  CRadioGroupStyle merge(CRadioGroupStyle closer) => CRadioGroupStyle(
    circle: CPartStyle.merge(circle, closer.circle),
    dot: closer.dot ?? dot,
    label: label?.merge(closer.label) ?? closer.label,
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [circle, dot, label, gap];
}

/// Lets the user pick one of a few options, all of them visible.
///
/// ```dart
/// CRadioGroup(
///   value: plan,
///   onChanged: (value) => setState(() => plan = value),
///   options: const [
///     COption('Monthly', value: Plan.monthly),
///     COption('Yearly', value: Plan.yearly, description: 'Two months free'),
///   ],
/// )
/// ```
///
/// Arrow keys move between the options.
class CRadioGroup<T extends Object> extends StatelessWidget {
  /// Creates a group. All options are disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.options,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.color,
    this.axis = Axis.vertical,
    this.style,
    super.key,
  }) : _child = null;

  /// Creates a group with any layout. Put a [CRadio] for each option somewhere
  /// inside of [_child].
  const new custom({
    required Widget this._child,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.color,
    this.style,
    super.key,
  }) : options = const [],
       axis = Axis.vertical;

  final Widget? _child;

  /// The selected option, or null for none.
  final T? value;

  /// Called with the newly selected option.
  final ValueChanged<T>? onChanged;

  /// What to choose from.
  final List<COption<T>> options;

  /// Shown above the options.
  final String? label;

  /// Shown below the options, unless there is an [error].
  final String? description;

  /// What is wrong with the current choice.
  final String? error;

  /// Returns what is wrong with the choice, or null. See [CValidators].
  final FormFieldValidator<T>? validator;

  /// The circle of the chosen option. The accent by default.
  final CColor? color;

  /// Whether the options are below or next to each other. Next to each other,
  /// they go on in the next line when there is no more room.
  final Axis axis;

  /// Changes the look of this group only.
  final CRadioGroupStyle? style;

  @override
  Widget build(BuildContext context) => validated<T>(
    value: value,
    validator: validator,
    error: error,
    builder: _build,
  );

  CRadioGroupStyle _resolveStyle(CThemeValues theme, {required bool wrong}) {
    final color = wrong ? CColor.danger : this.color;
    return theme.style(
      CRadioGroupStyle(
        circle: .new(
          background: .field,
          border: .new(.from(theme.colors.controlBorder)),
          shadow: .field,
          radius: .full,
          size: const .square(24),
          selected: const .new(
            background: .accent,
            border: .none,
            shadow: .none,
          ),
          // The whole row fades already.
          disabled: const .new(opacity: 1),
        ),
        label: theme.text.base.medium,
        gap: 0,
      ),
      style,
      const [],
      color == null
          ? null
          : CRadioGroupStyle(
              circle: .new(
                border: wrong ? .new(color) : null,
                selected: .new(color: color, border: .none),
              ),
            ),
    );
  }

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final normalStyle = _resolveStyle(theme, wrong: false);
    final errorStyle = _resolveStyle(theme, wrong: true);
    final radios = [
      for (final option in options)
        CRadio<T>(
          key: ValueKey(option.value),
          value: option.value,
          leading: option.leading,
          label: option.label,
          description: option.description,
          enabled: option.enabled,
        ),
    ];
    final frame = Semantics(
      label: label,
      explicitChildNodes: true,
      child: CFieldFrame(
        enabled: onChanged != null,
        label: label,
        description: description,
        error: error,
        child:
            _child ??
            (axis == Axis.horizontal
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    heightFactor: 1,
                    child: Wrap(
                      spacing: 20,
                      runSpacing: normalStyle.gap!,
                      children: radios,
                    ),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: normalStyle.gap!,
                    children: radios,
                  )),
      ),
    );
    return RadioGroup<T>(
      groupValue: value,
      onChanged: (value) {
        if (value == null || onChanged == null) return;
        if (value != this.value) {
          CTheme.of(context).haptics.play(CHaptic.selection);
        }
        onChanged!(value);
      },
      child: CSpringBuilder(
        target: error == null ? 0 : 1,
        spring: CSpring.move,
        builder: (context, wrong, child) {
          final style = CRadioGroupStyle(
            circle: blendBoxes(
              normalStyle.circle!,
              errorStyle.circle!,
              wrong.clamp(0, 1),
              theme,
            ),
            dot: normalStyle.dot,
            label: normalStyle.label,
            gap: normalStyle.gap,
          );
          return _Group(
            enabled: onChanged != null,
            style: style,
            child: child!,
          );
        },
        child: frame,
      ),
    );
  }
}

class _Group extends InheritedWidget {
  const new({required this.enabled, required this.style, required super.child});

  final bool enabled;
  final CRadioGroupStyle style;

  static _Group? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_Group>();

  @override
  bool updateShouldNotify(_Group oldWidget) =>
      enabled != oldWidget.enabled || style != oldWidget.style;
}

/// One option in a [CRadioGroup.custom].
class CRadio<T extends Object> extends StatefulWidget {
  /// Creates an option.
  const new({
    required this.value,
    this.leading,
    this.label,
    this.description,
    this.enabled = true,
    this.focusNode,
    super.key,
  }) : _child = null;

  /// Creates an option with any widget as its label.
  const new custom({
    required Widget this._child,
    required this.value,
    this.enabled = true,
    this.focusNode,
    super.key,
  }) : leading = null,
       label = null,
       description = null;

  final Widget? _child;

  /// What this option stands for.
  final T value;

  /// An icon or avatar before the label.
  final Widget? leading;

  /// Shown next to the circle. Pressing it also selects the option.
  final String? label;

  /// Shown below the [label].
  final String? description;

  /// Whether this option can be selected.
  final bool enabled;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  @override
  State<CRadio<T>> createState() => _CRadioState<T>();
}

class _CRadioState<T extends Object> extends State<CRadio<T>> {
  FocusNode? _ownNode;

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    final group = _Group.of(context);
    if (registry == null || group == null) {
      throw FlutterError('CRadio<$T> needs a CRadioGroup<$T> above it.');
    }
    final style = group.style;
    final enabled = widget.enabled && group.enabled;
    final size = style.circle!.size!.shortestSide;

    return Opacity(
      // The group fades as a whole.
      opacity: widget.enabled || !group.enabled
          ? 1
          : CTheme.of(context).disabledOpacity,
      child: MergeSemantics(
        child: RawRadio<T>(
          value: widget.value,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: false,
          focusNode: widget.focusNode ?? (_ownNode ??= FocusNode()),
          autofocus: false,
          groupRegistry: registry,
          enabled: enabled,
          builder: (context, state) {
            double when(WidgetState value) =>
                state.states.contains(value) ? 1 : 0;
            return ControlRow(
              leading: widget.leading,
              label: widget.label,
              labelStyle: style.label,
              description: widget.description,
              control: _Springs(
                targets: (
                  hover: when(WidgetState.hovered),
                  press: state.downPosition == null ? 0 : 1,
                  focus: when(WidgetState.focused),
                  selected: state.value ?? false ? 1 : 0,
                ),
                builder: (context, progress) => Transform.scale(
                  scale: 1 - .08 * progress.press,
                  child: CSurface(
                    style: style.circle!,
                    state: progress.copyWith(states: state.states),
                    child: Opacity(
                      opacity: progress.selected.clamp(0, 1),
                      child: Transform.scale(
                        scale: 1.5 - .5 * progress.selected,
                        child: Builder(
                          builder: (context) => SizedBox.square(
                            dimension: size * .42,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color:
                                    (style.dot == CColor.auto
                                            ? null
                                            : style.dot)
                                        ?.of(context) ??
                                    IconTheme.of(context).color,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              child: widget._child,
            );
          },
        ),
      ),
    );
  }
}

/// Turns states into progress, like a [CPressable] does.
class _Springs extends StatelessWidget {
  const new({required this.targets, required this.builder});

  final ({double hover, double press, double focus, double selected}) targets;
  final Widget Function(BuildContext context, CPressState progress) builder;

  @override
  Widget build(BuildContext context) => CSpringBuilder(
    target: targets.hover,
    builder: (context, hover, _) => CSpringBuilder(
      target: targets.press,
      builder: (context, press, _) => CSpringBuilder(
        target: targets.focus,
        builder: (context, focus, _) => CSpringBuilder(
          target: targets.selected,
          builder: (context, selected, _) => builder(
            context,
            CPressState(
              hover: hover,
              press: press,
              focus: focus,
              selected: selected,
            ),
          ),
        ),
      ),
    ),
  );
}
