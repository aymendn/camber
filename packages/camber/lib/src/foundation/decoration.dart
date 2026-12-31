import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/shadows.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// How round corners are: a step of the theme's scale, or a fixed size.
///
/// ```dart
/// CRadius.full        // a capsule
/// CRadius.md          // follows CThemeData.radius
/// CRadius.all(10)     // always 10
/// CRadius.only(topStart: 10, topEnd: 10)
/// ```
@immutable
sealed class CRadius {
  /// The same size on all corners, in logical pixels.
  const factory all(double radius) = _All;

  /// A size for each corner, in logical pixels.
  const factory only({
    double topStart,
    double topEnd,
    double bottomStart,
    double bottomEnd,
  }) = _Only;

  /// A part of the theme's radius. 1 is the radius of a button.
  const factory scaled(double factor) = _Scaled;

  const new _();

  /// Sharp corners.
  static const CRadius none = _All(0);

  /// Small details. 4 by default.
  static const CRadius xs = _Scaled(1 / 6);

  /// Checkboxes and other small controls. 8 by default.
  static const CRadius sm = _Scaled(1 / 3);

  /// Text fields. 14 by default.
  static const CRadius md = _Scaled(7 / 12);

  /// Buttons, cards and dialogs. 24 by default, or `CThemeData.radius`.
  static const CRadius lg = _Scaled(1);

  /// Large buttons and sheets. 32 by default.
  static const CRadius xl = _Scaled(4 / 3);

  /// Fully round.
  static const CRadius full = _All(9999);

  /// The corners at [context].
  BorderRadius of(BuildContext context) =>
      resolve(CTheme.of(context).radius, Directionality.maybeOf(context));

  /// The corners in a theme with this [radius].
  BorderRadius resolve(double radius, [TextDirection? direction]);
}

class _All extends CRadius {
  const new(this.radius) : super._();

  final double radius;

  @override
  BorderRadius resolve(double radius, [TextDirection? direction]) =>
      BorderRadius.circular(this.radius);

  @override
  bool operator ==(Object other) => other is _All && other.radius == radius;

  @override
  int get hashCode => radius.hashCode;

  @override
  String toString() => 'CRadius.all($radius)';
}

class _Scaled extends CRadius {
  const new(this.factor) : super._();

  final double factor;

  @override
  BorderRadius resolve(double radius, [TextDirection? direction]) =>
      BorderRadius.circular(radius * factor);

  @override
  bool operator ==(Object other) => other is _Scaled && other.factor == factor;

  @override
  int get hashCode => factor.hashCode;

  @override
  String toString() => 'CRadius.scaled($factor)';
}

class _Only extends CRadius {
  const new({
    this.topStart = 0,
    this.topEnd = 0,
    this.bottomStart = 0,
    this.bottomEnd = 0,
  }) : super._();

  final double topStart;
  final double topEnd;
  final double bottomStart;
  final double bottomEnd;

  @override
  BorderRadius resolve(double radius, [TextDirection? direction]) =>
      BorderRadiusDirectional.only(
        topStart: Radius.circular(topStart),
        topEnd: Radius.circular(topEnd),
        bottomStart: Radius.circular(bottomStart),
        bottomEnd: Radius.circular(bottomEnd),
      ).resolve(direction ?? TextDirection.ltr);

  @override
  bool operator ==(Object other) =>
      other is _Only &&
      other.topStart == topStart &&
      other.topEnd == topEnd &&
      other.bottomStart == bottomStart &&
      other.bottomEnd == bottomEnd;

  @override
  int get hashCode => Object.hash(topStart, topEnd, bottomStart, bottomEnd);
}

/// The outline of a box.
///
/// ```dart
/// CBorder(.accent, width: 2)
/// ```
@immutable
class CBorder {
  /// Creates an outline, drawn inside of the box.
  const new(this.color, {this.width = 1});

  /// No outline.
  static const none = CBorder(CColor.transparent, width: 0);

  /// The color of the line.
  final CColor color;

  /// How thick it is, in logical pixels.
  final double width;

  /// The Flutter border in a theme with these [colors].
  BorderSide resolve(CColors colors) => width == 0
      ? BorderSide.none
      : BorderSide(color: color.resolve(colors), width: width);

  @override
  bool operator ==(Object other) =>
      other is CBorder && other.color == color && other.width == width;

  @override
  int get hashCode => Object.hash(color, width);
}

/// How far a box is lifted off the page.
///
/// ```dart
/// CShadow.overlay                          // follows the theme
/// CShadow([BoxShadow(blurRadius: 12)])     // your own
/// ```
@immutable
class CShadow {
  /// Any shadows.
  const new(List<BoxShadow> this._shadows) : _level = null;

  const new _level(_Level this._level) : _shadows = null;

  /// Flat.
  static const none = CShadow([]);

  /// As high as a card.
  static const surface = CShadow._level(_Level.surface);

  /// As high as a text field.
  static const field = CShadow._level(_Level.field);

  /// As high as a dialog or a menu.
  static const overlay = CShadow._level(_Level.overlay);

  final List<BoxShadow>? _shadows;
  final _Level? _level;

  /// The Flutter shadows in a theme with these [values].
  List<BoxShadow> resolve(CShadowValues values) => switch (_level) {
    null => _shadows!,
    _Level.surface => values.surface,
    _Level.field => values.field,
    _Level.overlay => values.overlay,
  };

  @override
  bool operator ==(Object other) =>
      other is CShadow &&
      other._level == _level &&
      listEquals(other._shadows, _shadows);

  @override
  int get hashCode =>
      Object.hash(_level, _shadows == null ? null : Object.hashAll(_shadows));
}

enum _Level { surface, field, overlay }
