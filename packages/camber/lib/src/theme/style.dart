import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A partial look for one kind of component, such as `CButtonStyle`.
///
/// Every field of a style is nullable, and null means "no opinion", so styles
/// can be layered with [merge]. Extend it to make your own components themeable
/// the same way.
@immutable
abstract class CStyle<S extends CStyle<S>> {
  /// Allows subclasses to be const.
  const new();

  /// This style with every non-null field of [other] on top.
  S merge(S? other);

  /// All fields, used for equality.
  @protected
  List<Object?> get props;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CStyle<S> &&
          other.runtimeType == runtimeType &&
          listEquals(other.props, props);

  @override
  int get hashCode => Object.hash(runtimeType, Object.hashAll(props));
}

/// The colors of one surface at rest and under the pointer.
///
/// Style colors accept a [WidgetStateColor], which this turns into the plain
/// colors to blend between. Components blend by how far an interaction has
/// progressed, and never tween from one theme's color to another's, so a theme
/// change is always exact and immediate.
@immutable
class CStateColors {
  /// Resolves [color] for [states].
  ///
  /// A plain [color] uses [highlight] for hover and press.
  factory resolve(
    Color? color,
    Set<WidgetState> states, {
    Color? Function(Color rest)? highlight,
  }) {
    final base = states.difference(const {
      WidgetState.hovered,
      WidgetState.pressed,
    });
    Color at(Set<WidgetState> states) =>
        WidgetStateProperty.resolveAs<Color?>(color, states) ??
        const Color(0x00000000);

    final rest = at(base);
    if (color is WidgetStateProperty<Color?>) {
      return CStateColors._(
        rest,
        at({...base, WidgetState.hovered}),
        at({...base, WidgetState.pressed}),
      );
    }
    final active = highlight?.call(rest) ?? rest;
    return CStateColors._(rest, active, active);
  }

  const new _(this.rest, this.hovered, this.pressed);

  /// The color without interaction.
  final Color rest;

  /// The color while hovered.
  final Color hovered;

  /// The color while pressed.
  final Color pressed;

  /// The color while [hover] and [press] are in progress, each from 0 to 1.
  Color at({double hover = 0, double press = 0}) => Color.lerp(
    Color.lerp(rest, hovered, hover.clamp(0, 1)),
    pressed,
    press.clamp(0, 1),
  )!;
}
