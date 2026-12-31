import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/image.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/barrier_route.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/scroll.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';

/// The look of a [CImageViewer].
@immutable
class CImageViewerStyle extends CStyle<CImageViewerStyle> {
  /// Creates a partial style.
  const new({this.backdrop, this.foreground, this.thumbnailRadius});

  /// The color behind the image.
  final CColor? backdrop;

  /// The color of the counter, caption and controls.
  final CColor? foreground;

  /// The corners of each thumbnail in the strip.
  final CRadius? thumbnailRadius;

  @override
  CImageViewerStyle merge(CImageViewerStyle closer) => CImageViewerStyle(
    backdrop: closer.backdrop ?? backdrop,
    foreground: closer.foreground ?? foreground,
    thumbnailRadius: closer.thumbnailRadius ?? thumbnailRadius,
  );

  @override
  List<Object?> get props => [backdrop, foreground, thumbnailRadius];
}

class _ImageViewerRoute extends PopupRoute<void> with BarrierRoute<void> {
  new({
    required this.builder,
    required this.themes,
    required this.still,
    super.settings,
  });

  final WidgetBuilder builder;
  final CapturedThemes themes;
  final bool still;

  @override
  Color? get barrierColor => null;

  @override
  bool get barrierDismissible => false;

  @override
  bool get dismissible => true;

  @override
  String? get barrierLabel => null;

  @override
  Duration get transitionDuration =>
      still ? Duration.zero : const Duration(milliseconds: 220);

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(Builder(builder: builder));

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => FadeTransition(opacity: animation, child: child);
}

/// A full-screen viewer for one or more images, with pinch and double-tap zoom,
/// drag-to-dismiss, Hero transitions and a thumbnail strip.
///
/// ```dart
/// CImageViewer.show(
///   context,
///   images: photos,
///   initialIndex: index,
///   heroTags: [for (final photo in photos) photo],
/// );
/// ```
class CImageViewer extends StatefulWidget {
  /// Creates a viewer. Open it full-screen with [show].
  const new({
    required this.images,
    this.initialIndex = 0,
    this.heroTags,
    this.captions,
    this.thumbnails = true,
    this.onChanged,
    this.onClosed,
    this.style,
    super.key,
  });

  /// Opens the viewer above the current route.
  static Future<void> show(
    BuildContext context, {
    required List<ImageProvider> images,
    int initialIndex = 0,
    List<Object?>? heroTags,
    List<String?>? captions,
    bool thumbnails = true,
    ValueChanged<int>? onChanged,
    CImageViewerStyle? style,
    RouteSettings? routeSettings,
  }) {
    final navigator = Navigator.of(context, rootNavigator: true);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    return navigator.push(
      _ImageViewerRoute(
        still: still,
        settings: routeSettings,
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        builder: (context) => CImageViewer(
          images: images,
          initialIndex: initialIndex,
          heroTags: heroTags,
          captions: captions,
          thumbnails: thumbnails,
          onChanged: onChanged,
          onClosed: () => Navigator.maybePop(context),
          style: style,
        ),
      ),
    );
  }

  /// The images to view.
  final List<ImageProvider> images;

  /// The image to start on.
  final int initialIndex;

  /// Optional Hero tags matching [images], for smooth open and close flights.
  final List<Object?>? heroTags;

  /// Optional captions matching [images].
  final List<String?>? captions;

  /// Whether to show the thumbnail strip when there is more than one image.
  final bool thumbnails;

  /// Called with the index of the image that came into view.
  final ValueChanged<int>? onChanged;

  /// Called when the user closes the viewer.
  final VoidCallback? onClosed;

  /// Changes the look of this viewer only.
  final CImageViewerStyle? style;

  @override
  State<CImageViewer> createState() => _CImageViewerState();
}

