import 'package:flutter/widgets.dart';

/// Internal. A filled box with Camber's corners.
ShapeDecoration boxShape({
  required double radius,
  Color? color,
  BorderSide? border,
  List<BoxShadow>? shadows,
}) => ShapeDecoration(
  color: color,
  shadows: shadows,
  shape: CShape(radius, side: border ?? BorderSide.none),
);

/// Continuous corners like native iOS shapes, turning into a true capsule when
/// the corners meet.
///
/// Continuous corners need straight edges to blend into. Without them, a pill
/// would look squared off.
@immutable
class CShape extends OutlinedBorder {
  /// Creates a shape with the same [radius] on all corners.
  const new(this.radius, {super.side});

  /// The corner radius. Anything above half the height gives a capsule.
  final double radius;

  /// The matching border for a box the size of [rect].
  OutlinedBorder _for(Rect rect) {
    final corners = BorderRadius.circular(radius < 0 ? 0 : radius);
    return radius >= rect.shortestSide / 2 - .5
        ? RoundedRectangleBorder(side: side, borderRadius: corners)
        : RoundedSuperellipseBorder(side: side, borderRadius: corners);
  }

  @override
  Path getOuterPath(Rect rect, {TextDirection? textDirection}) =>
      _for(rect).getOuterPath(rect, textDirection: textDirection);

  @override
  Path getInnerPath(Rect rect, {TextDirection? textDirection}) =>
      _for(rect).getInnerPath(rect, textDirection: textDirection);

  @override
  bool get preferPaintInterior => true;

  @override
  void paintInterior(
    Canvas canvas,
    Rect rect,
    Paint paint, {
    TextDirection? textDirection,
  }) =>
      _for(rect)
          .paintInterior(canvas, rect, paint, textDirection: textDirection);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) =>
      _for(rect).paint(canvas, rect, textDirection: textDirection);

  @override
  CShape copyWith({BorderSide? side}) =>
      CShape(radius, side: side ?? this.side);

  @override
  CShape scale(double t) => CShape(radius * t, side: side.scale(t));

  @override
  bool operator ==(Object other) =>
      other is CShape && other.radius == radius && other.side == side;

  @override
  int get hashCode => Object.hash(radius, side);
}
