// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:camber/src/components/app_bar.dart';
import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart'
    show OverScrollHeaderStretchConfiguration;
import 'package:flutter/widgets.dart';

/// Draws the [CAppBar] of a scaffold.
class AppBarHost extends InheritedWidget {
  const new({required this.builder, required super.child, super.key});

  final WidgetBuilder builder;

  static AppBarHost? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppBarHost>();

  @override
  bool updateShouldNotify(AppBarHost oldWidget) => true;
}

/// Draws a [CAppBar] at any point between open and folded.
class AppBarHeader extends SliverPersistentHeaderDelegate {
  new _({
    required this.bar,
    required this.style,
    required this.background,
    required this.foreground,
    required this.back,
    required this.toolbar,
    required this.top,
    required this.extra,
    required this.edge,
    required this.stretch,
  });

  factory of(
    BuildContext context,
    CAppBar bar, {
    required bool large,
    double edge = 20,
  }) {
    final theme = CTheme.of(context);
    final top = MediaQuery.paddingOf(context).top;
    final page = BarScope.of(context)?.color;
    final style = theme.style(
      CAppBarStyle(
        background: page == null ? .background : .from(page),
        foreground: .foreground,
        title: theme.text.lg.semibold,
        largeTitle: theme.text.xxl.copyWith(fontWeight: FontWeight.w700),
        description: theme.text.sm,
      ),
      bar.style,
    );
    final below = bar.description == null
        ? 0.0
        : lineHeight(context, style.description!);
    final toolbar = math.max(
      toolbarHeight(context),
      below == 0 ? 0.0 : lineHeight(context, style.title!) + below + 8,
    );
    return AppBarHeader._(
      bar: bar,
      style: style,
      background: style.background!.resolve(theme.colors),
      foreground: style.foreground!.resolve(theme.colors),
      back:
          bar.leading == null &&
          (bar.onBack != null || (ModalRoute.canPopOf(context) ?? false)),
      toolbar: toolbar,
      top: top,
      extra: !large
          ? 0
          : bar.cover != null
          ? math.max(0, bar.coverHeight - toolbar - top)
          : MediaQuery.textScalerOf(context).scale(34) * 40 / 34 + 16 + below,
      edge: edge,
      stretch: !stillOf(context),
    );
  }

  final CAppBar bar;
  final CAppBarStyle style;
  final Color background;
  final Color foreground;
  final bool back;
  final double toolbar;
  final double top;

  /// How much taller the open bar is than the folded one.
  final double extra;

  /// Where the large title starts, from the side.
  final double edge;
  final bool stretch;

  @override
  double get minExtent => toolbar + top;

  @override
  double get maxExtent => minExtent + extra;

  @override
  OverScrollHeaderStretchConfiguration? get stretchConfiguration =>
      stretch ? OverScrollHeaderStretchConfiguration() : null;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => extra == 0
      ? SizedBox(
          height: minExtent,
          child: content(context, 0, overlap: overlapsContent),
        )
      : LayoutBuilder(
          builder: (context, constraints) => content(
            context,
            constraints.maxHeight - minExtent,
            overlap: shrinkOffset > extra || overlapsContent,
          ),
        );

