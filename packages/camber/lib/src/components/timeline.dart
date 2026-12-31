import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/title_row.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTimeline].
@immutable
class CTimelineStyle extends CStyle<CTimelineStyle> {
  /// Creates a partial style.
  const new({
    this.marker,
    this.line,
    this.title,
    this.description,
    this.trailing,
    this.gap,
    this.spacing,
    this.markerSize,
    this.lineWidth,
    this.lineGap,
  });

  /// The dot. Its fill is the color of the event, if there is one.
  final CPartStyle? marker;

  /// Connector color.
  final CColor? line;

  /// The font of a heading.
  final TextStyle? title;

  /// The font and color of the detail below it.
  final TextStyle? description;

  /// The font and color of what is after a heading.
  final TextStyle? trailing;

  /// Space between the markers and the events.
  final double? gap;

  /// Space between events.
  final double? spacing;

  /// The room for a marker. Larger markers get what they need.
  final double? markerSize;

  /// How thick the line is.
  final double? lineWidth;

  /// Space between the line and a marker.
  final double? lineGap;

  @override
  CTimelineStyle merge(CTimelineStyle closer) => CTimelineStyle(
    marker: CPartStyle.merge(marker, closer.marker),
    line: closer.line ?? line,
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    trailing: trailing?.merge(closer.trailing) ?? closer.trailing,
    gap: closer.gap ?? gap,
    spacing: closer.spacing ?? spacing,
    markerSize: closer.markerSize ?? markerSize,
    lineWidth: closer.lineWidth ?? lineWidth,
    lineGap: closer.lineGap ?? lineGap,
  );

  @override
  List<Object?> get props => [
    marker,
    line,
    title,
    description,
    trailing,
    gap,
    spacing,
    markerSize,
    lineWidth,
    lineGap,
  ];
}

/// One event in a [CTimeline].
@immutable
class CTimelineItem {
  /// Creates an event with an optional custom marker and body.
  const new(
    this.title, {
    this.description,
    this.trailing,
    this.marker,
    this.child,
    this.color,
    this.lineColor,
    this.onPressed,
    this.semanticLabel,
  });

  /// Event heading.
  final String title;

  /// Detail below the heading.
  final String? description;

  /// Usually a timestamp.
  final Widget? trailing;

  /// Replaces the dot.
  final Widget? marker;

  /// Additional content.
  final Widget? child;

  /// Dot color. The accent by default.
  final CColor? color;

  /// Color of the line to the next event, such as [CColor.success] for a part
  /// that is done.
  final CColor? lineColor;

  /// Called when the event is pressed.
  final VoidCallback? onPressed;

  /// Read by screen readers instead of the heading and detail, for example to
  /// say what the color means.
  final String? semanticLabel;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CTimelineItem &&
          other.title == title &&
          other.description == description &&
          other.trailing == trailing &&
          other.marker == marker &&
          other.child == child &&
          other.color == color &&
          other.lineColor == lineColor &&
          other.onPressed == onPressed &&
          other.semanticLabel == semanticLabel;

  @override
  int get hashCode => Object.hash(
    title,
    description,
    trailing,
    marker,
    child,
    color,
    lineColor,
    onPressed,
    semanticLabel,
  );
}

/// A sequence of events along a line, in the order supplied.
class CTimeline extends StatelessWidget {
  /// Connects markers across variable-height events.
  const new({
    required this.items,
    this.axis = Axis.vertical,
    this.alternate = false,
    this.spacing,
    this.line,
    this.style,
    super.key,
  }) : assert(spacing == null || spacing >= 0, 'Spacing cannot be negative.');

  /// Events in display order.
  final List<CTimelineItem> items;

  /// Which way the line goes. Horizontal events share the width equally. In a
  /// row that scrolls, each is up to 200 wide.
  final Axis axis;

  /// Whether events take turns on both sides of the line. A vertical timeline
  /// needs a width of 400 for that, and has one side otherwise.
  final bool alternate;

  /// Space between events. 24 by default.
  final double? spacing;

  /// Connector color. Gray by default.
  final CColor? line;

  /// Changes the look of this timeline only.
  final CTimelineStyle? style;

  @override
  Widget build(BuildContext context) {
    if (!alternate || axis == Axis.horizontal) {
      return _layout(context, alternate: alternate);
    }
    return LayoutBuilder(
      builder: (context, box) => _layout(
        context,
        alternate: box.hasBoundedWidth && box.maxWidth >= 400,
      ),
    );
  }

