import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/app_bar.dart';
import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/drawer.dart';
import 'package:camber/src/components/navigation_bar.dart';
import 'package:camber/src/components/refresh.dart';
import 'package:camber/src/components/responsive.dart';
import 'package:camber/src/components/sidebar.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/transition.dart';
import 'package:camber/src/primitives/app_bar_header.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/page_column.dart';
import 'package:camber/src/primitives/page_scroll.dart';
import 'package:camber/src/primitives/reveal.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Where an adaptive scaffold places navigation.
enum CNavigation {
  /// A bottom navigation bar.
  bottom,

  /// An icon-only sidebar.
  collapsed,

  /// A sidebar with labels.
  sidebar,

  /// A button that opens a drawer.
  drawer,
}

/// The look of a [CScaffold].
@immutable
class CScaffoldStyle extends CStyle<CScaffoldStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.padding,
    this.spacing,
    this.maxWidth,
    this.motion,
  });

  /// The color behind the page and its bars.
  final CColor? background;

  /// The space around the content. By default 20 at the sides, 32 on wide
  /// screens, and 16 above and below.
  final EdgeInsetsGeometry? padding;

  /// The space between children. 16 by default.
  final double? spacing;

  /// The content stays centered and this wide on large screens. 640 by
  /// default. [double.infinity] turns it off.
  final double? maxWidth;

  /// How bars and floating actions come and go.
  final CSpring? motion;

  @override
  CScaffoldStyle merge(CScaffoldStyle closer) => CScaffoldStyle(
    background: closer.background ?? background,
    padding: closer.padding ?? padding,
    spacing: closer.spacing ?? spacing,
    maxWidth: closer.maxWidth ?? maxWidth,
    motion: closer.motion ?? motion,
  );

  @override
  List<Object?> get props => [background, padding, spacing, maxWidth, motion];
}

/// A page. It takes care of the bars, scrolling, safe areas, keyboard, padding
/// and spacing.
///
/// ```dart
/// CScaffold(
///   title: 'Profile',
///   footer: CButton('Save', onPressed: save),
///   children: [avatar, name, email],
/// );
/// ```
///
/// There are four kinds of pages. They share everything except the content:
///
/// * [CScaffold.new] for a few widgets, such as a form or settings.
/// * [CScaffold.list] for many rows of the same kind.
/// * [CScaffold.slivers] for a mix of lists, grids and sticky headers.
/// * [CScaffold.custom] for anything else, such as a map, or an app with a
///   bottom bar whose sections have scaffolds of their own.
///
/// What you get without asking: a large title that folds into the bar, a back
/// button when there is a page to go back to, content that scrolls behind
/// blurred bars, a rail instead of a bottom bar on wide screens, and a tap on
/// the status bar or the current destination that scrolls to the top.
class CScaffold extends StatefulWidget {
  /// Creates a page from a few [children], below each other.
  ///
  /// The page scrolls when they don't fit. When they do, `Expanded` and
  /// `Spacer` fill the rest of the screen, and [align] says where they go.
  /// Children are as wide as the page. Wrap one in [Center] or [Align] to keep
  /// its own width, or in [CBleed] to reach the edges of the screen.
  const new({
    required List<Widget> this.children,
    this.title,
    this.leading,
    this.actions = const [],
    this.appBar,
    this.bottomBar,
    this.footer,
    this.floating,
    this.onRefresh,
    this.refreshController,
    this.controller,
    this.align = MainAxisAlignment.start,
    this.padding,
    this.spacing,
    this.hideBarsOnScroll = false,
    this.resizeToAvoidBottomInset = true,
    this.style,
    super.key,
  }) : itemCount = null,
       itemBuilder = null,
       empty = null,
       header = null,
       listFooter = null,
       onLoadMore = null,
       hasMore = false,
       loadMoreThreshold = 0,
       slivers = null,
       child = null,
       assert(title == null || appBar == null, 'Use title or appBar.');

