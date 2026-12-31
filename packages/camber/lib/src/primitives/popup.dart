import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Which side of its trigger a popup opens on. It moves to the opposite side
/// when there isn't enough room.
enum CSide {
  /// Above.
  top,

  /// Below.
  bottom,

  /// Before, in reading direction. Goes below if neither side has room.
  start,

  /// After, in reading direction. Goes below if neither side has room.
  end,
}

/// How a popup lines up with its trigger, along the side it opens on.
enum CAlign {
  /// With the leading or top edge.
  start,

  /// In the middle.
  center,

  /// With the trailing or bottom edge.
  end,
}

/// Opens and closes a popup, such as a menu or a popover.
class CPopupController extends ChangeNotifier {
  _PopupState? _popup;
  bool _isOpen = false;

  /// The controller of the popup around [context].
  ///
  /// Every popup has one, whether or not you passed one to it.
  static CPopupController of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_PopupScope>();
    if (scope != null) return scope.popup._controller;
    throw FlutterError(
      'There is no popup around this widget.\n'
      'Use a context from inside of a menu or popover.',
    );
  }

  /// Whether the popup is open. False as soon as it starts closing.
  bool get isOpen => _isOpen;

  /// Opens the popup next to its trigger, or at [position] inside the trigger,
  /// for menus that open under the pointer.
  void open({Offset? position}) {
    assert(_popup != null, 'This controller is not attached to a popup.');
    _popup?._open(position);
  }

  /// Closes the popup.
  void close() => _popup?._close();

  /// Opens the popup if it is closed, and the other way around.
  void toggle() => _isOpen ? close() : open();

  void _update({required bool isOpen}) {
    if (_isOpen == isOpen) return;
    _isOpen = isOpen;
    notifyListeners();
  }
}

/// Builds what opens a popup, usually a button that calls
/// [CPopupController.toggle].
typedef CPopupBuilder = Widget Function(
  BuildContext context,
  CPopupController popup,
);

/// Any widget that opens next to another one and stays attached to it.
///
/// This is what menus, popovers, selects and tooltips are made of. It handles
/// the position, the focus, Escape and taps outside. How it looks is up to you:
///
/// ```dart
/// CPopup(
///   builder: (context, popup) => CButton('Pick', onPressed: popup.toggle),
///   content: (context) => CSurface(
///     style: const .new(background: .overlay, shadow: .overlay, radius: .md),
///     child: ColorGrid(onPicked: CPopupController.of(context).close),
///   ),
/// )
/// ```
///
/// The panel lives in the overlay but remains a child of this widget, so it
/// uses the same themes, and is gone when this widget is.
class CPopup extends StatefulWidget {
  /// Creates a popup.
  const new({
    required this.builder,
    required this.content,
    this.controller,
    this.side = CSide.bottom,
    this.align = CAlign.start,
    this.gap = 6,
    this.minWidth = 0,
    this.maxWidth = double.infinity,
    this.maxHeight = double.infinity,
    this.matchWidth = false,
    this.bindings = const {},
    this.takesFocus = true,
    this.consumeOutsideTaps = true,
    this.onOpen,
    this.onClose,
    super.key,
  });

  /// Builds the trigger.
  final CPopupBuilder builder;

  /// Builds the panel.
  final WidgetBuilder content;

  /// Opens and closes the popup.
  final CPopupController? controller;

  /// The preferred side.
  final CSide side;

  /// How to line up with the trigger.
  final CAlign align;

  /// The space between the trigger and the panel.
  final double gap;

  /// The smallest width of the panel.
  final double minWidth;

  /// The largest width of the panel.
  final double maxWidth;

  /// The largest height of the panel.
  final double maxHeight;

  /// Whether the panel is at least as wide as the trigger.
  final bool matchWidth;

  /// Keyboard shortcuts that work anywhere in the panel.
  final Map<ShortcutActivator, VoidCallback> bindings;

  /// Whether the keyboard focus moves into the panel. Turn it off for
  /// suggestions below a text field.
  final bool takesFocus;

  /// Whether a tap elsewhere only closes the panel. Otherwise it also reaches
  /// what is there.
  final bool consumeOutsideTaps;

  /// Called when it opens.
  final VoidCallback? onOpen;