  Widget _layout(BuildContext context, {required bool alternate}) {
    final theme = CTheme.of(context);
    final small = theme.text.sm.copyWith(color: theme.colors.muted);
    final style = theme.style(
      CTimelineStyle(
        marker: const .new(
          background: .accent,
          radius: .full,
          size: Size.square(10),
        ),
        line: .separator,
        title: theme.text.base,
        description: small,
        trailing: small,
        gap: 10,
        spacing: 24,
        markerSize: 24,
        lineWidth: 2,
        lineGap: 4,
      ),
      this.style,
      const [],
      CTimelineStyle(spacing: spacing, line: line),
    );
    return _Track(
      axis: axis,
      alternate: alternate,
      style: style,
      lines: [
        for (final item in items)
          (item.lineColor ?? style.line!).resolve(theme.colors),
      ],
      direction: Directionality.of(context),
      children: [
        for (final (i, item) in items.indexed) ...[
          item.marker ??
              CSurface(
                style: CPartStyle.merge(
                  style.marker,
                  .new(background: item.color),
                )!,
              ),
          _event(
            style,
            item,
            before: alternate && axis == Axis.vertical && i.isOdd,
          ),
        ],
      ],
    );
  }

  Widget _event(
    CTimelineStyle style,
    CTimelineItem item, {
    required bool before,
  }) {
    final align = before ? TextAlign.end : TextAlign.start;
    Widget title = Text(item.title, style: style.title, textAlign: align);
    if (item.trailing case final trailing?) {
      title = TitleRow(
        title: title,
        end: DefaultTextStyle.merge(style: style.trailing, child: trailing),
      );
    }
    Widget event = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: before
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        if (axis == Axis.horizontal)
          title
        else
          // In the middle of its marker.
          ConstrainedBox(
            constraints: BoxConstraints(minHeight: style.markerSize!),
            child: Align(
              alignment: before
                  ? AlignmentDirectional.centerEnd
                  : AlignmentDirectional.centerStart,
              heightFactor: 1,
              child: title,
            ),
          ),
        if (item.description case final description?)
          Text(description, style: style.description, textAlign: align),
      ],
    );
    if (item.semanticLabel case final label?) {
      event = Semantics(
        label: label,
        child: ExcludeSemantics(child: event),
      );
    }
    if (item.child case final child?) {
      event = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: before
            ? CrossAxisAlignment.end
            : CrossAxisAlignment.start,
        children: [event, child],
      );
    } else {
      event = MergeSemantics(child: event);
    }
    return item.onPressed == null
        ? event
        : CPressable.child(onPressed: item.onPressed, child: event);
  }
}

/// Takes a marker and an event for each item.
class _Track extends MultiChildRenderObjectWidget {
  const new({
    required this.axis,
    required this.alternate,
    required this.style,
    required this.lines,
    required this.direction,
    required super.children,
  });

  final Axis axis;
  final bool alternate;
  final CTimelineStyle style;
  final List<Color> lines;
  final TextDirection direction;

  @override
  _RenderTrack createRenderObject(BuildContext context) => _RenderTrack(this);

  @override
  void updateRenderObject(BuildContext context, _RenderTrack renderObject) =>
      renderObject.update(this);
}

class _Slot extends ContainerBoxParentData<RenderBox>;

class _RenderTrack extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Slot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Slot> {
  new(this._track);

  _Track _track;
  void update(_Track value) {
    _track = value;
    markNeedsLayout();
  }