  /// Creates a page with any number of rows. Only visible ones are built.
  ///
  /// It shows [empty] in the middle of the page while there are none.
  const new list({
    required int this.itemCount,
    required NullableIndexedWidgetBuilder this.itemBuilder,
    this.empty,
    this.header,
    this.listFooter,
    this.onLoadMore,
    this.hasMore = true,
    this.loadMoreThreshold = 240,
    this.title,
    this.leading,
    this.actions = const [],
    this.appBar,
    this.bottomBar,
    this.footer,
    this.floating,
    this.onRefresh,
    this.refreshController,
    this.controller,
    this.padding,
    this.spacing,
    this.hideBarsOnScroll = false,
    this.resizeToAvoidBottomInset = true,
    this.style,
    super.key,
  }) : children = null,
       assert(loadMoreThreshold >= 0, 'Use a nonnegative threshold.'),
       align = MainAxisAlignment.center,
       slivers = null,
       child = null,
       assert(title == null || appBar == null, 'Use title or appBar.');

  /// Creates a page from [slivers].
  ///
  /// They get the same padding and spacing as other pages. Wrap a sliver in
  /// [CBleed] to reach the edges of the screen. Pinned slivers stop below the
  /// app bar.
  const new slivers({
    required List<Widget> this.slivers,
    this.title,
    this.leading,
    this.actions = const [],
    this.appBar,
    this.bottomBar,
    this.footer,
    this.floating,
    this.onRefresh,
    this.refreshController,
    this.controller,
    this.padding,
    this.spacing,
    this.hideBarsOnScroll = false,
    this.resizeToAvoidBottomInset = true,
    this.style,
    super.key,
  }) : children = null,
       align = MainAxisAlignment.start,
       itemCount = null,
       itemBuilder = null,
       empty = null,
       header = null,
       listFooter = null,
       onLoadMore = null,
       hasMore = false,
       loadMoreThreshold = 0,
       child = null,
       assert(title == null || appBar == null, 'Use title or appBar.');

  /// Creates a page around any [child], without scrolling or padding.
  ///
  /// The child fills the screen, behind the bars. A [ListView] in it makes
  /// room for them by itself, and [SafeArea] does so for anything else.
  const new custom({
    required Widget this.child,
    this.title,
    this.leading,
    this.actions = const [],
    this.appBar,
    this.bottomBar,
    this.footer,
    this.floating,
    this.hideBarsOnScroll = false,
    this.resizeToAvoidBottomInset = true,
    this.style,
    super.key,
  }) : children = null,
       align = MainAxisAlignment.start,
       itemCount = null,
       itemBuilder = null,
       empty = null,
       header = null,
       listFooter = null,
       onLoadMore = null,
       hasMore = false,
       loadMoreThreshold = 0,
       slivers = null,
       onRefresh = null,
       refreshController = null,
       controller = null,
       padding = null,
       spacing = null,
       assert(title == null || appBar == null, 'Use title or appBar.');

