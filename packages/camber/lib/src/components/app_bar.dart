import 'dart:math' as math;
import 'dart:ui' show lerpDouble;

import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart'
    show OverScrollHeaderStretchConfiguration;
import 'package:flutter/widgets.dart';

/// The look of a [CAppBar].
@immutable
class CAppBarStyle extends CStyle<CAppBarStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.titleStyle,
    this.largeTitleStyle,
  });

  /// The fill, made translucent over scrolling content.
  final Color? background;

  /// The color of the title and icons.
  final Color? foreground;

  /// The centered title.
  final TextStyle? titleStyle;

  /// The expanded title.
  final TextStyle? largeTitleStyle;

  @override
  CAppBarStyle merge(CAppBarStyle? other) => other == null
      ? this
      : CAppBarStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          titleStyle: titleStyle?.merge(other.titleStyle) ?? other.titleStyle,
          largeTitleStyle:
              largeTitleStyle?.merge(other.largeTitleStyle) ??
              other.largeTitleStyle,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    titleStyle,
    largeTitleStyle,
  ];
}

/// A page title with room for navigation and actions.
///
/// Put a fixed bar in `CScaffold.appBar`, or start a scroll view with a
/// large title that folds into the toolbar.
///
/// ```dart
/// CustomScrollView(slivers: [
///   const CAppBar.sliver(title: Text('Inbox')),
///   messages,
/// ]);
/// ```
class CAppBar extends StatelessWidget {
  /// Creates a fixed bar.
  const new({
    required this.title,
    this.leading,
    this.actions = const [],
    this.semanticLabel = 'Back',
    this.style,
    super.key,
  }) : _sliver = false;

  /// Creates a pinned sliver. With bouncing physics, pulling stretches it.
  const new sliver({
    required this.title,
    this.leading,
    this.actions = const [],
    this.semanticLabel = 'Back',
    this.style,
    super.key,
  }) : _sliver = true;

  /// The page title, usually a [Text].
  final Widget title;

  /// Replaces the automatic back button. Use [SizedBox.shrink] to hide it.
  final Widget? leading;

  /// Controls at the end of the bar.
  final List<Widget> actions;

  /// What screen readers call the automatic back button.
  final String semanticLabel;

  /// Changes the look of this bar only.
  final CAppBarStyle? style;

  final bool _sliver;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.resolveStyle(
      CAppBarStyle(
        background: BarScope.of(context)?.color ?? theme.colors.background,
        foreground: theme.colors.foreground,
        titleStyle: theme.typography.lg.semibold,
        largeTitleStyle: theme.typography.xxl.copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      style: this.style,
    );
    final back = leading == null && (ModalRoute.canPopOf(context) ?? false);
    final toolbar = toolbarHeight(context);
    final header = _Header(
      bar: this,
      style: style,
      back: back,
      toolbar: toolbar,
      minExtent: toolbar + MediaQuery.paddingOf(context).top,
      extra: MediaQuery.textScalerOf(context).scale(34) * 40 / 34 + 16,
      stretch: !MediaQuery.disableAnimationsOf(context),
    );
    if (_sliver) return SliverPersistentHeader(pinned: true, delegate: header);
    return SizedBox(
      height: header.minExtent,
      child: header.content(
        context,
        0,
        overlap: BarScope.of(context)?.overlap ?? false,
      ),
    );
  }
}

class _Header extends SliverPersistentHeaderDelegate {
  new({
    required this.bar,
    required this.style,
    required this.back,
    required this.toolbar,
    required this.minExtent,
    required this.extra,
    required this.stretch,
  });

  final CAppBar bar;
  final CAppBarStyle style;
  final bool back;
  final double toolbar;
  final double extra;
  final bool stretch;
  @override
  final double minExtent;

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
  ) => LayoutBuilder(
    builder: (context, constraints) => content(
      context,
      constraints.maxHeight - minExtent,
      overlap: shrinkOffset > extra || overlapsContent,
    ),
  );

  Widget content(BuildContext context, double space, {required bool overlap}) {
    final expanded = (space / extra).clamp(0.0, 1.0);
    final direction = Directionality.of(context);
    final leading =
        bar.leading ??
        (back
            ? CButton.icon(
                variant: .ghost,
                style: CButtonStyle(foreground: style.foreground, iconSize: 28),
                icon: RotatedBox(
                  quarterTurns: direction == TextDirection.ltr ? 1 : 3,
                  child: const GlyphIcon(Glyph.chevron),
                ),
                semanticLabel: bar.semanticLabel,
                onPressed: () => Navigator.maybePop(context),
              )
            : null);
    final titleStyle = TextStyle.lerp(
      style.titleStyle,
      style.largeTitleStyle,
      expanded,
    )!;
    return BarSurface(
      overlap: overlap,
      color: style.background!,
      child: SafeArea(
        bottom: false,
        child: IconTheme.merge(
          data: IconThemeData(color: style.foreground, size: 22),
          child: CustomMultiChildLayout(
            delegate: _Layout(direction, toolbar, expanded, extra),
            children: [
              if (leading != null) LayoutId(id: _Slot.leading, child: leading),
              LayoutId(
                id: _Slot.title,
                child: Semantics(
                  header: true,
                  namesRoute: true,
                  child: DefaultTextStyle(
                    style: titleStyle.copyWith(color: style.foreground),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: Transform.scale(
                      scale: 1 + ((space - extra) / 700).clamp(0, .08),
                      alignment: AlignmentDirectional.centerStart,
                      child: bar.title,
                    ),
                  ),
                ),
              ),
              if (bar.actions.isNotEmpty)
                LayoutId(
                  id: _Slot.actions,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final action in bar.actions) Flexible(child: action),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_Header oldDelegate) =>
      bar != oldDelegate.bar ||
      style != oldDelegate.style ||
      back != oldDelegate.back ||
      minExtent != oldDelegate.minExtent ||
      toolbar != oldDelegate.toolbar ||
      extra != oldDelegate.extra ||
      stretch != oldDelegate.stretch;
}

enum _Slot { leading, title, actions }

class _Layout extends MultiChildLayoutDelegate {
  new(this.direction, this.toolbar, this.expanded, this.extra);

  final double extra;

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
    final edge = ((expanded - .68) / .32).clamp(0.0, 1.0);
    final start = lerpDouble(leading + 10, 20, edge)!;
    final end = lerpDouble(actions + 10, 20, edge)!;
    final child = layoutChild(
      _Slot.title,
      BoxConstraints(
        maxWidth: math.max(0, size.width - start - end),
        maxHeight: size.height,
      ),
    );
    final center = math.max(
      start,
      math.min((size.width - child.width) / 2, size.width - end - child.width),
    );
    final y = lerpDouble((toolbar - child.height) / 2, toolbar + 8, expanded)!;
    place(
      _Slot.title,
      child,
      lerpDouble(center, start, expanded)!,
      y + math.max(0, size.height - toolbar - extra),
    );
  }

  @override
  bool shouldRelayout(_Layout oldDelegate) =>
      direction != oldDelegate.direction ||
      toolbar != oldDelegate.toolbar ||
      expanded != oldDelegate.expanded ||
      extra != oldDelegate.extra;
}