  /// From one marker to the next.
  final List<Rect> _lines = [];

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Slot) child.parentData = _Slot();
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) =>
      _place(constraints, ChildLayoutHelper.dryLayoutChild);

  @override
  void performLayout() {
    _lines.clear();
    size = _place(constraints, ChildLayoutHelper.layoutChild, (child, rect) {
      (child.parentData! as _Slot).offset = rect.topLeft;
    }, _lines.add);
  }

  /// Measures everything, and tells where it goes.
  Size _place(
    BoxConstraints constraints,
    ChildLayouter layout, [
    void Function(RenderBox child, Rect rect)? put,
    void Function(Rect rect)? connect,
  ]) {
    final style = _track.style;
    final gap = style.gap!;
    final spacing = style.spacing!;
    final width = constraints.maxWidth;
    final bounded = constraints.hasBoundedWidth;
    final children = getChildrenAsList();
    final count = children.length ~/ 2;
    if (count == 0) return constraints.smallest;

    // The room for the markers.
    final markers = [
      for (var i = 0; i < count; i++)
        layout(children[2 * i], BoxConstraints(maxWidth: width)),
    ];
    final vertical = _track.axis == Axis.vertical;
    final column = markers.fold(
      style.markerSize!,
      (most, size) => math.max(most, vertical ? size.width : size.height),
    );

    final double eventWidth;
    if (!vertical) {
      eventWidth = bounded
          ? math.max(0, (width - (count - 1) * spacing) / count)
          : 200;
    } else if (!bounded) {
      eventWidth = double.infinity;
    } else if (_track.alternate) {
      eventWidth = math.max(0, (width - column) / 2 - gap);
    } else {
      eventWidth = math.max(0, width - column - gap);
    }
    final events = [
      for (var i = 0; i < count; i++)
        layout(
          children[2 * i + 1],
          BoxConstraints(
            minWidth: vertical && bounded ? eventWidth : 0,
            maxWidth: eventWidth,
          ),
        ),
    ];

    final Size whole;
    final spots = <Rect>[];
    final places = <Rect>[];
    if (vertical) {
      final widest = events.fold<double>(
        0,
        (most, size) => math.max(most, size.width),
      );
      final start = _track.alternate ? eventWidth + gap : 0.0;
      var y = 0.0;
      for (var i = 0; i < count; i++) {
        final head = math.max(style.markerSize!, markers[i].height);
        spots.add(
          Rect.fromCenter(
            center: Offset(start + column / 2, y + head / 2),
            width: markers[i].width,
            height: markers[i].height,
          ),
        );
        final top = (head - style.markerSize!) / 2;
        final before = _track.alternate && i.isOdd;
        places.add(
          Offset(before ? 0 : start + column + gap, y + top) & events[i],
        );
        y += math.max(head, top + events[i].height);
        if (i < count - 1) y += spacing;
      }
      whole = Size(bounded ? width : column + gap + widest, y);
    } else {
      double tallest(bool Function(int) where) => [
        for (var i = 0; i < count; i++)
          if (where(i)) events[i].height,
      ].fold(0, math.max);
      bool above(int i) => _track.alternate && i.isOdd;
      final over = tallest(above);
      final top = over == 0 ? 0.0 : over + gap;
      var x = 0.0;
      for (var i = 0; i < count; i++) {
        final taken = bounded
            ? eventWidth
            : math.max(events[i].width, markers[i].width);
        spots.add(
          Offset(x, top + (column - markers[i].height) / 2) & markers[i],
        );
        places.add(
          Offset(x, above(i) ? over - events[i].height : top + column + gap) &
              events[i],
        );
        x += taken;
        if (i < count - 1) x += spacing;
      }
      final under = tallest((i) => !above(i));
      whole = Size(bounded ? width : x, top + column + gap + under);
    }

    final size = constraints.constrain(whole);
    if (put == null) return size;
    // Everything above is from left to right.
    final rtl = _track.direction == TextDirection.rtl;
    Rect mirror(Rect rect) =>
        rtl ? Offset(size.width - rect.right, rect.top) & rect.size : rect;
    for (var i = 0; i < count; i++) {
      put(children[2 * i], mirror(spots[i]));
      put(children[2 * i + 1], mirror(places[i]));
      if (i == count - 1) break;
      final (from, to) = (spots[i], spots[i + 1]);
      final half = style.lineWidth! / 2;
      final apart = style.lineGap!;
      connect!(
        mirror(
          vertical
              ? Rect.fromLTRB(
                  from.center.dx - half,
                  from.bottom + apart,
                  from.center.dx + half,
                  to.top - apart,
                )
              : Rect.fromLTRB(
                  from.right + apart,
                  from.center.dy - half,
                  to.left - apart,
                  from.center.dy + half,
                ),
        ),
      );
    }
    return size;
  }

  double _width(double Function(RenderBox) of) {
    final style = _track.style;
    final children = getChildrenAsList();
    var marker = style.markerSize!;
    var event = 0.0;
    var sum = 0.0;
    for (var i = 0; i + 1 < children.length; i += 2) {
      marker = math.max(marker, of(children[i]));
      event = math.max(event, of(children[i + 1]));
      sum += math.max(of(children[i]), math.min(200, of(children[i + 1])));
    }
    if (_track.axis == Axis.vertical) return marker + style.gap! + event;
    return sum + math.max(0, children.length ~/ 2 - 1) * style.spacing!;
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      _width((child) => child.getMinIntrinsicWidth(double.infinity));

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _width((child) => child.getMaxIntrinsicWidth(double.infinity));

  @override
  double computeMinIntrinsicHeight(double width) =>
      getDryLayout(BoxConstraints(maxWidth: width)).height;

  @override
  double computeMaxIntrinsicHeight(double width) =>
      computeMinIntrinsicHeight(width);

  @override
  void paint(PaintingContext context, Offset offset) {
    for (final (i, line) in _lines.indexed) {
      // Markers can be closer than the space around them.
      if (line.width <= 0 || line.height <= 0) continue;
      context.canvas.drawRect(
        line.shift(offset),
        Paint()..color = _track.lines[i],
      );
    }
    defaultPaint(context, offset);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
