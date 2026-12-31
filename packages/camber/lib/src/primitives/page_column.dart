import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Lets one child of a page ignore the page's side padding, such as a photo or
/// a horizontal list.
///
/// ```dart
/// CScaffold(children: [
///   const Text('Photos'),
///   CBleed(child: gallery),
/// ]);
/// ```
///
/// Put it directly in the children or slivers of a `CScaffold`.
class CBleed extends ParentDataWidget<PageParentData> {
  /// Creates a full-width child.
  const new({required super.child, super.key});

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as PageParentData;
    if (data.bleed) return;
    data.bleed = true;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => PageColumn;
}

/// Internal. Where a child is in a [PageColumn].
class PageParentData extends FlexParentData {
  /// Whether it ignores the side padding.
  bool bleed = false;
}

/// Internal. The children of a scrolling page.
///
/// Like a [Column], with one difference: `Expanded` and `Spacer` share the
/// space that is left on the screen, and when there is none the page grows
/// instead of overflowing.
class PageColumn extends MultiChildRenderObjectWidget {
  /// Creates the content of a page.
  const new({
    required this.minHeight,
    required this.padding,
    required this.spacing,
    required this.align,
    required super.children,
    super.key,
  });

  /// The height of the visible part of the page.
  final double minHeight;

  /// The space around the children.
  final EdgeInsets padding;

  /// The space between the children.
  final double spacing;

  /// Where the children go on a page they don't fill.
  final MainAxisAlignment align;

  @override
  RenderPageColumn createRenderObject(BuildContext context) =>
      RenderPageColumn(this);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderPageColumn renderObject,
  ) => renderObject.config = this;
}

/// Internal. See [PageColumn].
class RenderPageColumn extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, PageParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, PageParentData> {
  /// Creates the render object.
  new(this._config);

  PageColumn _config;

  /// The current settings.
  PageColumn get config => _config;
  set config(PageColumn value) {
    final old = _config;
    _config = value;
    if (old.minHeight != value.minHeight ||
        old.padding != value.padding ||
        old.spacing != value.spacing ||
        old.align != value.align) {
      markNeedsLayout();
    }
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! PageParentData) {
      child.parentData = PageParentData();
    }
  }

  static PageParentData _dataOf(RenderBox child) =>
      child.parentData! as PageParentData;

  double _layout(RenderBox child, {double minHeight = 0}) {
    final width = _dataOf(child).bleed
        ? constraints.maxWidth
        : math.max<double>(0, constraints.maxWidth - config.padding.horizontal);
    child.layout(
      BoxConstraints(minWidth: width, maxWidth: width, minHeight: minHeight),
      parentUsesSize: true,
    );
    return child.size.height;
  }

  @override
  void performLayout() {
    final flexible = <RenderBox>[];
    var used = config.padding.vertical;
    if (childCount > 1) used += config.spacing * (childCount - 1);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if ((_dataOf(child).flex ?? 0) > 0) {
        flexible.add(child);
      } else {
        used += _layout(child);
      }
    }
    // Whoever needs more than its share gets it, and the others share the rest.
    var settled = flexible.isEmpty;
    while (!settled) {
      final free = math.max<double>(0, config.minHeight - used);
      final total = flexible.fold(0, (sum, c) => sum + _dataOf(c).flex!);
      settled = true;
      for (final child in flexible.toList()) {
        final data = _dataOf(child);
        final share = free * data.flex! / total;
        final tight = (data.fit ?? FlexFit.tight) == FlexFit.tight;
        final height = _layout(child, minHeight: tight ? share : 0);
        if (height > share + .01) {
          used += height;
          flexible.remove(child);
          settled = flexible.isEmpty;
          break;
        }
      }
    }
    for (final child in flexible) {
      used += child.size.height;
    }

    final free = math.max<double>(0, config.minHeight - used);
    final (start, between) = switch (config.align) {
      MainAxisAlignment.start => (0.0, 0.0),
      MainAxisAlignment.end => (free, 0.0),
      MainAxisAlignment.center => (free / 2, 0.0),
      MainAxisAlignment.spaceBetween => (
        0.0,
        childCount > 1 ? free / (childCount - 1) : 0.0,
      ),
      MainAxisAlignment.spaceAround when childCount > 0 => (
        free / childCount / 2,
        free / childCount,
      ),
      MainAxisAlignment.spaceEvenly => (
        free / (childCount + 1),
        free / (childCount + 1),
      ),
      _ => (0.0, 0.0),
    };
    var y = config.padding.top + start;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final data = _dataOf(child);
      data.offset = Offset(data.bleed ? 0 : config.padding.left, y);
      y += child.size.height + config.spacing + between;
    }
    size = constraints.constrain(
      Size(constraints.maxWidth, math.max(used, config.minHeight)),
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