  /// Called when it starts to close.
  final VoidCallback? onClose;

  @override
  State<CPopup> createState() => _PopupState();
}

class _PopupState extends State<CPopup> with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _scope = FocusScopeNode(debugLabel: 'Popup');
  late final _progress = AnimationController.unbounded(vsync: this);

  CPopupController? _ownController;
  Offset? _position;
  FocusNode? _previousFocus;

  /// This popup and the ones it is nested in.
  List<Object> _groups = const [];

  CPopupController get _controller =>
      widget.controller ?? (_ownController ??= CPopupController());

  bool get _isOpen => _controller._isOpen;

  @override
  void initState() {
    super.initState();
    _controller._popup = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final outer = context.dependOnInheritedWidgetOfExactType<_PopupScope>();
    _groups = [this, ...?outer?.popup._groups];
  }

  @override
  void didUpdateWidget(CPopup oldWidget) {
    super.didUpdateWidget(oldWidget);
    final old = oldWidget.controller ?? _ownController;
    if (old == _controller) return;
    final isOpen = old?._isOpen ?? false;
    old?._popup = null;
    old?._isOpen = false;
    _controller
      .._popup = this
      .._isOpen = isOpen;
  }

  @override
  void dispose() {
    if (_controller._popup == this) {
      _controller
        .._popup = null
        .._isOpen = false;
    }
    _ownController?.dispose();
    _progress.dispose();
    _scope.dispose();
    super.dispose();
  }

  CSpring get _spring => motionOf(context).menu?.spring ?? CSpring.press;

  void _open(Offset? position) {
    if (_isOpen && position == _position) return;
    final wasOpen = _isOpen;
    setState(() => _position = position);
    if (!wasOpen) _previousFocus = FocusManager.instance.primaryFocus;
    _controller._update(isOpen: true);
    _portal.show();
    _progress.springTo(context, 1, spring: _spring);
    if (!wasOpen) widget.onOpen?.call();
    // The panel isn't there yet. By then it may have focused something itself.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _isOpen && widget.takesFocus && !_scope.hasFocus) {
        _scope.requestFocus();
      }
    });
  }

  void _close() {
    if (!_isOpen) return;
    if (_scope.hasFocus) {
      final previous = _previousFocus;
      if (previous != null && previous.context != null) {
        previous.requestFocus();
      } else {
        _scope.unfocus(disposition: UnfocusDisposition.previouslyFocusedChild);
      }
    }
    _previousFocus = null;
    setState(() => _controller._update(isOpen: false));
    widget.onClose?.call();
    _progress.springTo(
      context,
      0,
      spring: _spring,
      then: () {
        if (mounted && !_isOpen) _portal.hide();
      },
    );
  }

  void _tapOutside(PointerDownEvent _) {
    // A dialog opened from the panel is outside of it, but not in the way.
    if (ModalRoute.of(context)?.isCurrent ?? true) _close();
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_isOpen,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) _close();
    },
    child: OverlayPortal.overlayChildLayoutBuilder(
      controller: _portal,
      overlayLocation: OverlayChildLocation.rootOverlay,
      overlayChildBuilder: _panel,
      child: TapRegion(
        // A menu under the pointer closes when pressing its trigger, too.
        groupId: _position == null ? this : null,
        child: widget.builder(context, _controller),
      ),
    ),
  );

  Widget _panel(BuildContext context, OverlayChildLayoutInfo info) {
    final position = _position;
    final custom = CTheme.of(context).motion.menu;
    final anchor = MatrixUtils.transformRect(
      info.childPaintTransform,
      position == null ? Offset.zero & info.childSize : position & Size.zero,
    );
    // The panel can be anywhere on screen, unlike what is around the trigger.
    // This runs on every frame, so there is no need to depend on it.
    final media = Overlay.of(
      context,
      rootOverlay: true,
    ).context.getInheritedWidgetOfExactType<MediaQuery>()?.data;
    final padding = media?.padding ?? EdgeInsets.zero;
    final keyboard = media?.viewInsets.bottom ?? 0;

    Widget panel = CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): _close,
        ...widget.bindings,
      },
      child: FocusScope(
        node: _scope,
        child: _PopupScope(
          popup: this,
          child: Builder(builder: widget.content),
        ),
      ),
    );
    for (final group in _groups) {
      panel = TapRegion(
        groupId: group,
        onTapOutside: group == this && _isOpen ? _tapOutside : null,
        consumeOutsideTaps:
            group == this && _isOpen && widget.consumeOutsideTaps,
        child: panel,
      );
    }
    return _PopupPosition(
      anchor: anchor,
      position: position,
      side: widget.side,
      align: widget.align,
      gap: position == null ? widget.gap : 2,
      insets: const EdgeInsets.all(8).copyWith(
        left: padding.left + 8,
        top: padding.top + 8,
        right: padding.right + 8,
        bottom: math.max(padding.bottom, keyboard) + 8,
      ),
      minWidth: math.max(widget.minWidth, widget.matchWidth ? anchor.width : 0),
      maxWidth: math.max(widget.maxWidth, widget.matchWidth ? anchor.width : 0),
      maxHeight: widget.maxHeight,
      direction: Directionality.of(context),
      progress: custom == null ? _progress : kAlwaysCompleteAnimation,
      onAnchorGone: _close,
      child: IgnorePointer(
        ignoring: !_isOpen,
        child: ExcludeFocus(
          excluding: !_isOpen,
          child: Semantics(
            scopesRoute: true,
            explicitChildNodes: true,
            onDismiss: _close,
            child:
                custom?.build(context, _progress, panel) ??
                FadeTransition(opacity: _progress, child: panel),
          ),
        ),
      ),
    );
  }
}

