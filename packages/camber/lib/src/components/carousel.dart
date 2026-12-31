import 'dart:async';

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

/// The look of a [CCarousel].
@immutable
class CCarouselStyle extends CStyle<CCarouselStyle> {
  /// Creates a partial style.
  const new({this.dot, this.arrow, this.gap});

  /// Each dot below the slides. It is `selected` for the visible one.
  final CPartStyle? dot;

  /// The buttons that a mouse makes appear.
  final CPartStyle? arrow;

  /// The space between slides.
  final double? gap;

  @override
  CCarouselStyle merge(CCarouselStyle closer) => CCarouselStyle(
    dot: CPartStyle.merge(dot, closer.dot),
    arrow: CPartStyle.merge(arrow, closer.arrow),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [dot, arrow, gap];
}

/// When a [CCarousel] shows the arrows at its sides.
enum CCarouselArrows {
  /// While a mouse is over it.
  hover,

  /// All the time.
  always,

  /// Not at all.
  never,
}

/// Moves a [CCarousel] from your code, and tells you when it moved.
class CCarouselController extends ChangeNotifier {
  _CCarouselState? _carousel;

  /// The slide that is shown, counted from 0.
  int get index => _carousel?._index ?? 0;

  /// Goes to a slide.
  void goTo(int index) => _carousel?._select(index);

  /// Goes to the next slide, if there is one.
  void next() => _carousel?._move(1);

  /// Goes back to the previous slide, if there is one.
  void previous() => _carousel?._move(-1);

  void _moved() => notifyListeners();
}

/// Slides to swipe through, one at a time.
///
/// ```dart
/// CCarousel(
///   aspectRatio: 16 / 9,
///   children: [for (final photo in photos) PhotoCard(photo)],
/// )
/// ```
///
/// Dots show the position and lead to a slide. With a mouse, arrows appear on
/// top. Screen readers and the arrow keys move through the slides too.
class CCarousel extends StatefulWidget {
  /// Creates a carousel.
  const new({
    required this.children,
    this.aspectRatio = 16 / 9,
    this.height,
    this.fraction = 1,
    this.loop = false,
    this.autoplay,
    this.dots = true,
    this.arrows = CCarouselArrows.hover,
    this.initialIndex = 0,
    this.controller,
    this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  }) : itemCount = null,
       itemBuilder = null,
       assert(fraction > 0 && fraction <= 1, 'Use a part of the width.');

  /// Creates a carousel that builds each slide when it is close, for many of
  /// them.
  const new builder({
    required int this.itemCount,
    required IndexedWidgetBuilder this.itemBuilder,
    this.aspectRatio = 16 / 9,
    this.height,
    this.fraction = 1,
    this.loop = false,
    this.autoplay,
    this.dots = true,
    this.arrows = CCarouselArrows.hover,
    this.initialIndex = 0,
    this.controller,
    this.onChanged,
    this.semanticLabel,
    this.style,
    super.key,
  }) : children = const [],
       assert(itemCount >= 0, 'There cannot be less than no slides.'),
       assert(fraction > 0 && fraction <= 1, 'Use a part of the width.');

  /// The slides. Each one fills its place.
  final List<Widget> children;

  /// How many slides [itemBuilder] makes.
  final int? itemCount;

  /// Builds a slide.
  final IndexedWidgetBuilder? itemBuilder;

  /// The width divided by the height.
  final double aspectRatio;

  /// A fixed height, in place of [aspectRatio].
  final double? height;

  /// How much of the width a slide takes. With less than 1, the next ones peek
  /// in from the sides.
  final double fraction;

  /// Whether the first slide comes after the last one.
  final bool loop;

  /// How long to show each slide before moving on. Null waits for the user.
  ///
  /// It pauses while someone touches it, points at it or moves through it with
  /// the keyboard, and stays still for
  /// screen readers and with reduced motion.
  final Duration? autoplay;

  /// Whether to show the dots.
  final bool dots;

  /// When to show the arrows.
  final CCarouselArrows arrows;

  /// The slide to start with.
  final int initialIndex;

  /// Moves it from your code.
  final CCarouselController? controller;

  /// Called with the slide that came into view.
  final ValueChanged<int>? onChanged;

  /// Names the carousel for screen readers.
  final String? semanticLabel;

  /// Changes the look of this carousel only.
  final CCarouselStyle? style;

  @override
  State<CCarousel> createState() => _CCarouselState();
}

class _CCarouselState extends State<CCarousel> {
  /// Far enough from zero to go back as well.
  static const _rounds = 10000;

  late PageController _pages = _controller(
    (_count == 0 ? 0 : widget.initialIndex.clamp(0, _count - 1)) +
        (widget.loop ? _rounds * _count : 0),
  );
  late int _page = _pages.initialPage;
  Timer? _timer;
  bool _hovered = false;
  bool _touched = false;
  bool _focused = false;