  /// Keeps [body] mounted as navigation moves between the bottom and side.
  /// Use two to five destinations when any range uses a bottom bar.
  static CScaffold adaptive<T extends Object>({
    required T value,
    required ValueChanged<T> onChanged,
    required List<CDestination<T>> destinations,
    required Widget body,
    CResponsive<CNavigation> navigation = const CResponsive(
      sm: CNavigation.bottom,
      md: CNavigation.collapsed,
      lg: CNavigation.sidebar,
    ),
    Key? key,
  }) => CScaffold.custom(
    key: key,
    child: CLayoutBuilder(
      builder: (context, layout) {
        final mode = navigation.resolve(layout.size);
        final drawer = mode == CNavigation.drawer;
        final bottom = mode == CNavigation.bottom;
        Widget sidebar({required ValueChanged<T> select}) => CSidebar<T>(
          value: value,
          onChanged: select,
          collapsed: mode == CNavigation.collapsed,
          groups: [CSidebarGroup<T>(destinations)],
        );
        return SafeArea(
          top: false,
          bottom: false,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!bottom && !drawer)
                sidebar(select: onChanged)
              else
                const SizedBox.shrink(),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (drawer)
                      SafeArea(
                        bottom: false,
                        child: Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: CButton.icon(
                            const GlyphIcon(Glyph.more, size: 22),
                            label: CLabels.of(context).more,
                            onPressed: () => unawaited(
                              CDrawer.show<void>(
                                context,
                                builder: (overlay) => sidebar(
                                  select: (next) {
                                    Navigator.of(overlay).pop();
                                    onChanged(next);
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(),
                    Expanded(
                      child: SafeArea(
                        top: !drawer,
                        bottom: !bottom,
                        child: CLayoutBuilder(builder: (_, _) => body),
                      ),
                    ),
                    if (bottom)
                      CNavigationBar<T>(
                        value: value,
                        onChanged: onChanged,
                        destinations: destinations,
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    ),
  );

  /// The content, from top to bottom.
  final List<Widget>? children;

  /// The number of rows.
  final int? itemCount;

  /// Builds one row.
  final NullableIndexedWidgetBuilder? itemBuilder;

  /// Shown when [itemCount] is 0.
  final Widget? empty;

  /// Scrolls above the first row, even on an empty list.
  final Widget? header;

  /// Scrolls after the last row. Use [footer] for an action that stays put.
  final Widget? listFooter;

  /// Fetch the next page and update [itemCount] before completing.
  ///
  /// Only one request runs at a time. A short page can trigger another load
  /// after new rows arrive. If the count stays the same, leave and re-enter
  /// the threshold or toggle [hasMore] off and on to retry.
  final Future<void> Function()? onLoadMore;

  /// Whether [onLoadMore] can request another page.
  final bool hasMore;

  /// Request more rows within this many logical pixels of the end.
  final double loadMoreThreshold;

  /// The content as slivers.
  final List<Widget>? slivers;

  /// Fills the page.
  final Widget? child;

  /// The title of the page. Short for an [appBar] with only a title,
  /// [leading] and [actions].
  final String? title;

  /// Replaces the automatic back button next to [title].
  final Widget? leading;

  /// Controls next to [title].
  final List<Widget> actions;

  /// The top bar, for more control than [title] gives.
  final CAppBar? appBar;

  /// Usually a [CNavigationBar], which moves to a rail at the leading edge
  /// from 720 logical pixels wide. It goes behind the keyboard.
  final Widget? bottomBar;

  /// Stays at the bottom of the page, above the keyboard. For the main action
  /// of a page.
  final Widget? footer;

  /// Floats above the end of the page.
  final Widget? floating;

  /// Adds pull to refresh.
  final Future<void> Function()? onRefresh;

  /// Refreshes from code, such as a button. Needs [onRefresh].
  final CRefreshController? refreshController;

  /// Controls the scroll position of the page.
  final ScrollController? controller;

  /// Where the content goes on a page it doesn't fill.
  final MainAxisAlignment align;

  /// Replaces the padding of [style].
  final EdgeInsetsGeometry? padding;

  /// Replaces the spacing of [style].
  final double? spacing;

  /// Whether the bars make room while scrolling down. They come back when
  /// scrolling up.
  final bool hideBarsOnScroll;

  /// Whether the page gets shorter to make room for the keyboard. Otherwise,
  /// the keyboard covers the end of it.
  final bool resizeToAvoidBottomInset;

  /// Changes the look of this page only.
  final CScaffoldStyle? style;

  @override
  State<CScaffold> createState() => _CScaffoldState();
}

/// Where the page is scrolled to.
typedef _Scroll = ({double pixels, double before, double after});

class _CScaffoldState extends State<CScaffold>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  final _scroll = ValueNotifier<_Scroll>((pixels: 0, before: 0, after: 0));
  final GlobalKey _body = GlobalKey();

  /// 1 while the bars are there, 0 while they are hidden.
  late final _shown = AnimationController.unbounded(vsync: this, value: 1);
  bool _hidden = false;
  double _travel = 0;

  /// How much taller the open app bar is than the folded one.
  double _extra = 0;
  bool _snapping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPage();
  }

  @override
  void didUpdateWidget(CScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.hideBarsOnScroll) _hide(false);
    if (oldWidget.itemCount != widget.itemCount ||
        oldWidget.hasMore != widget.hasMore ||
        (oldWidget.onLoadMore == null) != (widget.onLoadMore == null) ||
        oldWidget.loadMoreThreshold != widget.loadMoreThreshold) {
      _requestedCount = null;
      _checkPage();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _scroll.dispose();
    _shown.dispose();
    super.dispose();
  }

  @override
  void handleStatusBarTap() {
    if (ModalRoute.of(context)?.isCurrent ?? true) _scrollToTop();
  }

  /// Finds the list in view. The page may hold several, such as one for each
  /// section of an app, with only one of them on screen.
  ScrollPosition? _findScroll() {
    ScrollPosition? found;
    void visit(Element element) {
      if (found != null) return;
      if (!TickerMode.getValuesNotifier(element).value.enabled) return;
      if (element is StatefulElement && element.state is ScrollableState) {
        final position = (element.state as ScrollableState).position;
        if (position.axis == Axis.vertical) {
          found = position;
          return;
        }
      }
      element.visitChildren(visit);
    }

    _body.currentContext?.visitChildElements(visit);
    return found;
  }

  bool _checking = false;
  bool _loading = false;
  bool _refreshing = false;
  int? _requestedCount;

  // Scroll metrics can change during layout. Check the final position once
  // per frame, including when the first batch does not fill the viewport.
  void _checkPage() {
    if (_checking ||
        _loading ||
        _refreshing ||
        !widget.hasMore ||
        widget.onLoadMore == null) {
      return;
    }
    _checking = true;
    unawaited(_loadPage());
  }

  Future<void> _loadPage() async {
    await WidgetsBinding.instance.endOfFrame;
    _checking = false;
    if (!mounted || _refreshing || !widget.hasMore) return;
    final load = widget.onLoadMore;
    if (load == null) return;
    final position = _findScroll();
    if (position == null || !position.hasContentDimensions) return;
    if (position.extentAfter > widget.loadMoreThreshold) {
      _requestedCount = null;
      return;
    }
    if (_requestedCount == widget.itemCount) return;
    _requestedCount = widget.itemCount;
    _loading = true;
    try {
      await load();
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while loading more rows'),
        ),
      );
    } finally {
      _loading = false;
      if (mounted && widget.itemCount != _requestedCount) _checkPage();
    }
  }

  Future<void> _refresh() async {
    _refreshing = true;
    try {
      await widget.onRefresh!();
    } finally {
      _refreshing = false;
      _requestedCount = null;
      if (mounted) _checkPage();
    }
  }

  void _scrollToTop() {
    final position = _findScroll();
    if (position == null || !position.hasContentDimensions) return;
    _animateTo(position, position.minScrollExtent);
  }

  void _animateTo(ScrollPosition position, double target) {
    if (stillOf(context)) {
      position.jumpTo(target);
    } else {
      unawaited(
        position.animateTo(
          target,
          duration: const Duration(milliseconds: 320),
          curve: Curves.easeOutCubic,
        ),
      );
    }
  }

  void _hide(bool hidden) {
    if (_hidden == hidden) return;
    _hidden = hidden;
    _shown.springTo(context, hidden ? 0 : 1, spring: _motion);
  }

  CSpring get _motion => _style.motion!;

  CScaffoldStyle get _style {
    final theme = CTheme.of(context);
    return theme.style(
      CScaffoldStyle(
        background: .background,
        padding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width < 600 ? 20 : 32,
          vertical: 16,
        ),
        spacing: 16,
        maxWidth: 640,
        motion: CSpring.move,
      ),
      widget.style,
      const [],
      CScaffoldStyle(padding: widget.padding, spacing: widget.spacing),
    );
  }

  bool _update(ScrollMetrics metrics, int depth) {
    if (depth != 0 || metrics.axis != Axis.vertical) return false;
    if (metrics.extentAfter <= widget.loadMoreThreshold &&
        _requestedCount != widget.itemCount) {
      _checkPage();
    }
    final up = metrics.axisDirection == AxisDirection.up;
    _scroll.value = (
      // A list that starts at the bottom has nothing to open the title for.
      pixels: up ? double.infinity : metrics.pixels - metrics.minScrollExtent,
      before: up ? metrics.extentAfter : metrics.extentBefore,
      after: up ? metrics.extentBefore : metrics.extentAfter,
    );
    return false;
  }

  bool _scrolled(ScrollNotification event) {
    final metrics = event.metrics;
    if (event.depth != 0 || metrics.axis != Axis.vertical) return false;
    if (event is ScrollUpdateNotification) {
      // A loading footer can change the extent without the user moving.
      // Only scrolling away should rearm a request that added no rows.
      if (!_loading && metrics.extentAfter > widget.loadMoreThreshold) {
        _requestedCount = null;
      }
      _update(metrics, event.depth);
      if (widget.hideBarsOnScroll) _follow(event.scrollDelta ?? 0);
    }
    if (event is ScrollEndNotification) _snap(event);
    return false;
  }

  /// Hides the bars on the way down and brings them back on the way up.
  void _follow(double delta) {
    if (_travel.sign != delta.sign) _travel = 0;
    _travel += delta;
    final scroll = _scroll.value;
    if (scroll.pixels <= _extra || scroll.after <= 0) {
      _hide(false);
    } else if (_travel.abs() > 12) {
      _hide(_travel > 0);
    }
  }

  /// Never leaves the title half open.
  void _snap(ScrollEndNotification event) {
    final pixels = _scroll.value.pixels;
    if (_snapping || pixels <= .5 || pixels >= _extra - .5) return;
    if (event.metrics.extentTotal - event.metrics.viewportDimension < _extra) {
      return;
    }
    final context = event.context;
    final position = context == null
        ? null
        : Scrollable.maybeOf(context)?.position;
    if (position == null) return;
    _snapping = true;
    // The position is still finishing the scroll that just ended.
    scheduleMicrotask(() {
      _snapping = false;
      if (!mounted || position.isScrollingNotifier.value) return;
      _animateTo(
        position,
        position.minScrollExtent + (pixels < _extra / 2 ? 0 : _extra),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final style = _style;
    final color = style.background!.or(.background).of(context);
    final media = MediaQuery.of(context);
    final resize = widget.resizeToAvoidBottomInset;
    final keyboard = resize ? media.viewInsets.bottom : 0.0;
    final bar =
        widget.appBar ??
        (widget.title == null
            ? null
            : CAppBar(
                widget.title!,
                leading: widget.leading,
                actions: widget.actions,
              ));
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: _systemBars(_isDark(color)),
      child: ColoredBox(
        color: color,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final navigation = widget.bottomBar;
            final rail =
                navigation is CNavigationBar && constraints.maxWidth >= 720;
            final rtl = Directionality.of(context) == TextDirection.rtl;
            final side = rail
                ? 96 + (rtl ? media.padding.right : media.padding.left)
                : 0.0;
            final page = media
                .removeViewInsets(removeBottom: resize)
                .removePadding(
                  removeLeft: rail && !rtl,
                  removeRight: rail && rtl,
                );
            final width = constraints.maxWidth - side;
            final padding = widget.child == null
                ? _padding(context, style, page, width)
                : page.padding.copyWith(top: 0, bottom: 0);
            return MediaQuery(
              data: page,
              child: Stack(
                children: [
                  PositionedDirectional(
                    top: 0,
                    bottom: 0,
                    start: side,
                    end: 0,
                    child: _page(
                      context,
                      bar: bar,
                      navigation: rail ? null : navigation,
                      keyboard: keyboard,
                      page: page,
                      padding: padding,
                      style: style,
                    ),
                  ),
                  if (rail)
                    PositionedDirectional(
                      start: 0,
                      top: 0,
                      bottom: 0,
                      width: side,
                      child: MediaQuery(
                        // A notch on the other side is not its concern.
                        data: media.removePadding(
                          removeLeft: rtl,
                          removeRight: !rtl,
                        ),
                        child: BarScope(
                          overlap: false,
                          rail: true,
                          color: color,
                          scrollToTop: _scrollToTop,
                          child: navigation,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// The padding of the content, which also keeps it in the middle of wide
  /// screens and clear of a notch at the side.
  EdgeInsets _padding(
    BuildContext context,
    CScaffoldStyle style,
    MediaQueryData media,
    double width,
  ) {
    final padding = style.padding!.resolve(Directionality.of(context));
    final spare = (width - media.padding.horizontal - style.maxWidth!) / 2;
    return padding.copyWith(
      left: math.max(padding.left, spare) + media.padding.left,
      right: math.max(padding.right, spare) + media.padding.right,
    );
  }

  Widget _page(
    BuildContext context, {
    required CAppBar? bar,
    required Widget? navigation,
    required double keyboard,
    required MediaQueryData page,
    required EdgeInsets padding,
    required CScaffoldStyle style,
  }) {
    final color = style.background!.or(.background).of(context);
    final custom = widget.child != null;
    // A custom page may not even scroll, so its title only opens on request.
    final large =
        bar != null &&
        (bar.cover != null ||
            bar.size == CTitleSize.large ||
            bar.size == CTitleSize.auto &&
                !custom &&
                !(ModalRoute.canPopOf(context) ?? false));
    final rtl = Directionality.of(context) == TextDirection.rtl;
    // What sits in the bars lines up with the content. It keeps its distance
    // to the edge when the content has none, such as rows that fill the page.
    final margin = padding.copyWith(
      left: math.max(padding.left, page.padding.left + 20),
      right: math.max(padding.right, page.padding.right + 20),
    );
    final header = bar == null
        ? null
        : BarScope(
            overlap: false,
            color: color,
            child: AppBarHost(
              builder: (context) => _appBar(
                AppBarHeader.of(
                  context,
                  bar,
                  large: large,
                  // The bar already leaves room for a notch.
                  edge: rtl
                      ? margin.right - page.padding.right
                      : margin.left - page.padding.left,
                ),
                margin,
              ),
              child: bar,
            ),
          );
    if (bar == null) _extra = 0;

    // The keyboard slides over the bar. Once it covers it, the bar is hidden.
    final covered = keyboard > 160;
    final footer = widget.footer;
    final reveal = CTransition(spring: style.motion!);
    final footerBar = CReveal(
      visible: footer != null,
      transition: reveal,
      child: footer == null
          ? null
          : ValueListenableBuilder(
              valueListenable: _scroll,
              builder: (context, scroll, child) => BarSurface(
                overlap: scroll.after > .5,
                bottom: true,
                color: color,
                child: child!,
              ),
              child: Padding(
                padding: margin.copyWith(
                  top: 12,
                  bottom: 12 + (navigation == null ? page.padding.bottom : 0),
                ),
                child: footer,
              ),
            ),
    );
    final navigationBar = CReveal(
      visible: navigation != null,
      transition: reveal,
      child: navigation == null
          ? null
          : ValueListenableBuilder(
              valueListenable: _scroll,
              builder: (context, scroll, child) => BarScope(
                overlap: footer == null && scroll.after > .5,
                color: color,
                scrollToTop: _scrollToTop,
                child: child!,
              ),
              child: navigation,
            ),
    );

    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (event) => _update(event.metrics, event.depth),
      child: NotificationListener<ScrollNotification>(
        onNotification: _scrolled,
        child: CustomMultiChildLayout(
          delegate: _Frame(
            keyboard: keyboard,
            safeBottom: page.padding.bottom,
            safeEnd: rtl ? page.padding.left : page.padding.right,
            rtl: rtl,
            shown: _shown,
            // With a footer, only the top bar can hide.
            hideBottom: footer == null,
            safeTop: page.padding.top,
            space: () => _space,
            extra: () => _extra,
          ),
          children: [
            LayoutId(
              id: _Slot.body,
              child: LayoutBuilder(
                key: _body,
                builder: (context, constraints) {
                  final insets = constraints as _BodyConstraints;
                  return MediaQuery(
                    data: page.copyWith(
                      padding: page.padding.copyWith(
                        top: insets.top,
                        bottom: insets.bottom,
                      ),
                    ),
                    child: BarScope(
                      overlap: false,
                      color: color,
                      child: _content(context, insets, padding, style),
                    ),
                  );
                },
              ),
            ),
            if (header != null) LayoutId(id: _Slot.top, child: header),
            LayoutId(
              id: _Slot.navigation,
              // It keeps its state for when the keyboard is gone.
              child: Offstage(offstage: covered, child: navigationBar),
            ),
            LayoutId(id: _Slot.footer, child: footerBar),
            LayoutId(
              id: _Slot.floating,
              child: CReveal(
                visible: widget.floating != null,
                keepSpace: true,
                transition: const CTransition(
                  opacity: 0,
                  scale: .6,
                  spring: CSpring.pop,
                ),
                child: widget.floating,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// How much taller the app bar is than folded, at the current position.
  double get _space {
    final space = _extra - _scroll.value.pixels;
    // The refresh indicator needs the space below the bar for itself.
    final stretches = widget.onRefresh == null && !stillOf(context);
    return space.clamp(0, _extra == 0 || !stretches ? _extra : double.infinity);
  }

  Widget _appBar(AppBarHeader header, EdgeInsets margin) {
    _extra = header.extra;
    final bottom = header.bar.bottom;
    return AnimatedBuilder(
      animation: Listenable.merge([_scroll, _shown]),
      builder: (context, below) {
        final space = _space;
        final overlap = _scroll.value.pixels > header.extra + .5;
        Widget top({required bool overlap}) => SizedBox(
          height: header.minExtent + space,
          child: header.content(
            context,
            space,
            overlap: overlap,
            shown: _shown.value,
          ),
        );
        // Tapping the bar must not reach what scrolls behind it.
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: _statusBar(header, space),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTap: () {},
            child: below == null
                ? top(overlap: overlap)
                : BarSurface(
                    overlap: overlap,
                    color: header.background,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        BarBackground(child: top(overlap: false)),
                        Opacity(
                          opacity: _shown.value.clamp(0, 1),
                          child: below,
                        ),
                      ],
                    ),
                  ),
          ),
        );
      },
      child: bottom == null
          ? null
          : Padding(
              padding: margin.copyWith(top: 4, bottom: 10),
              child: bottom,
            ),
    );
  }

  /// Light icons over a cover, and otherwise what is readable on the bar.
  // A see-through page is as dark as what is most likely behind it.
  bool _isDark(Color color) =>
      Color.alphaBlend(
        color,
        CTheme.of(context).colors.background,
      ).computeLuminance() <
      .4;

  SystemUiOverlayStyle _statusBar(AppBarHeader header, double space) {
    final light =
        header.bar.cover != null && space > header.extra * .4 ||
        _isDark(header.background);
    return _systemBars(light);
  }

  SystemUiOverlayStyle _systemBars(bool light) =>
      (light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(
        statusBarColor: const Color(0x00000000),
        systemNavigationBarColor: const Color(0x00000000),
        systemNavigationBarIconBrightness: light
            ? Brightness.light
            : Brightness.dark,
        systemNavigationBarContrastEnforced: false,
      );

  Widget _content(
    BuildContext context,
    _BodyConstraints insets,
    EdgeInsets padding,
    CScaffoldStyle style,
  ) {
    final child = widget.child;
    if (child != null) return child;
    final spacing = style.spacing!;
    final sides = EdgeInsets.only(left: padding.left, right: padding.right);
    final empty = widget.itemCount == 0;
    final framed = widget.header != null || widget.listFooter != null;
    final children =
        widget.children ?? (empty && !framed ? [?widget.empty] : null);
    final slivers =
        widget.slivers ??
        [
          if (widget.header case final header?)
            SliverToBoxAdapter(child: header),
          if (empty && widget.empty != null)
            SliverToBoxAdapter(child: widget.empty)
          else if (!empty && widget.itemBuilder != null)
            SliverList.separated(
              itemCount: widget.itemCount,
              itemBuilder: widget.itemBuilder!,
              separatorBuilder: (_, _) => SizedBox(height: spacing),
            ),
          if (widget.listFooter case final footer?)
            SliverToBoxAdapter(child: footer),
        ];
    // The page has made room for the bars and safe areas already, so a
    // `SafeArea` or `ListView` inside of it must not do it again.
    final scroll = Builder(
      builder: (context) => MediaQuery.removePadding(
        context: context,
        removeTop: true,
        removeBottom: true,
        removeLeft: true,
        removeRight: true,
        child: PageScroll(
          controller: widget.controller,
          top: insets.top,
          pinnedTop: insets.top - _extra,
          bottom: insets.bottom,
          slivers: [
            if (children != null)
              SliverToBoxAdapter(
                child: PageColumn(
                  minHeight: math.max(
                    0,
                    insets.maxHeight - insets.top - insets.bottom,
                  ),
                  padding: padding,
                  spacing: spacing,
                  align: widget.align,
                  children: children,
                ),
              )
            else ...[
              SliverToBoxAdapter(child: SizedBox(height: padding.top)),
              for (final (index, sliver) in slivers.indexed) ...[
                if (index > 0)
                  SliverToBoxAdapter(child: SizedBox(height: spacing)),
                if (sliver is CBleed)
                  sliver.child
                else
                  SliverPadding(padding: sides, sliver: sliver),
              ],
              SliverToBoxAdapter(child: SizedBox(height: padding.bottom)),
            ],
          ],
        ),
      ),
    );
    final onRefresh = widget.onRefresh;
    return onRefresh == null
        ? scroll
        : CRefresh(
            onRefresh: _refresh,
            controller: widget.refreshController,
            // Below the bar of the page, not behind it.
            edgeOffset: insets.top,
            child: scroll,
          );
  }
}

enum _Slot { body, top, navigation, footer, floating }

/// Tells the page how much of it the bars cover.
class _BodyConstraints extends BoxConstraints {
  new({required Size size, required this.top, required this.bottom})
    : super.tightFor(width: size.width, height: size.height);

  final double top;
  final double bottom;

  @override
  bool operator ==(Object other) =>
      super == other &&
      other is _BodyConstraints &&
      // The bar folds in fractions of a pixel, which must not add up to a new
      // layout of the page.
      (other.top - top).abs() < .01 &&
      (other.bottom - bottom).abs() < .01;

  @override
  // ignore: unnecessary_overrides, the insets are only compared roughly.
  int get hashCode => super.hashCode;
}

class _Frame extends MultiChildLayoutDelegate {
  new({
    required this.keyboard,
    required this.safeTop,
    required this.safeBottom,
    required this.safeEnd,
    required this.rtl,
    required this.shown,
    required this.hideBottom,
    required this.space,
    required this.extra,
  }) : super(relayout: shown);

  final double keyboard;
  final double safeTop;
  final double safeBottom;
  final double safeEnd;
  final bool rtl;
  final Animation<double> shown;
  final bool hideBottom;
  final ValueGetter<double> space;
  final ValueGetter<double> extra;

  @override
  void performLayout(Size size) {
    final loose = BoxConstraints(
      minWidth: size.width,
      maxWidth: size.width,
      maxHeight: size.height,
    );
    final hidden = 1 - shown.value.clamp(0.0, 1.0);

    var top = safeTop;
    if (hasChild(_Slot.top)) {
      final bar = layoutChild(_Slot.top, loose);
      // The page always makes room for the open bar, however far it folded.
      top = bar.height - space() + extra();
      // The part behind the status bar stays, so that the clock is readable.
      positionChild(
        _Slot.top,
        Offset(0, -hidden * (bar.height - space() - safeTop)),
      );
    }

    final navigation = hasChild(_Slot.navigation)
        ? layoutChild(_Slot.navigation, loose).height
        : 0.0;
    final slide = hideBottom ? hidden * navigation : 0.0;
    if (hasChild(_Slot.navigation)) {
      positionChild(
        _Slot.navigation,
        Offset(0, size.height - navigation + slide),
      );
    }

    // The keyboard slides over the navigation, and then lifts the footer.
    final floor = math.max(keyboard, navigation);
    final footer = layoutChild(_Slot.footer, loose).height;
    positionChild(_Slot.footer, Offset(0, size.height - floor - footer));

    final covered = math.max(floor + footer, safeBottom);
    layoutChild(
      _Slot.body,
      _BodyConstraints(
        size: Size(size.width, math.max(0, size.height - keyboard)),
        top: top,
        bottom: math.max(0, covered - keyboard),
      ),
    );
    positionChild(_Slot.body, Offset.zero);

    final floating = layoutChild(_Slot.floating, BoxConstraints.loose(size));
    final right = 16 + safeEnd;
    // Follows a hiding bar, but not into the unsafe area.
    final rest = math.max(covered - slide, math.max(keyboard, safeBottom));
    positionChild(
      _Slot.floating,
      Offset(
        rtl ? right : size.width - floating.width - right,
        size.height - rest - floating.height - 16,
      ),
    );
  }

  @override
  bool shouldRelayout(_Frame oldDelegate) =>
      keyboard != oldDelegate.keyboard ||
      safeTop != oldDelegate.safeTop ||
      safeBottom != oldDelegate.safeBottom ||
      safeEnd != oldDelegate.safeEnd ||
      rtl != oldDelegate.rtl ||
      hideBottom != oldDelegate.hideBottom;
}