class _PopupScope extends InheritedWidget {
  const new({required this.popup, required super.child});

  final _PopupState popup;

  @override
  bool updateShouldNotify(_PopupScope oldWidget) => popup != oldWidget.popup;
}

/// Internal. Finds the place for a panel next to [anchor], inside of [area].
({Offset offset, CSide side}) placePopup({
  required Rect anchor,
  required Size panel,
  required Rect area,
  required CSide side,
  required CAlign align,
  required double gap,
  required TextDirection direction,
}) {
  final rtl = direction == TextDirection.rtl;
  final horizontal = side == CSide.start || side == CSide.end;
  final after = side == CSide.bottom || side == (rtl ? CSide.start : CSide.end);

  final (anchorStart, anchorEnd, length, areaStart, areaEnd) = horizontal
      ? (anchor.left, anchor.right, panel.width, area.left, area.right)
      : (anchor.top, anchor.bottom, panel.height, area.top, area.bottom);
  final before = anchorStart - gap - areaStart;
  final behind = areaEnd - anchorEnd - gap;
  final fits = length <= (after ? behind : before);
  final goesAfter = fits || behind == before ? after : behind > before;
  // The keyboard may cover the anchor. The panel stays above both.
  // Better on top of the anchor than off the screen.
  final main =
      (goesAfter
              ? anchorEnd + gap
              : math.min(anchorStart - gap, areaEnd) - length)
          .clamp(areaStart, math.max(areaStart, areaEnd - length))
          .toDouble();

  double cross(double start, double end, double length, double lo, double hi) {
    final wanted = switch (align) {
      CAlign.center => (start + end - length) / 2,
      _ when (align == CAlign.start) != (rtl && !horizontal) => start,
      _ => end - length,
    };
    return wanted.clamp(lo, math.max(lo, hi - length));
  }

  if (horizontal) {
    return (
      offset: Offset(
        main,
        cross(anchor.top, anchor.bottom, panel.height, area.top, area.bottom),
      ),
      side: goesAfter == rtl ? CSide.start : CSide.end,
    );
  }
  return (
    offset: Offset(
      cross(anchor.left, anchor.right, panel.width, area.left, area.right),
      main,
    ),
    side: goesAfter ? CSide.bottom : CSide.top,
  );
}

class _PopupPosition extends SingleChildRenderObjectWidget {
  const new({
    required this.anchor,
    required this.position,
    required this.side,
    required this.align,
    required this.gap,
    required this.insets,
    required this.minWidth,
    required this.maxWidth,
    required this.maxHeight,
    required this.direction,
    required this.progress,
    required this.onAnchorGone,
    required super.child,
  });

