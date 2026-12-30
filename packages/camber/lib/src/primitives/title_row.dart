// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// A title with something after it. The end takes only the room it needs, up
/// to half, and the title gets the rest. A [Row] can't share space like that.
class TitleRow extends MultiChildRenderObjectWidget {
  new({required Widget title, required Widget end, super.key})
    : super(children: [title, end]);

  static const gap = 12.0;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderTitleRow(Directionality.of(context));

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderObject renderObject,
  ) => (renderObject as _RenderTitleRow).direction = Directionality.of(context);
}

class _Slot extends ContainerBoxParentData<RenderBox>;

class _RenderTitleRow extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  new(this._direction);

  TextDirection get direction => _direction;
  TextDirection _direction;
  set direction(TextDirection value) {
    if (_direction == value) return;
    _direction = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  (Size, Size) _measure(double width, ChildLayouter layout) {
    final end = layout(
      lastChild!,
      BoxConstraints(maxWidth: math.max(0, (width - TitleRow.gap) / 2)),
    );
    final room = math.max<double>(0, width - end.width - TitleRow.gap);
    return (layout(firstChild!, BoxConstraints(maxWidth: room)), end);
  }

  Size _size(BoxConstraints constraints, Size title, Size end) =>
      constraints.constrain(
        Size(
          constraints.hasBoundedWidth
              ? constraints.maxWidth
              : title.width + TitleRow.gap + end.width,
          math.max(title.height, end.height),
        ),
      );

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final (title, end) = _measure(
      constraints.maxWidth,
      ChildLayoutHelper.dryLayoutChild,
    );
    return _size(constraints, title, end);
  }

  @override
  void performLayout() {
    final (title, end) = _measure(
      constraints.maxWidth,
      ChildLayoutHelper.layoutChild,
    );
    size = _size(constraints, title, end);
    final ltr = _direction == TextDirection.ltr;
    void place(RenderBox child, double x) =>
        (child.parentData! as _Slot).offset = Offset(
          x,
          (size.height - child.size.height) / 2,
        );
    place(firstChild!, ltr ? 0 : size.width - title.width);
    place(lastChild!, ltr ? size.width - end.width : 0);
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      firstChild!.getMinIntrinsicWidth(height) +
      TitleRow.gap +
      lastChild!.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      firstChild!.getMaxIntrinsicWidth(height) +
      TitleRow.gap +
      lastChild!.getMaxIntrinsicWidth(height);

  double _height(double width, double Function(RenderBox, double) of) {
    final half = math.max<double>(0, (width - TitleRow.gap) / 2);
    final end = math.min(
      half,
      lastChild!.getMaxIntrinsicWidth(double.infinity),
    );
    return math.max(
      of(firstChild!, math.max(0, width - end - TitleRow.gap)),
      of(lastChild!, end),
    );
  }

  @override
  double computeMinIntrinsicHeight(double width) =>
      _height(width, (child, width) => child.getMinIntrinsicHeight(width));

  @override
  double computeMaxIntrinsicHeight(double width) =>
      _height(width, (child, width) => child.getMaxIntrinsicHeight(width));

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