  /// Whether the focus is on the carousel or something in it.
  bool _inside = false;
  bool _still = false;

  int get _count => _countOf(widget);
  static int _countOf(CCarousel widget) =>
      widget.itemCount ?? widget.children.length;

  int get _index => _count == 0 ? 0 : _page % _count;

  PageController _controller(int page) =>
      PageController(initialPage: page, viewportFraction: widget.fraction);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = stillOf(context) || MediaQuery.accessibleNavigationOf(context);
    _play();
  }

  @override
  void initState() {
    super.initState();
    widget.controller?._carousel = this;
    FocusManager.instance.addHighlightModeListener(_modeChanged);
  }

  void _modeChanged(FocusHighlightMode _) => _play();

  @override
  void didUpdateWidget(CCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller?._carousel == this) {
        oldWidget.controller?._carousel = null;
      }
      widget.controller?._carousel = this;
    }
    if (oldWidget.fraction != widget.fraction ||
        oldWidget.loop != widget.loop ||
        _countOf(oldWidget) != _count) {
      final old = _pages;
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      final before = _countOf(oldWidget);
      final index = before == 0 ? 0 : _page % before;
      _page =
          index.clamp(0, _count == 0 ? 0 : _count - 1) +
          (widget.loop ? _rounds * _count : 0);
      _pages = _controller(_page);
    }
    _play();
  }

  @override
  void dispose() {
    if (widget.controller?._carousel == this) {
      widget.controller?._carousel = null;
    }
    FocusManager.instance.removeHighlightModeListener(_modeChanged);
    _timer?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _play() {
    _timer?.cancel();
    final autoplay = widget.autoplay;
    final keyboard =
        _inside &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;
    if (autoplay == null ||
        _still ||
        _hovered ||
        _touched ||
        keyboard ||
        _count < 2) {
      return;
    }
    _timer = Timer(autoplay, () {
      final last = !widget.loop && _page == _count - 1;
      _goTo(last ? 0 : _page + 1);
    });
  }

  bool _canGo(int by) =>
      widget.loop && _count > 1 || _page + by >= 0 && _page + by < _count;

  void _goTo(int page) {
    if (!_pages.hasClients) return;
    final movement = CSpring.move.resolve(motionOf(context));
    if (movement.ms == 0 || stillOf(context)) {
      return _pages.jumpToPage(page);
    }
    _pages.animateToPage(
      page,
      duration: Duration(milliseconds: movement.ms),
      curve: Curves.easeOutCubic,
    );
  }

  /// Goes to a slide the short way.
  void _select(int index) {
    if (_count == 0) return;
    _goTo(_page - _index + index.clamp(0, _count - 1));
  }

  void _move(int by) {
    if (_canGo(by)) _goTo(_page + by);
  }

  @override
  Widget build(BuildContext context) {
    final labels = CLabels.of(context);
    final style = CTheme.of(context).style(
      CCarouselStyle(
        dot: .new(
          background: CColor.muted.withOpacity(.4),
          radius: .full,
          selected: const .new(background: .accent),
        ),
        arrow: const .new(
          background: .overlay,
          foreground: .foreground,
          shadow: .overlay,
          radius: .full,
          size: Size.square(40),
        ),
        gap: 12,
      ),
      widget.style,
    );
    final gap = style.gap!;
    final pages = ScrollConfiguration(
      // Drag with a mouse too.
      behavior: ScrollConfiguration.of(
        context,
      ).copyWith(scrollbars: false, dragDevices: {...PointerDeviceKind.values}),
      child: Listener(
        onPointerDown: (_) {
          _touched = true;
          _play();
        },
        onPointerUp: (_) => _letGo(),
        onPointerCancel: (_) => _letGo(),
        child: PageView.builder(
          controller: _pages,
          clipBehavior: Clip.none,
          itemCount: widget.loop && _count > 0 ? null : _count,
          onPageChanged: (page) {
            setState(() => _page = page);
            widget.onChanged?.call(_index);
            widget.controller?._moved();
            _play();
          },
          itemBuilder: (context, index) => Padding(
            padding: EdgeInsets.symmetric(horizontal: gap / 2),
            child:
                widget.itemBuilder?.call(context, index % _count) ??
                widget.children[index % _count],
          ),
        ),
      ),
    );
    final slides = widget.height == null
        ? AspectRatio(aspectRatio: widget.aspectRatio, child: pages)
        : SizedBox(height: widget.height, child: pages);
    final showArrows = switch (widget.arrows) {
      CCarouselArrows.hover => _hovered,
      CCarouselArrows.always => true,
      CCarouselArrows.never => false,
    };

    Widget arrow({required int by, required String label}) =>
        PositionedDirectional(
          start: by < 0 ? 12 + gap / 2 : null,
          end: by > 0 ? 12 + gap / 2 : null,
          top: 0,
          bottom: 0,
          child: Center(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: showArrows && _canGo(by) ? 1 : 0,
              child: IgnorePointer(
                ignoring: !showArrows || !_canGo(by),
                child: ExcludeFocus(
                  child: ExcludeSemantics(
                    child: CPressable(
                      onPressed: () => _move(by),
                      semanticLabel: label,
                      builder: (context, state) => CSurface(
                        style: style.arrow!,
                        state: state,
                        child: SideArrow(back: by < 0, size: 20),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

    return Semantics(
      container: true,
      label: widget.semanticLabel,
      value: _count == 0
          ? null
          : '${labels.formatNumber(_index + 1)} / '
                '${labels.formatNumber(_count)}',
      increasedValue: _canGo(1)
          ? '${labels.formatNumber((_index + 1) % _count + 1)} / '
                '${labels.formatNumber(_count)}'
          : null,
      decreasedValue: _canGo(-1)
          ? '${labels.formatNumber((_index - 1) % _count + 1)} / '
                '${labels.formatNumber(_count)}'
          : null,
      onIncrease: _canGo(1) ? () => _move(1) : null,
      onDecrease: _canGo(-1) ? () => _move(-1) : null,
      child: FocusableActionDetector(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
            TraversalDirection.left,
          ),
          SingleActivator(LogicalKeyboardKey.arrowRight):
              DirectionalFocusIntent(TraversalDirection.right),
        },
        actions: {
          DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
            onInvoke: (intent) {
              final ltr = Directionality.of(context) == TextDirection.ltr;
              final right = intent.direction == TraversalDirection.right;
              _move(right == ltr ? 1 : -1);
              return null;
            },
          ),
        },
        onFocusChange: (value) {
          _inside = value;
          _play();
        },
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: MouseRegion(
          onEnter: (_) => _hover(value: true),
          onExit: (_) => _hover(value: false),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Slides line up with the page, and the gaps are between them.
              FocusRing(
                visible: _focused ? 1 : 0,
                corners: CRadius.lg.of(context),
                child: _Wider(
                  by: widget.fraction == 1 ? gap / 2 : 0,
                  child: Stack(
                    children: [
                      ClipRect(clipper: const _Sides(), child: slides),
                      arrow(by: -1, label: labels.previous),
                      arrow(by: 1, label: labels.next),
                    ],
                  ),
                ),
              ),
              if (widget.dots && _count > 1)
                Padding(
                  // The rest is around the dots, to make them easy to hit.
                  padding: const EdgeInsets.only(top: 3),
                  child: AnimatedBuilder(
                    animation: _pages,
                    builder: (context, _) => _dots(style.dot!),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _letGo() {
    _touched = false;
    _play();
  }

  void _hover({required bool value}) {
    setState(() => _hovered = value);
    _play();
  }

  Widget _dots(CPartStyle style) {
    final position =
        (_pages.hasClients && _pages.position.haveDimensions
            ? _pages.page
            : null) ??
        _page.toDouble();
    return ExcludeSemantics(
      child: Wrap(
        alignment: WrapAlignment.center,
        children: [
          for (var i = 0; i < _count; i++)
            MouseRegion(
              cursor: SystemMouseCursors.click,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _select(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 3,
                    vertical: 9,
                  ),
                  child: _dot(style, _nearness(position, i)),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// How close slide [index] is to being in the middle, from 0 to 1.
  double _nearness(double position, int index) {
    var distance = (position % _count - index).abs();
    if (widget.loop && distance > _count / 2) distance = _count - distance;
    return (1 - distance).clamp(0, 1);
  }

  Widget _dot(CPartStyle style, double near) => CSurface(
    style: style,
    state: CPressState(selected: near),
    child: SizedBox(width: 6 + 12 * near, height: 6),
  );
}

/// Gives its child more width than there is, on both sides.
class _Wider extends StatelessWidget {
  const new({required this.by, required this.child});

  final double by;
  final Widget child;

  @override
  Widget build(BuildContext context) => by == 0
      ? child
      : LayoutBuilder(
          builder: (context, constraints) => SizedBox(
            width: constraints.maxWidth,
            child: OverflowBox(
              maxWidth: constraints.maxWidth + by * 2,
              fit: OverflowBoxFit.deferToChild,
              child: child,
            ),
          ),
        );
}

/// Cuts off what is next to the slides, but not their shadows.
class _Sides extends CustomClipper<Rect> {
  const new();

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -100, size.width, size.height + 100);

  @override
  bool shouldReclip(_Sides oldClipper) => false;
}
