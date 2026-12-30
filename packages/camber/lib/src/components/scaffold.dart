import 'package:camber/src/components/app_bar.dart';
import 'package:camber/src/components/navigation_bar.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CScaffold].
@immutable
class CScaffoldStyle extends CStyle<CScaffoldStyle> {
  /// Creates a partial style.
  const new({this.background});

  /// The color behind the page and its bars.
  final Color? background;

  @override
  CScaffoldStyle merge(CScaffoldStyle? other) =>
      other?.background == null ? this : other!;

  @override
  List<Object?> get props => [background];
}

/// A page that lets content scroll behind its bars.
///
/// A [ListView] reads the bar heights from [MediaQuery] automatically. Wrap
/// static content in [SafeArea]. For a [CustomScrollView], use [SliverSafeArea]
/// around the list, with `top: false` after a [CAppBar.sliver].
///
/// ```dart
/// CScaffold(
///   appBar: const CAppBar(title: Text('Inbox')),
///   body: ListView(children: messages),
///   bottomBar: CNavigationBar(
///     value: section,
///     onChanged: select,
///     destinations: folders,
///   ),
/// );
/// ```
@optionalTypeArgs
class CScaffold<T> extends StatefulWidget {
  /// Creates a page that resizes above the keyboard.
  const new({
    required this.body,
    this.appBar,
    this.bottomBar,
    this.style,
    super.key,
  });

  /// A fixed top bar. Put a collapsing bar in the [body] instead.
  final CAppBar? appBar;

  /// The content of the page.
  final Widget body;

  /// Moves to a rail at the leading edge from 720 logical pixels wide.
  /// The bottom bar hides while the keyboard is open.
  final CNavigationBar<T>? bottomBar;

  /// Changes the look of this page only.
  final CScaffoldStyle? style;

  @override
  State<CScaffold<T>> createState() => _CScaffoldState<T>();
}

class _CScaffoldState<T> extends State<CScaffold<T>> {
  bool _top = false;
  bool _bottom = false;

  bool _scroll(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    final reverse = metrics.axisDirection == AxisDirection.up;
    final top = (reverse ? metrics.extentAfter : metrics.extentBefore) > 0;
    final bottom = (reverse ? metrics.extentBefore : metrics.extentAfter) > 0;
    if (top != _top || bottom != _bottom) {
      setState(() {
        _top = top;
        _bottom = bottom;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.resolveStyle(
      CScaffoldStyle(background: theme.colors.background),
      style: widget.style,
    );
    final color = style.background!;
    final media = MediaQuery.of(context);
    final keyboard = media.viewInsets.bottom;
    final appBar = widget.appBar;
    final bar = widget.bottomBar;
    return ColoredBox(
      color: color,
      child: Padding(
        padding: EdgeInsets.only(bottom: keyboard),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final rail = bar != null && constraints.maxWidth >= 720;
            final bottom = bar != null && !rail && keyboard == 0;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final width = rail
                ? 96 + (rtl ? media.padding.right : media.padding.left)
                : 0.0;
            final page = media
                .removeViewInsets(removeBottom: true)
                .removePadding(
                  removeLeft: rail && !rtl,
                  removeRight: rail && rtl,
                );
            final padding = page.padding.copyWith(
              top:
                  page.padding.top +
                  (appBar != null ? toolbarHeight(context) : 0),
              bottom:
                  page.padding.bottom +
                  (bottom ? destinationHeight(context) : 0),
            );
            return Stack(
              fit: StackFit.expand,
              children: [
                PositionedDirectional(
                  top: 0,
                  bottom: 0,
                  start: width,
                  end: 0,
                  child: NotificationListener<ScrollMetricsNotification>(
                    onNotification: (n) => _scroll(n.metrics, n.depth),
                    child: NotificationListener<ScrollUpdateNotification>(
                      onNotification: (n) => _scroll(n.metrics, n.depth),
                      child: MediaQuery(
                        data: page.copyWith(padding: padding),
                        child: BarScope(
                          overlap: false,
                          color: color,
                          child: widget.body,
                        ),
                      ),
                    ),
                  ),
                ),
                if (appBar != null)
                  PositionedDirectional(
                    top: 0,
                    start: width,
                    end: 0,
                    child: MediaQuery(
                      data: page,
                      child: BarScope(
                        overlap: _top,
                        color: color,
                        child: appBar,
                      ),
                    ),
                  ),
                if (rail || bottom)
                  PositionedDirectional(
                    start: 0,
                    end: rail ? null : 0,
                    width: rail ? width : null,
                    top: rail ? 0 : null,
                    bottom: 0,
                    child: BarScope(
                      overlap: _bottom,
                      rail: rail,
                      color: color,
                      child: bar,
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