  final Rect anchor;
  final Offset? position;
  final CSide side;
  final CAlign align;
  final double gap;
  final EdgeInsets insets;
  final double minWidth;
  final double maxWidth;
  final double maxHeight;
  final TextDirection direction;
  final Animation<double> progress;
  final VoidCallback onAnchorGone;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPopupPosition(this);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPopupPosition renderObject,
  ) => renderObject.update(this);
}

class _RenderPopupPosition extends RenderShiftedBox {
  new(this._config) : super(null);

  _PopupPosition _config;
  void update(_PopupPosition config) {
    if (attached && config.progress != _config.progress) {
      _config.progress.removeListener(markNeedsPaint);
      config.progress.addListener(markNeedsPaint);
    }
    if (config.side != _config.side || config.position != _config.position) {
      _side = null;
    }
    _config = config;
    markNeedsLayout();
  }

  /// The side it opened on. It stays there while the content grows or shrinks.
  CSide? _side;

  /// Where the panel grows out of, in its own coordinates.
  Offset _origin = Offset.zero;

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config.progress.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _config.progress.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) return;
    final anchor = _config.anchor;
    final area = _config.insets.deflateRect(Offset.zero & size);
    final gap = _config.gap;
    final above = math.min(anchor.top - gap, area.bottom) - area.top;
    final below = area.bottom - anchor.bottom - gap;

    void layout(double maxHeight) {
      final width = math.min(_config.maxWidth, math.max(0, area.width));
      child.layout(
        BoxConstraints(
          minWidth: math.min(_config.minWidth, width).toDouble(),
          maxWidth: width.toDouble(),
          maxHeight: math.max(0, math.min(_config.maxHeight, maxHeight)),
        ),
        parentUsesSize: true,
      );
    }

    var side = _side ?? _config.side;
    if (side == CSide.start || side == CSide.end) {
      layout(area.height);
      final room = math.max(
        anchor.left - gap - area.left,
        area.right - anchor.right - gap,
      );
      if (child.size.width > room) side = CSide.bottom;
    }
    if (side == CSide.top || side == CSide.bottom) {
      layout(switch (_side) {
        CSide.top when above >= 160 => above,
        CSide.bottom when below >= 160 => below,
        _ => math.max(above, below),
      });
    }

    final place = placePopup(
      anchor: anchor,
      panel: child.size,
      area: area,
      side: side,
      align: _config.align,
      gap: gap,
      direction: _config.direction,
    );
    _side = place.side;
    (child.parentData! as BoxParentData).offset = place.offset;
    final center = anchor.center - place.offset;
    _origin = Offset(
      center.dx.clamp(0, child.size.width),
      center.dy.clamp(0, child.size.height),
    );

    if (!anchor.inflate(1).overlaps(Offset.zero & size)) {
      final gone = _config.onAnchorGone;
      WidgetsBinding.instance.addPostFrameCallback((_) => gone());
    }
  }

  Matrix4 get _transform {
    final hidden = 1 - _config.progress.value;
    final scale = 1 - .05 * hidden;
    final rtl = _config.direction == TextDirection.rtl;
    final slide =
        switch (_side) {
          CSide.top => const Offset(0, 1),
          CSide.start => Offset(rtl ? -1 : 1, 0),
          CSide.end => Offset(rtl ? 1 : -1, 0),
          _ => const Offset(0, -1),
        } *
        (6 * hidden);
    return Matrix4.translationValues(
        _origin.dx + slide.dx,
        _origin.dy + slide.dy,
        0,
      )
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(-_origin.dx, -_origin.dy, 0, 1);
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final offset = (child.parentData! as BoxParentData).offset;
    transform
      ..translateByDouble(offset.dx, offset.dy, 0, 1)
      ..multiply(_transform);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    if (_config.progress.value == 1) {
      layer = null;
      return super.paint(context, offset);
    }
    layer = context.pushTransform(
      needsCompositing,
      offset + (child.parentData! as BoxParentData).offset,
      _transform,
      (context, offset) => context.paintChild(child, offset),
      oldLayer: layer as TransformLayer?,
    );
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    final child = this.child;
    if (child == null) return false;
    final transform = Matrix4.identity();
    applyPaintTransform(child, transform);
    return result.addWithPaintTransform(
      transform: transform,
      position: position,
      hitTest: (result, position) => child.hitTest(result, position: position),
    );
  }
}
