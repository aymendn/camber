import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CCheckbox].
@immutable
class CCheckboxStyle extends CStyle<CCheckboxStyle> {
  /// Creates a partial style.
  const new({this.box, this.check, this.label});

  /// The box. It is `selected` while checked.
  final CPartStyle? box;

  /// The check mark. Readable on the box by default.
  final CColor? check;

  /// The font of the label.
  final TextStyle? label;

  @override
  CCheckboxStyle merge(CCheckboxStyle closer) => CCheckboxStyle(
    box: CPartStyle.merge(box, closer.box),
    check: closer.check ?? check,
    label: label?.merge(closer.label) ?? closer.label,
  );

  @override
  List<Object?> get props => [box, check, label];
}

/// Selects any number of options, or confirms something.
///
/// ```dart
/// CCheckbox(
///   label: 'I agree',
///   value: agreed,
///   onChanged: (value) => setState(() => agreed = value),
/// )
/// ```
class CCheckbox extends StatelessWidget {
  /// Creates a checkbox. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.color,
    this.controlLast = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _child = null,
       _leading = null,
       _wrong = false,
       _faded = true;

  /// Creates a checkbox with any widget as its label.
  const new custom({
    required Widget this._child,
    required this.value,
    required this.onChanged,
    this.error,
    this.validator,
    this.color,
    this.controlLast = false,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : label = null,
       description = null,
       _leading = null,
       _wrong = false,
       _faded = true;

  /// One of a group, which says itself what is wrong and that it is disabled.
  const new _grouped({
    required this.value,
    required this.onChanged,
    required String this.label,
    required this.description,
    required this.color,
    required this.controlLast,
    required this.style,
    required this._leading,
    required this._wrong,
    required this._faded,
    super.key,
  }) : _child = null,
       error = null,
       validator = null,
       semanticLabel = null,
       focusNode = null,
       autofocus = false;

  final Widget? _child;
  final Widget? _leading;
  final bool _wrong;
  final bool _faded;

  /// Whether the box is checked. Null means partly checked.
  final bool? value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  /// Shown next to the box. Pressing it also toggles the box.
  final String? label;

  /// Shown below the [label].
  final String? description;

  /// What is wrong. Also highlights the box.
  final String? error;

  /// Returns what is wrong with the value, or null. See [CValidators].
  final FormFieldValidator<bool>? validator;

  /// The box while checked. The accent by default.
  final CColor? color;

  /// Whether the box comes after the label, at the end of the line.
  final bool controlLast;

  /// Read by screen readers. Give one if there is no [label].
  final String? semanticLabel;

  /// Changes the look of this checkbox only.
  final CCheckboxStyle? style;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) => validated<bool>(
    value: value,
    validator: validator,
    error: error,
    builder: _build,
  );

  CCheckboxStyle _resolveStyle(CThemeValues theme, {required bool wrong}) {
    final color = wrong ? CColor.danger : this.color;
    final resolved = theme.style(
      CCheckboxStyle(
        box: .new(
          background: .field,
          border: .new(.from(theme.colors.controlBorder)),
          shadow: .field,
          radius: .sm,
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
      ),
      style,
      const [],
      color == null
          ? null
          : CCheckboxStyle(
              box: .new(
                border: wrong ? .new(color) : null,
                selected: .new(color: color, border: .none),
              ),
            ),
    );
    if (!wrong) return resolved;
    // An error has to be seen, whatever the box looks like.
    return resolved.merge(
      const CCheckboxStyle(box: .new(border: .new(.danger))),
    );
  }

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final normalStyle = _resolveStyle(theme, wrong: false);
    final errorStyle = _resolveStyle(theme, wrong: true);
    final normalBox = normalStyle.box!;
    final errorBox = errorStyle.box!;
    final onChanged = this.onChanged;

    return ErrorBelow(
      error: error,
      child: Opacity(
        opacity: onChanged == null && _faded ? theme.disabledOpacity : 1,
        child: CPressable(
          haptic: CHaptic.selection,
          onPressed: onChanged == null
              ? null
              : () => onChanged(!(value ?? false)),
          button: false,
          selected: value ?? true,
          pressedScale: 1,
          semanticLabel: semanticLabel,
          focusNode: focusNode,
          autofocus: autofocus,
          builder: (context, state) => Semantics(
            checked: value ?? false,
            mixed: value == null,
            child: ControlRow(
              leading: _leading,
              label: label,
              labelStyle: normalStyle.label,
              controlLast: controlLast,
              description: description,
              control: Transform.scale(
                scale: 1 - .08 * state.press,
                child: CSpringBuilder(
                  target: error == null && !_wrong ? 0 : 1,
                  spring: CSpring.move,
                  builder: (context, wrong, child) {
                    final box = blendBoxes(
                      normalBox,
                      errorBox,
                      wrong.clamp(0, 1),
                      theme,
                    );
                    return CSurface(style: box, state: state, child: child);
                  },
                  child: Transform.scale(
                    scale: .7 + .3 * state.selected,
                    child: GlyphIcon(
                      value == null ? Glyph.minus : Glyph.check,
                      size: (normalBox.size?.shortestSide ?? 24) * .67,
                      color:
                          (normalStyle.check == CColor.auto
                                  ? null
                                  : normalStyle.check)
                              ?.of(context),
                      progress: state.selected,
                    ),
                  ),
                ),
              ),
              child: _child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The look of a [CCheckboxGroup].
@immutable
class CCheckboxGroupStyle extends CStyle<CCheckboxGroupStyle> {
  /// Creates a partial style.
  const new({this.checkbox, this.gap});

  /// Each checkbox.
  final CCheckboxStyle? checkbox;

  /// The space between options.
  final double? gap;

  @override
  CCheckboxGroupStyle merge(CCheckboxGroupStyle closer) => CCheckboxGroupStyle(
    checkbox: mergeStyle(checkbox, closer.checkbox),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [checkbox, gap];
}

/// Lets the user pick any number of options, all of them visible.
///
/// ```dart
/// CCheckboxGroup(
///   label: 'Notify me about',
///   value: topics,
///   onChanged: (value) => setState(() => topics = value),
///   options: const [
///     COption('Comments', value: Topic.comments),
///     COption('Mentions', value: Topic.mentions),
///   ],
/// )
/// ```
class CCheckboxGroup<T extends Object> extends StatelessWidget {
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
    this.controlLast = false,
    this.style,
    super.key,
  });

  /// The options that are checked.
  final Set<T> value;

  /// Called with all options that are checked now.
  final ValueChanged<Set<T>>? onChanged;

  /// What to choose from.
  final List<COption<T>> options;

  /// Shown above the options.
  final String? label;

  /// Shown below the options, unless there is an [error].
  final String? description;

  /// What is wrong with the current choice.
  final String? error;

  /// Returns what is wrong with the choice, or null. See [CValidators].
  final FormFieldValidator<Set<T>>? validator;

  /// The boxes while checked. The accent by default.
  final CColor? color;

  /// Whether the options are below or next to each other. Next to each other,
  /// they go on in the next line when there is no more room.
  final Axis axis;

  /// Whether each box comes after its label, at the end of the line. Only for
  /// options below each other.
  final bool controlLast;

  /// Changes the look of this group only.
  final CCheckboxGroupStyle? style;

  void _toggle(T option) {
    final next = {...value};
    if (!next.remove(option)) next.add(option);
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) => validated<Set<T>>(
    value: value,
    validator: validator,
    error: error,
    builder: _build,
  );

  Widget _build(BuildContext context, String? error) {
    final style = CTheme.of(context)
        .style(const CCheckboxGroupStyle(gap: 0), this.style);
    final enabled = onChanged != null;
    final row = axis == Axis.horizontal;
    final boxes = [
      for (final option in options)
        CCheckbox._grouped(
          key: ValueKey(option.value),
          value: value.contains(option.value),
          onChanged: enabled && option.enabled
              ? (_) => _toggle(option.value)
              : null,
          leading: option.leading,
          label: option.label,
          description: option.description,
          color: color,
          controlLast: controlLast && !row,
          style: style.checkbox,
          wrong: error != null,
          // A disabled group fades as a whole.
          faded: enabled,
        ),
    ];
    return Semantics(
      label: label,
      container: true,
      explicitChildNodes: true,
      child: CFieldFrame(
        enabled: enabled,
        label: label,
        description: description,
        error: error,
        child: row
            ? Align(
                alignment: AlignmentDirectional.centerStart,
                heightFactor: 1,
                child: Wrap(
                  spacing: 20,
                  runSpacing: style.gap!,
                  children: boxes,
                ),
              )
            : Column(
                crossAxisAlignment: controlLast
                    ? CrossAxisAlignment.stretch
                    : CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                spacing: style.gap!,
                children: boxes,
              ),
      ),
    );
  }
}