  /// The bar on its own, fully open.
  Widget standalone(BuildContext context) {
    final bottom = bar.bottom;
    final header = extra == 0
        ? SizedBox(
            height: minExtent,
            child: content(context, 0, overlap: false),
          )
        : LayoutBuilder(
            builder: (context, constraints) {
              final height = constraints.hasTightHeight
                  ? math.max(minExtent, constraints.maxHeight)
                  : maxExtent;
              return SizedBox(
                height: height,
                child: content(context, height - minExtent, overlap: false),
              );
            },
          );
    if (bottom == null) return header;
    final safe = MediaQuery.paddingOf(context);
    return BarSurface(
      overlap: false,
      color: background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BarBackground(child: header),
          Padding(
            padding: EdgeInsets.only(
              left: safe.left + edge,
              right: safe.right + edge,
              top: 4,
              bottom: 10,
            ),
            child: bottom,
          ),
        ],
      ),
    );
  }

  /// The bar when it is [space] taller than folded.
  ///
  /// [shown] fades what is in it, for bars that hide while scrolling.
  Widget content(
    BuildContext context,
    double space, {
    required bool overlap,
    double shown = 1,
  }) {
    final expanded = extra == 0 ? 0.0 : (space / extra).clamp(0.0, 1.0);
    final direction = Directionality.of(context);
    final cover = bar.cover;
    final foreground = cover == null
        ? this.foreground
        : Color.lerp(this.foreground, const Color(0xFFFFFFFF), expanded)!;
    final leading =
        bar.leading ??
        (back
            ? CButton.icon(
                RotatedBox(
                  quarterTurns: direction == TextDirection.ltr ? 1 : 3,
                  child: const GlyphIcon(Glyph.chevron),
                ),
                label: CLabels.of(context).back,
                style: .new(foreground: .from(foreground), iconSize: 28),
                onPressed: bar.onBack ?? () => Navigator.maybePop(context),
              )
            : null);
    final titleStyle = TextStyle.lerp(style.title, style.largeTitle, expanded)!;
    Widget result = CustomMultiChildLayout(
      delegate: _Layout(
        direction: direction,
        toolbar: toolbar,
        expanded: expanded,
        extra: extra,
        edge: edge,
        cover: cover != null,
      ),
      children: [
        if (leading != null) LayoutId(id: _Slot.leading, child: leading),
        LayoutId(
          id: _Slot.title,
          child: Semantics(
            header: true,
            namesRoute: true,
            child: DefaultTextStyle(
              style: titleStyle.copyWith(color: foreground),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              child: Transform.scale(
                scale: 1 + ((space - extra) / 700).clamp(0, .08),
                alignment: AlignmentDirectional.centerStart,
                child: bar.child ?? Text(bar.title!),
              ),
            ),
          ),
        ),
        if (bar.description case final description?)
          LayoutId(
            id: _Slot.description,
            child: Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.description!.copyWith(
                color:
                    style.description!.color ??
                    Color.lerp(foreground, background, .4)!,
              ),
            ),
          ),
        if (bar.actions.isNotEmpty)
          LayoutId(
            id: _Slot.actions,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: bar.actionsSpacing,
              children: [
                for (final action in bar.actions) Flexible(child: action),
              ],
            ),
          ),
      ],
    );
    if (shown < 1) result = Opacity(opacity: shown.clamp(0, 1), child: result);
    result = Padding(
      padding: EdgeInsets.only(top: top),
      child: SafeArea(
        top: false,
        bottom: false,
        child: IconTheme.merge(
          data: IconThemeData(color: foreground, size: 22),
          child: result,
        ),
      ),
    );
    if (cover != null) {
      // Buttons in the bar bring their own colors, so they need to know too.
      result = CTheme(
        data: .new(foreground: .from(foreground)),
        child: result,
      );
      // Gone a little before the title arrives in the bar.
      final opacity = ((expanded - .15) / .5).clamp(0.0, 1.0);
      result = Stack(
        fit: StackFit.expand,
        children: [
          if (opacity > 0)
            ExcludeSemantics(
              child: Opacity(
                opacity: opacity,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x66000000),
                        Color(0x1A000000),
                        Color(0x99000000),
                      ],
                      stops: [0, .45, 1],
                    ),
                  ),
                  child: cover,
                ),
              ),
            ),
          result,
        ],
      );
    }
    return BarSurface(overlap: overlap, color: background, child: result);
  }

  @override
  bool shouldRebuild(AppBarHeader oldDelegate) =>
      bar != oldDelegate.bar ||
      style != oldDelegate.style ||
      background != oldDelegate.background ||
      foreground != oldDelegate.foreground ||
      back != oldDelegate.back ||
      top != oldDelegate.top ||
      toolbar != oldDelegate.toolbar ||
      extra != oldDelegate.extra ||
      edge != oldDelegate.edge ||
      stretch != oldDelegate.stretch;
}

enum _Slot { leading, title, description, actions }

class _Layout extends MultiChildLayoutDelegate {
  new({
    required this.direction,
    required this.toolbar,
    required this.expanded,
    required this.extra,
    required this.edge,
    required this.cover,
  });

  final double extra;
  final double edge;
  final bool cover;

  final TextDirection direction;
  final double toolbar;
  final double expanded;

  @override
  void performLayout(Size size) {
    void place(_Slot slot, Size child, double start, double y) => positionChild(
      slot,
      Offset(direction == .ltr ? start : size.width - start - child.width, y),
    );

    double control(_Slot slot, double available) {
      if (!hasChild(slot)) return 0;
      final child = layoutChild(
        slot,
        BoxConstraints(maxWidth: math.max(0, available), maxHeight: toolbar),
      );
      place(
        slot,
        child,
        slot == _Slot.leading ? 6 : size.width - child.width - 6,
        (toolbar - child.height) / 2,
      );
      return child.width;
    }

    final leading = control(_Slot.leading, size.width / 2);
    final actions = control(_Slot.actions, size.width - leading - 12);
    // Clear the controls before moving the title all the way to the edge.
    final clear = ((expanded - .68) / .32).clamp(0.0, 1.0);
    final start = lerpDouble(leading + 10, edge, clear)!;
    final end = lerpDouble(actions + 10, edge, clear)!;
    final child = layoutChild(
      _Slot.title,
      BoxConstraints(
        maxWidth: math.max(0, size.width - start - end),
        maxHeight: size.height,
      ),
    );
    final below = hasChild(_Slot.description)
        ? layoutChild(
            _Slot.description,
            BoxConstraints(maxWidth: math.max(0, size.width - start - end)),
          )
        : Size.zero;
    double x(double width) => lerpDouble(
      math.max(
        start,
        math.min((size.width - width) / 2, size.width - end - width),
      ),
      start,
      expanded,
    )!;
    final height = child.height + below.height;
    final open = cover ? toolbar + extra - height - 16 : toolbar + 8;
    final y =
        lerpDouble((toolbar - height) / 2, open, expanded)! +
        math.max(0, size.height - toolbar - extra);
    place(_Slot.title, child, x(child.width), y);
    if (hasChild(_Slot.description)) {
      place(_Slot.description, below, x(below.width), y + child.height);
    }
  }

  @override
  bool shouldRelayout(_Layout oldDelegate) =>
      direction != oldDelegate.direction ||
      toolbar != oldDelegate.toolbar ||
      expanded != oldDelegate.expanded ||
      extra != oldDelegate.extra ||
      edge != oldDelegate.edge ||
      cover != oldDelegate.cover;
}
