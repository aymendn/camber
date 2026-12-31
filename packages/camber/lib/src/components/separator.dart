import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSeparator].
@immutable
class CSeparatorStyle extends CStyle<CSeparatorStyle> {
  /// Creates a partial style.
  const new({this.color, this.thickness, this.indent, this.text});

  /// The line.
  final CColor? color;

  /// How thick the line is.
  final double? thickness;

  /// The space at both ends.
  final double? indent;

  /// The font of the label.
  final TextStyle? text;

  @override
  CSeparatorStyle merge(CSeparatorStyle closer) => CSeparatorStyle(
    color: closer.color ?? color,
    thickness: closer.thickness ?? thickness,
    indent: closer.indent ?? indent,
    text: text?.merge(closer.text) ?? closer.text,
  );

  @override
  List<Object?> get props => [color, thickness, indent, text];
}

/// A hairline between content.
///
/// ```dart
/// const CSeparator()
/// const CSeparator(label: 'or')
/// ```
class CSeparator extends StatelessWidget {
  /// Creates a separator along [axis].
  const new({this.axis = Axis.horizontal, this.label, this.style, super.key})
    : assert(
        label == null || axis == Axis.horizontal,
        'Only a horizontal line can have a label.',
      );

  /// The direction of the line.
  final Axis axis;

  /// Shown in the middle of the line.
  final String? label;

  /// Changes the look of this separator only.
  final CSeparatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CSeparatorStyle(
        color: CColor.separator,
        thickness: 1,
        indent: 0,
        text: theme.text.sm.copyWith(color: theme.colors.muted),
      ),
      this.style,
    );
    final label = this.label;
    final vertical = axis == Axis.vertical;
    return Padding(
      padding: vertical
          ? EdgeInsets.symmetric(vertical: style.indent!)
          : EdgeInsets.symmetric(horizontal: style.indent!),
      child: _Line(
        axis: axis,
        color: style.color!.or(.separator).of(context),
        thickness: style.thickness!,
        child: label == null
            ? null
            : Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: style.text,
              ),
      ),
    );
  }
}

/// A line as long as there is room, with an optional gap for the label. Without
/// a limit, it is only as long as it needs to be.
class _Line extends SingleChildRenderObjectWidget {
  const new({
    required this.axis,
    required this.color,
    required this.thickness,
    super.child,
  });

  final Axis axis;
  final Color color;
  final double thickness;

  @override
  _RenderLine createRenderObject(BuildContext context) =>
      _RenderLine(axis, color, thickness);

  @override
  void updateRenderObject(BuildContext context, _RenderLine renderObject) =>
      renderObject.update(axis, color, thickness);
}

class _RenderLine extends RenderShiftedBox {
  new(this._axis, this._color, this._thickness) : super(null);

  /// Between the label and the line.
  static const _gap = 12.0;

  /// The least of the line beside a label, or without any limit.
  static const _least = 16.0;

  Axis _axis;
  Color _color;
  double _thickness;

  void update(Axis axis, Color color, double thickness) {
    if (axis == _axis && color == _color && thickness == _thickness) return;
    _axis = axis;
    _color = color;
    _thickness = thickness;
    markNeedsLayout();
  }

  Size _measure(BoxConstraints constraints, ChildLayouter layout) {
    if (_axis == Axis.vertical) {
      return constraints.constrain(
        Size(
          _thickness,
          constraints.hasBoundedHeight ? constraints.maxHeight : _least,
        ),
      );
    }
    const beside = 2 * (_gap + _least);
    final label = child == null
        ? Size.zero
        : layout(
            child!,
            BoxConstraints(
              maxWidth: math.max(0, constraints.maxWidth - beside),
            ),
          );
    return constraints.constrain(
      Size(
        constraints.hasBoundedWidth
            ? constraints.maxWidth
            : label.width + beside,
        math.max(_thickness, label.height),
      ),
    );
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _measure(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    size = _measure(constraints, ChildLayoutHelper.layoutChild);
    if (child case final child?) {
      (child.parentData! as BoxParentData).offset = size - child.size as Offset;
      (child.parentData! as BoxParentData).offset /= 2;
    }
  }

  @override
  double computeMinIntrinsicWidth(double height) => _axis == Axis.vertical
      ? _thickness
      : child == null
      ? 0
      : 2 * (_gap + _least);

  @override
  double computeMaxIntrinsicWidth(double height) => _axis == Axis.vertical
      ? _thickness
      : child == null
      ? 0
      : 2 * (_gap + _least) + child!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _axis == Axis.vertical
      ? 0
      : math.max(_thickness, child?.getMinIntrinsicHeight(width) ?? 0);

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    final paint = Paint()..color = _color;
    void line(Rect rect) => context.canvas.drawRect(rect.shift(offset), paint);
    if (_axis == Axis.vertical) {
      final left = (size.width - _thickness) / 2;
      line(Rect.fromLTWH(left, 0, _thickness, size.height));
      return;
    }
    final top = (size.height - _thickness) / 2;
    if (child case final child?) {
      final side = math.max<double>(
        0,
        (size.width - child.size.width) / 2 - _gap,
      );
      line(Rect.fromLTWH(0, top, side, _thickness));
      line(Rect.fromLTWH(size.width - side, top, side, _thickness));
      super.paint(context, offset);
    } else {
      line(Rect.fromLTWH(0, top, size.width, _thickness));
    }
  }
}
