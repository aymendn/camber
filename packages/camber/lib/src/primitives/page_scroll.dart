// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Scrolls a page that goes behind its bars.
///
/// Flutter's own scroll views count the space behind the bars as visible. This
/// one keeps focused fields clear of the bottom bar, and pinned slivers clear
/// of the top bar.
class PageScroll extends CustomScrollView {
  new({
    required double top,
    required double pinnedTop,
    required this.bottom,
    required List<Widget> slivers,
    super.controller,
    super.key,
  }) : super(
         keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
         slivers: [
           SliverPersistentHeader(
             pinned: true,
             delegate: _Room(pinnedTop, top),
           ),
           ...slivers,
           SliverToBoxAdapter(child: SizedBox(height: bottom)),
         ],
       );

  /// The height of what covers the end of the page.
  final double bottom;

  @override
  Widget buildViewport(
    BuildContext context,
    ViewportOffset offset,
    AxisDirection axisDirection,
    List<Widget> slivers,
  ) => _Viewport(
    offset: offset,
    bottom: bottom,
    axisDirection: axisDirection,
    clipBehavior: clipBehavior,
    slivers: slivers,
  );
}

/// The space the top bar takes.
class _Room extends SliverPersistentHeaderDelegate {
  const new(this.minExtent, this.maxExtent);

  @override
  final double minExtent;
  @override
  final double maxExtent;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      const SizedBox.expand();

  @override
  bool shouldRebuild(_Room oldDelegate) =>
      minExtent != oldDelegate.minExtent || maxExtent != oldDelegate.maxExtent;
}

class _Viewport extends Viewport {
  new({
    required super.offset,
    required this.bottom,
    required super.axisDirection,
    required super.clipBehavior,
    required super.slivers,
  });

  final double bottom;

  @override
  RenderViewport createRenderObject(BuildContext context) => _RenderViewport(
    bottom: bottom,
    axisDirection: axisDirection,
    crossAxisDirection: Viewport.getDefaultCrossAxisDirection(
      context,
      axisDirection,
    ),
    offset: offset,
    clipBehavior: clipBehavior,
  );

  @override
  void updateRenderObject(BuildContext context, _RenderViewport renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject.bottom = bottom;
  }
}

class _RenderViewport extends RenderViewport {
  new({
    required this.bottom,
    required super.axisDirection,
    required super.crossAxisDirection,
    required super.offset,
    required super.clipBehavior,
  });

  double bottom;

  @override
  RevealedOffset getOffsetToReveal(
    RenderObject target,
    double alignment, {
    Rect? rect,
    Axis? axis,
  }) {
    final reveal = super.getOffsetToReveal(
      target,
      alignment,
      rect: rect,
      axis: axis,
    );
    if (alignment == 0 || bottom == 0) return reveal;
    final room = bottom * alignment;
    return RevealedOffset(
      offset: reveal.offset + room,
      rect: reveal.rect.shift(Offset(0, -room)),
    );
  }
}
