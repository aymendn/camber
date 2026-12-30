import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CRadio].
@immutable
class CRadioStyle extends CStyle<CRadioStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.activeBackground,
    this.dotColor,
    this.border,
    this.size,
    this.shadows,
  });

  /// The circle while not selected.
  final Color? background;

  /// The circle while selected.
  final Color? activeBackground;

  /// The dot while selected.
  final Color? dotColor;

  /// The outline while not selected.
  final BorderSide? border;

  /// The width and height.
  final double? size;

  /// The elevation while not selected.
  final List<BoxShadow>? shadows;

  @override
  CRadioStyle merge(CRadioStyle? other) => other == null
      ? this
      : CRadioStyle(
          background: other.background ?? background,
          activeBackground: other.activeBackground ?? activeBackground,
          dotColor: other.dotColor ?? dotColor,
          border: other.border ?? border,
          size: other.size ?? size,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    activeBackground,
    dotColor,
    border,
    size,
    ...?shadows,
  ];
}

/// Lets the user pick one of several [CRadio] options.
///
/// The options can be laid out in any way inside [child]. Arrow keys move
/// between them.
class CRadioGroup<T> extends StatelessWidget {
  /// Creates a group. All options are disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.child,
    super.key,
  });

  /// The selected option.
  final T? value;

  /// Called with the newly selected option.
  final ValueChanged<T>? onChanged;

  /// Contains the options.
  final Widget child;

  @override
  Widget build(BuildContext context) => RadioGroup<T>(
    groupValue: value,
    onChanged: (value) {
      if (value != null) onChanged?.call(value);
    },
    child: _GroupEnabled(enabled: onChanged != null, child: child),
  );
}

class _GroupEnabled extends InheritedWidget {
  const new({required this.enabled, required super.child});

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_GroupEnabled>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(_GroupEnabled oldWidget) =>
      enabled != oldWidget.enabled;
}

/// One option in a [CRadioGroup].
class CRadio<T> extends StatefulWidget {
  /// Creates an option.
  const new({
    required this.value,
    this.label,
    this.description,
    this.enabled = true,
    this.style,
    this.focusNode,
    super.key,
  });

  /// What this option stands for.
  final T value;

  /// Shown next to the circle. Pressing it also selects the option.
  final Widget? label;

  /// Shown below the [label].
  final Widget? description;

  /// Whether this option can be selected.
  final bool enabled;

  /// Changes the look of this option only.
  final CRadioStyle? style;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  @override
  State<CRadio<T>> createState() => _CRadioState<T>();
}

class _CRadioState<T> extends State<CRadio<T>> {
  FocusNode? _ownNode;

  @override
  void dispose() {
    _ownNode?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(CColor.accent);
    final style = theme.resolveStyle(
      CRadioStyle(
        background: theme.colors.field,
        activeBackground: tone.solid,
        dotColor: tone.foreground,
        border: BorderSide(color: theme.colors.controlBorder),
        size: 24,
        shadows: theme.shadows.field,
      ),
      style: widget.style,
    );
    final registry = RadioGroup.maybeOf<T>(context);
    assert(registry != null, 'CRadio<$T> needs a CRadioGroup<$T> above it.');
    final enabled = widget.enabled && _GroupEnabled.of(context);

    return Opacity(
      opacity: enabled ? 1 : theme.disabledOpacity,
      child: MergeSemantics(
        child: RawRadio<T>(
          value: widget.value,
          mouseCursor: WidgetStateMouseCursor.clickable,
          toggleable: false,
          focusNode: widget.focusNode ?? (_ownNode ??= FocusNode()),
          autofocus: false,
          groupRegistry: registry,
          enabled: enabled,
          builder: (context, state) => ControlRow(
            label: widget.label,
            description: widget.description,
            control: SpringBuilder(
              target: state.downPosition == null ? 0 : 1,
              builder: (context, press, child) =>
                  Transform.scale(scale: 1 - .08 * press, child: child),
              child: SpringBuilder(
                target: state.states.contains(WidgetState.focused) ? 1 : 0,
                builder: (context, focus, child) => FocusRing(
                  visible: focus,
                  radius: style.size! / 2,
                  child: child!,
                ),
                child: _Circle(selected: state.value ?? false, style: style),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Circle extends StatelessWidget {
  const new({required this.selected, required this.style});

  final bool selected;
  final CRadioStyle style;

  @override
  Widget build(BuildContext context) => SpringBuilder(
    target: selected ? 1 : 0,
    builder: (context, progress, _) {
      final t = progress.clamp(0.0, 1.0);
      return SizedBox.square(
        dimension: style.size,
        child: DecoratedBox(
          decoration: boxShape(
            radius: style.size! / 2,
            color: Color.lerp(style.background, style.activeBackground, t),
            border: t < .5 ? style.border : null,
            shadows: t < 1 ? style.shadows : null,
          ),
          child: Center(
            child: Opacity(
              opacity: t,
              child: Transform.scale(
                scale: 1.5 - .5 * progress,
                child: SizedBox.square(
                  dimension: style.size! * .42,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: style.dotColor,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