class _CImageViewerState extends State<CImageViewer>
    with TickerProviderStateMixin {
  late int _index = widget.images.isEmpty
      ? 0
      : widget.initialIndex.clamp(0, widget.images.length - 1);
  late final PageController _pages = PageController(initialPage: _index);
  final TransformationController _transform = TransformationController();
  late final AnimationController _zoomController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  Animation<Matrix4>? _zoomAnimation;

  bool _zoomed = false;
  bool _chrome = true;
  bool _hovered = false;
  late final AnimationController _drag = AnimationController.unbounded(
    vsync: this,
  );
  final Map<int, GlobalKey> _thumbs = {};

  /// How far the picture was dragged down.
  double get _dragY => _drag.value;
  Offset? _doubleTapPosition;

  int get _count => widget.images.length;

  @override
  void initState() {
    super.initState();
    _transform.addListener(_onTransformChanged);
    _drag.addListener(() => setState(() {}));
    _showThumb();
    _zoomController.addListener(() {
      if (_zoomAnimation case final animation?) {
        _transform.value = animation.value;
      }
    });
  }

  @override
  void didUpdateWidget(CImageViewer oldWidget) {
    super.didUpdateWidget(oldWidget);
    final last = _count == 0 ? 0 : _count - 1;
    if (_index <= last) return;
    _index = last;
    _resetZoom();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pages.hasClients) _pages.jumpToPage(_index);
    });
  }

  /// Scrolls the thumbnails so that the current one is in the middle.
  void _showThumb() => WidgetsBinding.instance.addPostFrameCallback((_) {
    final thumb = _thumbs[_index]?.currentContext;
    if (!mounted || thumb == null) return;
    final box = thumb.findRenderObject();
    // Only this row. What is around the viewer stays.
    final row = Scrollable.maybeOf(thumb)?.position;
    if (box == null || row == null) return;
    row.ensureVisible(
      box,
      alignment: .5,
      duration: stillOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
    );
  });

  @override
  void dispose() {
    _drag.dispose();
    _zoomController.dispose();
    _transform
      ..removeListener(_onTransformChanged)
      ..dispose();
    _pages.dispose();
    super.dispose();
  }

  void _onTransformChanged() {
    final zoomed = _transform.value.getMaxScaleOnAxis() > 1.01;
    if (zoomed != _zoomed) setState(() => _zoomed = zoomed);
  }

  void _close() {
    if (widget.onClosed case final onClosed?) {
      onClosed();
    } else {
      Navigator.maybePop(context);
    }
  }

  void _goTo(int index) {
    if (_count == 0) return;
    final clamped = index.clamp(0, _count - 1);
    if (clamped == _index || !_pages.hasClients) return;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final movement = CSpring.move.resolve(motionOf(context));
    if (still || movement.ms == 0) {
      _pages.jumpToPage(clamped);
    } else {
      _pages.animateToPage(
        clamped,
        duration: Duration(milliseconds: movement.ms),
        curve: Curves.easeOutCubic,
      );
    }
  }

  void _resetZoom() {
    _zoomController.stop();
    if (_zoomed) _transform.value = Matrix4.identity();
  }

  void _toggleZoom() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final Matrix4 target;
    if (_zoomed) {
      target = Matrix4.identity();
    } else {
      final pos = _doubleTapPosition ?? Offset.zero;
      const scale = 2.5;
      target = Matrix4.identity()
        ..translateByDouble(-pos.dx * (scale - 1), -pos.dy * (scale - 1), 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    }
    CTheme.of(context).haptics.play(CHaptic.selection);
    if (still) {
      _transform.value = target;
      return;
    }
    _zoomAnimation = Matrix4Tween(begin: _transform.value, end: target).animate(
      CurvedAnimation(parent: _zoomController, curve: Curves.easeOutCubic),
    );
    _zoomController.forward(from: 0);
  }

  void _onVerticalDragUpdate(DragUpdateDetails details) {
    if (_zoomed) return;
    _drag.value += details.delta.dy;
  }

  void _onVerticalDragEnd(DragEndDetails details) {
    if (_zoomed) return;
    final velocity = details.primaryVelocity ?? 0;
    if (_dragY.abs() > 110 || velocity.abs() > 700) {
      _close();
    } else if (_dragY != 0) {
      _drag.springTo(context, 0);
    }
  }

  void _onVerticalDragCancel() {
    if (_dragY != 0) _drag.springTo(context, 0);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final style = theme.style(
      const CImageViewerStyle(
        backdrop: CColor(0xFF060607),
        foreground: CColor.white,
        thumbnailRadius: CRadius.sm,
      ),
      widget.style,
    );
    final backdrop = style.backdrop!.of(context);
    final foreground = style.foreground!.of(context);
    final dragFactor = (_dragY.abs() / 360).clamp(0.0, 0.75);
    final scale = 1 - (_dragY.abs() / 800).clamp(0.0, 0.2);
    final caption = widget.captions != null && _index < widget.captions!.length
        ? widget.captions![_index]
        : null;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final showChrome = _chrome && _dragY.abs() < 1;
    final chromeDuration = still
        ? Duration.zero
        : const Duration(milliseconds: 160);

    Widget arrow({required int by, required String label}) {
      final enabled = _index + by >= 0 && _index + by < _count;
      final show = _hovered && _chrome && enabled;
      return PositionedDirectional(
        start: by < 0 ? 16 : null,
        end: by > 0 ? 16 : null,
        top: 0,
        bottom: 0,
        child: Center(
          child: AnimatedOpacity(
            duration: chromeDuration,
            opacity: show ? 1 : 0,
            child: IgnorePointer(
              ignoring: !show,
              child: ExcludeFocus(
                excluding: !show,
                child: CButton.icon(
                  SideArrow(back: by < 0, size: 20, color: foreground),
                  label: label,
                  style: CButtonStyle(
                    background: CColor.from(foreground.withValues(alpha: .14)),
                    foreground: CColor.from(foreground),
                    radius: CRadius.full,
                  ),
                  onPressed: () => _goTo(_index + by),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: FocusableActionDetector(
        autofocus: true,
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): DismissIntent(),
          SingleActivator(LogicalKeyboardKey.arrowLeft): DirectionalFocusIntent(
            TraversalDirection.left,
          ),
          SingleActivator(LogicalKeyboardKey.arrowRight):
              DirectionalFocusIntent(TraversalDirection.right),
        },
        actions: {
          DismissIntent: CallbackAction<DismissIntent>(
            onInvoke: (_) {
              _close();
              return null;
            },
          ),
          DirectionalFocusIntent: CallbackAction<DirectionalFocusIntent>(
            onInvoke: (intent) {
              final ltr = Directionality.of(context) == TextDirection.ltr;
              final right = intent.direction == TraversalDirection.right;
              _goTo(_index + (right == ltr ? 1 : -1));
              return null;
            },
          ),
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hovered = true),
          onExit: (_) => setState(() => _hovered = false),
          child: ColoredBox(
            color: backdrop.withValues(alpha: backdrop.a * (1 - dragFactor)),
            child: DefaultTextStyle(
              style: theme.text.base.copyWith(color: foreground),
              child: IconTheme(
                data: IconThemeData(color: foreground, size: 20),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (_count > 0)
                      GestureDetector(
                        behavior: HitTestBehavior.translucent,
                        onTap: () => setState(() => _chrome = !_chrome),
                        onDoubleTapDown: (details) =>
                            _doubleTapPosition = details.localPosition,
                        onDoubleTap: _toggleZoom,
                        onVerticalDragUpdate: _onVerticalDragUpdate,
                        onVerticalDragEnd: _onVerticalDragEnd,
                        onVerticalDragCancel: _onVerticalDragCancel,
                        child: Transform.translate(
                          offset: Offset(0, _dragY),
                          child: Transform.scale(
                            scale: scale,
                            child: ScrollConfiguration(
                              behavior: ScrollConfiguration.of(context)
                                  .copyWith(
                                    scrollbars: false,
                                    dragDevices: {...PointerDeviceKind.values},
                                  ),
                              child: PageView.builder(
                                controller: _pages,
                                physics: _zoomed
                                    ? const NeverScrollableScrollPhysics()
                                    : null,
                                itemCount: _count,
                                onPageChanged: (page) {
                                  _resetZoom();
                                  setState(() => _index = page);
                                  _showThumb();
                                  CTheme.of(context).haptics
                                      .play(CHaptic.selection);
                                  widget.onChanged?.call(page);
                                },
                                itemBuilder: (context, index) => _page(
                                  context,
                                  index,
                                  foreground: foreground,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_count > 1) ...[
                      arrow(by: -1, label: labels.previous),
                      arrow(by: 1, label: labels.next),
                    ],
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: AnimatedOpacity(
                        duration: chromeDuration,
                        opacity: showChrome ? 1 : 0,
                        child: IgnorePointer(
                          ignoring: !showChrome,
                          child: ExcludeFocus(
                            excluding: !showChrome,
                            child: _scrim(
                              backdrop,
                              down: true,
                              child: SafeArea(
                                bottom: false,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  child: Row(
                                    children: [
                                      if (_count > 1)
                                        Text(
                                          '${labels.formatNumber(_index + 1)} / '
                                          '${labels.formatNumber(_count)}',
                                          style: theme.text.sm.medium.copyWith(
                                            color: foreground,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        ),
                                      const Spacer(),
                                      CButton.icon(
                                        GlyphIcon(
                                          Glyph.close,
                                          size: 20,
                                          color: foreground,
                                        ),
                                        label: labels.close,
                                        style: CButtonStyle(
                                          background: CColor.from(
                                            foreground.withValues(alpha: .14),
                                          ),
                                          foreground: CColor.from(foreground),
                                          radius: CRadius.full,
                                        ),
                                        onPressed: _close,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (caption != null || (widget.thumbnails && _count > 1))
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: AnimatedOpacity(
                          duration: chromeDuration,
                          opacity: showChrome ? 1 : 0,
                          child: IgnorePointer(
                            ignoring: !showChrome,
                            child: ExcludeFocus(
                              excluding: !showChrome,
                              child: _scrim(
                                backdrop,
                                down: false,
                                child: SafeArea(
                                  top: false,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      16,
                                      12,
                                      16,
                                      16,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      spacing: 12,
                                      children: [
                                        if (caption != null)
                                          Text(
                                            caption,
                                            textAlign: TextAlign.center,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: theme.text.sm.copyWith(
                                              color: foreground.withValues(
                                                alpha: .88,
                                              ),
                                            ),
                                          ),
                                        if (widget.thumbnails && _count > 1)
                                          Center(
                                            child: CScrollRow(
                                              spacing: 8,
                                              shadow: true,
                                              children: [
                                                for (var i = 0; i < _count; i++)
                                                  _thumbnail(
                                                    context,
                                                    i,
                                                    radius:
                                                        style.thumbnailRadius!,
                                                  ),
                                              ],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _page(BuildContext context, int index, {required Color foreground}) {
    final tag = widget.heroTags != null && index < widget.heroTags!.length
        ? widget.heroTags![index]
        : null;
    Widget photo = Image(
      image: widget.images[index],
      fit: BoxFit.contain,
      loadingBuilder: (context, child, progress) => progress == null
          ? child
          : Center(child: CSpinner(color: CColor.from(foreground))),
      errorBuilder: (_, _, _) => Center(
        child: GlyphIcon(
          Glyph.image,
          size: 36,
          color: foreground.withValues(alpha: .5),
        ),
      ),
    );
    if (tag != null) photo = Hero(tag: tag, child: photo);
    // As large as the page, so that it zooms in where it was tapped and is not
    // cut off at the edges of the photo.
    return InteractiveViewer(
      transformationController: index == _index ? _transform : null,
      minScale: 1,
      maxScale: 4,
      panEnabled: _zoomed,
      child: SizedBox.expand(child: Center(child: photo)),
    );
  }

  Widget _thumbnail(
    BuildContext context,
    int index, {
    required CRadius radius,
  }) {
    final selected = index == _index;
    final labels = CLabels.of(context);
    return CPressable(
      key: _thumbs[index] ??= GlobalKey(),
      haptic: CHaptic.selection,
      semanticLabel:
          '${labels.formatNumber(index + 1)} / ${labels.formatNumber(_count)}',
      onPressed: () => _goTo(index),
      builder: (context, state) => Semantics(
        selected: selected,
        child: Opacity(
          opacity: selected ? 1 : .55,
          child: CSurface(
            style: CPartStyle(
              radius: radius,
              border: selected
                  ? const CBorder(CColor.accent, width: 2)
                  : CBorder.none,
            ),
            state: state,
            clip: true,
            child: CImage(
              widget.images[index],
              width: 48,
              height: 48,
              radius: radius,
            ),
          ),
        ),
      ),
    );
  }

  /// Keeps what is on top of a bright photo readable.
  Widget _scrim(Color color, {required bool down, required Widget child}) =>
      DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: down ? Alignment.topCenter : Alignment.bottomCenter,
            end: down ? Alignment.bottomCenter : Alignment.topCenter,
            colors: [color.withValues(alpha: .7), color.withValues(alpha: 0)],
          ),
        ),
        child: child,
      );
}
