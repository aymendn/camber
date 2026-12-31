import 'dart:ui' as ui;

import 'package:camber/src/primitives/page_column.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';

/// A scrolling column for a tab or pane with its own viewport.
///
/// Children take the full width. With a bounded height, [Spacer] and
/// [Expanded] share any room left over. Longer content scrolls.
class CScrollColumn extends StatelessWidget {
  /// Creates a vertical scroll view for a small number of children.
  const new({
    required this.children,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.spacing = 0,
    this.align = MainAxisAlignment.start,
    this.keyboardDismissBehavior = ScrollViewKeyboardDismissBehavior.onDrag,
    super.key,
  });

  /// The content from top to bottom.
  final List<Widget> children;

  /// Controls the scroll position.
  final ScrollController? controller;

  /// Space around the children.
  final EdgeInsetsGeometry padding;

  /// Space between children.
  final double spacing;

  /// How to distribute free space.
  final MainAxisAlignment align;

  /// When to close the keyboard.
  final ScrollViewKeyboardDismissBehavior keyboardDismissBehavior;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      controller: controller,
      keyboardDismissBehavior: keyboardDismissBehavior,
      child: PageColumn(
        minHeight: constraints.hasBoundedHeight ? constraints.maxHeight : 0,
        padding: padding.resolve(Directionality.of(context)),
        spacing: spacing,
        align: align,
        children: children,
      ),
    ),
  );
}

/// A horizontal strip that can be dragged with a finger or mouse.
class CScrollRow extends StatelessWidget {
  /// Creates a horizontal scroll view for a small number of children.
  const new({
    required this.children,
    this.controller,
    this.padding = EdgeInsets.zero,
    this.spacing = 0,
    this.shadow = false,
    super.key,
  });

  /// The content in reading order.
  final List<Widget> children;

  /// Controls the scroll position.
  final ScrollController? controller;

  /// Space at the ends and around the row.
  final EdgeInsetsGeometry padding;

  /// Space between children.
  final double spacing;

  /// Fade the edges that have more content.
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final behavior = ScrollConfiguration.of(context);
    final row = ScrollConfiguration(
      behavior: behavior.copyWith(
        dragDevices: {...behavior.dragDevices, PointerDeviceKind.mouse},
      ),
      child: SingleChildScrollView(
        controller: controller,
        scrollDirection: Axis.horizontal,
        padding: padding,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: spacing,
          children: children,
        ),
      ),
    );
    return shadow ? CScrollShadow(child: row) : row;
  }
}

/// Fades the edges of one scroll view wherever more content is out of sight.
/// Follows the scroll direction, including reversed lists and RTL rows.
class CScrollShadow extends StatefulWidget {
  /// Wrap a vertical or horizontal scroll view.
  const new({required this.child, this.extent = 24, super.key})
    : assert(extent >= 0, 'The fade size must be nonnegative.');

  /// The scroll view.
  final Widget child;

  /// How far the fade reaches into the viewport, in logical pixels.
  final double extent;

  @override
  State<CScrollShadow> createState() => _CScrollShadowState();
}

class _CScrollShadowState extends State<CScrollShadow> {
  ({Axis axis, bool start, bool end}) _edges = (
    axis: Axis.vertical,
    start: false,
    end: false,
  );

  bool _update(ScrollMetrics metrics, int depth) {
    if (depth != 0) return false;
    final reverse = axisDirectionIsReversed(metrics.axisDirection);
    final edges = (
      axis: metrics.axis,
      start: (reverse ? metrics.extentAfter : metrics.extentBefore) > 0,
      end: (reverse ? metrics.extentBefore : metrics.extentAfter) > 0,
    );
    if (edges != _edges) setState(() => _edges = edges);
    return false;
  }

  Shader _mask(Rect bounds, double size) {
    const clear = Color(0x00000000);
    const solid = Color(0xFFFFFFFF);
    final vertical = _edges.axis == Axis.vertical;
    final length = vertical ? bounds.height : bounds.width;
    final fade = length == 0 ? 0.0 : (size / length).clamp(0.0, .5);
    return ui.Gradient.linear(
      bounds.topLeft,
      vertical ? bounds.bottomLeft : bounds.topRight,
      [
        if (_edges.start) clear else solid,
        solid,
        solid,
        if (_edges.end) clear else solid,
      ],
      [0, fade, 1 - fade, 1],
    );
  }

  @override
  Widget build(BuildContext context) =>
      NotificationListener<ScrollMetricsNotification>(
        onNotification: (event) => _update(event.metrics, event.depth),
        child: NotificationListener<ScrollNotification>(
          onNotification: (event) => _update(event.metrics, event.depth),
          child: ShaderMask(
            blendMode: BlendMode.dstIn,
            shaderCallback: (bounds) => _mask(bounds, widget.extent),
            child: widget.child,
          ),
        ),
      );
}
