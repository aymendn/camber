// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Switches between keyed views with staggered non-ghosting crossfades,
/// optional directional sliding and immediate bidirectional height morphing.
///
/// Unlike `AnimatedSize` + `AnimatedSwitcher`, this measures all active and
/// exiting children in one layout pass and always targets the active child's
/// height, so shrinking starts on the first frame just like growing.
class ViewSwitch<K extends Object> extends StatefulWidget {
  const new({
    required this.activeKey,
    required this.child,
    this.direction = 1,
    this.spring = CSpring.move,
    this.axis = Axis.horizontal,
    this.offset = 0,
    this.alignment = Alignment.topCenter,
    this.animateSize = true,
    this.keepAlive = false,
    this.clip = true,
    this.keepAliveBuilder,
    super.key,
  });

  /// Identifies the active view. Changing it starts a transition.
  final K activeKey;

  /// The widget for [activeKey].
  final Widget child;

  /// Motion sign: positive advances forward, negative goes back, 0 fades only.
  final int direction;

  /// How the slide and height move.
  final CSpring spring;

  /// Which axis the slide follows when [offset] is non-zero.
  final Axis axis;

  /// How far views slide as a fraction of their own size. 0 fades in place.
  final double offset;

  /// Where views sit while the height morphs.
  final AlignmentGeometry alignment;

  /// Whether to smoothly spring the height to match the active view.
  final bool animateSize;

  /// Whether exited views stay mounted offstage to keep their state.
  final bool keepAlive;

  /// Whether to clip while transitioning or resizing.
  final bool clip;

  /// Refreshes kept-alive offstage views, or returns null to drop them.
  final Widget? Function(K key)? keepAliveBuilder;

  @override
  State<ViewSwitch<K>> createState() => _ViewSwitchState<K>();
}

class _SwitchEntry<K extends Object> {
  new(
    this.key,
    this.widget,
    TickerProvider vsync, {
    double fade = 1,
    double place = 0,
  }) : fade = AnimationController.unbounded(vsync: vsync, value: fade),
       place = AnimationController.unbounded(vsync: vsync, value: place);

  final K key;
  Widget widget;

  /// 0 is invisible, 1 is fully visible.
  final AnimationController fade;

  /// 0 is at rest, 1 is the entering side, -1 is the exiting side.
  final AnimationController place;

  bool hidden = false;
  int generation = 0;

  void dispose() {
    fade.dispose();
    place.dispose();
  }
}

class _ViewSwitchState<K extends Object> extends State<ViewSwitch<K>>
    with TickerProviderStateMixin {
  late final _height = AnimationController.unbounded(vsync: this);

  /// The active entry is always last, so it paints on top and sets the height.
  late final List<_SwitchEntry<K>> _entries = [
    _SwitchEntry<K>(widget.activeKey, widget.child, this),
  ];

  bool _still(BuildContext context) =>
      stillOf(context) || widget.spring.resolve(motionOf(context)).ms == 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still(context)) _settleImmediately();
  }

  @override
  void didUpdateWidget(ViewSwitch<K> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.activeKey != oldWidget.activeKey) {
      _go();
    } else {
      _entries.last.widget = widget.child;
    }
    _pruneKeptAlive();
  }

  void _pruneKeptAlive() {
    final refresh = widget.keepAliveBuilder;
    _entries.removeWhere((entry) {
      if (identical(entry, _entries.last)) return false;
      if (entry.hidden) {
        if (!widget.keepAlive) {
          entry.dispose();
          return true;
        }
        if (refresh != null) {
          final updated = refresh(entry.key);
          if (updated == null) {
            entry.dispose();
            return true;
          }
          entry.widget = updated;
        }
      }
      return false;
    });
  }

  void _settleImmediately() {
    final active = _entries.last;
    active.generation++;
    active
      ..hidden = false
      ..fade.value = 1
      ..place.value = 0;
    _entries.removeWhere((entry) {
      if (identical(entry, active)) return false;
      entry.generation++;
      if (widget.keepAlive) {
        entry
          ..hidden = true
          ..fade.value = 0
          ..place.value = 0;
        return false;
      }
      entry.dispose();
      return true;
    });
  }

  void _go() {
    final resolved = widget.spring.resolve(motionOf(context));
    final still = stillOf(context) || resolved.ms == 0;
    final side = widget.direction.sign.toDouble();
    final leaving = _entries.last;
    final known = _entries.indexWhere((entry) => entry.key == widget.activeKey);
    final arriving = known < 0
        ? _SwitchEntry<K>(
            widget.activeKey,
            widget.child,
            this,
            fade: still ? 1 : 0,
            place: still ? 0 : side,
          )
        : _entries.removeAt(known);

    if (arriving.hidden) {
      arriving
        ..hidden = false
        ..fade.value = still ? 1 : 0
        ..place.value = still ? 0 : side;
    }
    arriving.widget = widget.child;
    _entries.add(arriving);

    if (still) {
      _settleImmediately();
      return;
    }

    arriving.generation++;
    final leaveGen = ++leaving.generation;

    // Outgoing clears early and strictly without bounce so it never lingers as
    // a ghost or oscillates back into view.
    final exitFadeMs = math.max(1, (resolved.ms * .35).round());
    final exitFade = CSpring.curve(Curves.easeOut, ms: exitFadeMs);
    if (leaving.fade.value <= 0) {
      leaving.fade.value = 0;
      _finishExit(leaving, leaveGen);
    } else {
      unawaited(
        leaving.fade
            .animateWith(exitFade.simulate(leaving.fade.value, 0))
            .then((_) => _finishExit(leaving, leaveGen)),
      );
    }

    if (_entries.contains(leaving) &&
        !leaving.hidden &&
        widget.offset != 0 &&
        side != 0) {
      final exitMove = CSpring(ms: math.max(1, (resolved.ms * .72).round()));
      leaving.place.animateWith(
        exitMove.simulate(
          leaving.place.value,
          -side,
          velocity: leaving.place.velocity,
        ),
      );
    }

    // Incoming fades in with a short stagger when starting from invisible so it
    // avoids double exposure. Returning to a still-visible
    // view responds immediately.
    final enterFadeMs = math.max(1, (resolved.ms * .82).round());
    final enterCurve = arriving.fade.value < .1
        ? const Interval(.43, 1, curve: Curves.easeOutCubic)
        : Curves.easeOutCubic;
    final enterFade = CSpring.curve(enterCurve, ms: enterFadeMs);
    arriving.fade.animateWith(enterFade.simulate(arriving.fade.value, 1));

    if (widget.offset != 0) {
      arriving.place.animateWith(
        resolved.simulate(
          arriving.place.value,
          0,
          velocity: arriving.place.velocity,
        ),
      );
    } else {
      arriving.place.value = 0;
    }
  }

  void _finishExit(_SwitchEntry<K> entry, int generation) {
    if (!mounted ||
        entry.generation != generation ||
        identical(entry, _entries.last)) {
      return;
    }
    if (!_entries.contains(entry)) return;
    setState(() {
      if (widget.keepAlive) {
        entry
          ..hidden = true
          ..fade.value = 0
          ..place.value = 0;
      } else {
        _entries.remove(entry);
        entry.dispose();
      }
    });
  }

  @override
  void dispose() {
    for (final entry in _entries) {
      entry.dispose();
    }
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final resolved = widget.spring.resolve(motionOf(context));
    final direction = Directionality.maybeOf(context) ?? TextDirection.ltr;
    final rtl = direction == TextDirection.rtl;
    final offset = widget.offset;
    final shift = offset == 0
        ? Offset.zero
        : widget.axis == Axis.vertical
        ? Offset(0, offset)
        : Offset(rtl ? -offset : offset, 0);
    final primary = context
        .dependOnInheritedWidgetOfExactType<PrimaryScrollController>();
    final visibleCount = _entries.where((entry) => !entry.hidden).length;

    return _SwitchBox(
      controller: _height,
      // Keep layout height critically damped so surrounding siblings glide.
      spring: resolved.bounce == 0 ? resolved : CSpring(ms: resolved.ms),
      still: !widget.animateSize || resolved.ms == 0 || stillOf(context),
      alignment: widget.alignment.resolve(direction),
      clip: widget.clip,
      clipHorizontal: widget.axis == Axis.horizontal && offset != 0,
      transitioning: visibleCount > 1,
      children: [
        for (final entry in _entries)
          _buildEntry(
            entry,
            current: identical(entry, _entries.last),
            shift: shift,
            primary: primary,
          ),
      ],
    );
  }

  /// Keeps the exact same wrapper hierarchy across active, leaving and hidden
  /// phases so stateful children never reset.
  Widget _buildEntry(
    _SwitchEntry<K> entry, {
    required bool current,
    required Offset shift,
    required PrimaryScrollController? primary,
  }) {
    final animated = ListenableBuilder(
      listenable: Listenable.merge([entry.fade, entry.place]),
      builder: (context, child) => Opacity(
        opacity: entry.fade.value.clamp(0.0, 1.0),
        child: shift == Offset.zero
            ? child
            : FractionalTranslation(
                translation: shift * entry.place.value,
                child: child,
              ),
      ),
      child: entry.widget,
    );
    final scrollBound = current && primary?.controller != null
        ? PrimaryScrollController(
            controller: primary!.controller!,
            scrollDirection: primary.scrollDirection,
            automaticallyInheritForPlatforms:
                primary.automaticallyInheritForPlatforms,
            child: animated,
          )
        : PrimaryScrollController.none(child: animated);
    return Offstage(
      key: ValueKey(entry.key),
      offstage: entry.hidden,
      child: TickerMode(
        enabled: !entry.hidden,
        child: IgnorePointer(
          ignoring: !current,
          child: ExcludeFocus(
            excluding: !current,
            child: ExcludeSemantics(excluding: !current, child: scrollBound),
          ),
        ),
      ),
    );
  }
}

class _SwitchBox extends MultiChildRenderObjectWidget {
  const new({
    required this.controller,
    required this.spring,
    required this.still,
    required this.alignment,
    required this.clip,
    required this.clipHorizontal,
    required this.transitioning,
    required super.children,
  });

  final AnimationController controller;
  final CSpring spring;
  final bool still;
  final Alignment alignment;
  final bool clip;
  final bool clipHorizontal;
  final bool transitioning;

  @override
  _RenderSwitchBox createRenderObject(BuildContext context) => _RenderSwitchBox(
    controller,
    spring,
    alignment,
    still: still,
    clipEnabled: clip,
    clipHorizontal: clipHorizontal,
    transitioning: transitioning,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderSwitchBox renderObject,
  ) => renderObject.update(
    spring,
    alignment,
    still: still,
    clip: clip,
    clipHorizontal: clipHorizontal,
    transitioning: transitioning,
  );
}

class _SwitchSlot extends ContainerBoxParentData<RenderBox>;

/// Sizes itself to its last (active) child and springs there immediately when
/// that height changes, whether growing or shrinking.
class _RenderSwitchBox extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _SwitchSlot>,
        RenderBoxContainerDefaultsMixin<RenderBox, _SwitchSlot> {
  new(
    this._controller,
    this._spring,
    this._alignment, {
    required this._still,
    required this._clipEnabled,
    required this._clipHorizontal,
    required this._transitioning,
  });

  static const _sideBleed = 16.0;

  final AnimationController _controller;
  CSpring _spring;
  Alignment _alignment;
  bool _still;
  bool _clipEnabled;
  bool _clipHorizontal;
  bool _transitioning;
  double? _target;
  bool _inLayout = false;
  bool _clips = false;
  final _clip = LayerHandle<ClipRectLayer>();

  void update(
    CSpring spring,
    Alignment alignment, {
    required bool still,
    required bool clip,
    required bool clipHorizontal,
    required bool transitioning,
  }) {
    _spring = spring;
    if (still && _controller.isAnimating && _target != null) {
      _controller.value = _target!;
    }
    final layoutChanged = _still != still || _alignment != alignment;
    final paintChanged =
        _clipEnabled != clip ||
        _clipHorizontal != clipHorizontal ||
        _transitioning != transitioning;
    if (!layoutChanged && !paintChanged) return;
    _still = still;
    _alignment = alignment;
    _clipEnabled = clip;
    _clipHorizontal = clipHorizontal;
    _transitioning = transitioning;
    if (layoutChanged) {
      markNeedsLayout();
    } else {
      markNeedsPaint();
    }
  }

  void _ticked() {
    if (!_inLayout) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _controller.addListener(_ticked);
  }

  @override
  void detach() {
    _controller.removeListener(_ticked);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _SwitchSlot) child.parentData = _SwitchSlot();
  }

  @override
  double computeMinIntrinsicWidth(double height) =>
      lastChild!.getMinIntrinsicWidth(height);

  @override
  double computeMaxIntrinsicWidth(double height) =>
      lastChild!.getMaxIntrinsicWidth(height);

  @override
  double computeMinIntrinsicHeight(double width) => _controller.isAnimating
      ? math.max(0, _controller.value)
      : lastChild!.getMinIntrinsicHeight(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _controller.isAnimating
      ? math.max(0, _controller.value)
      : lastChild!.getMaxIntrinsicHeight(width);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final size = lastChild!.getDryLayout(constraints);
    return _controller.isAnimating
        ? constraints.constrain(
            Size(size.width, math.max(0, _controller.value)),
          )
        : size;
  }

  @override
  void performLayout() {
    var child = firstChild;
    var tallest = 0.0;
    while (child != null) {
      child.layout(constraints, parentUsesSize: true);
      tallest = math.max(tallest, child.size.height);
      child = childAfter(child);
    }
    final current = lastChild!.size;
    final before = _target;
    _target = current.height;
    _inLayout = true;
    if (before == null || _still) {
      _controller.value = current.height;
    } else if ((before - current.height).abs() > .01) {
      _controller.animateWith(
        _spring.simulate(
          _controller.value,
          current.height,
          velocity: _controller.velocity,
          tolerance: const Tolerance(distance: .05, velocity: .5),
        ),
      );
    }
    _inLayout = false;
    size = constraints.constrain(
      Size(current.width, math.max(0, _controller.value)),
    );
    _clips =
        _clipEnabled &&
        (_controller.isAnimating ||
            tallest > size.height + .01 ||
            _transitioning);
    child = firstChild;
    while (child != null) {
      final slot = child.parentData! as _SwitchSlot
        ..offset = _alignment.alongOffset(size - child.size as Offset);
      child = slot.nextSibling;
    }
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) {
    if (_clips && !size.contains(position)) return false;
    return defaultHitTestChildren(result, position: position);
  }

  Rect get _visible => _clipHorizontal
      ? Offset.zero & size
      : Rect.fromLTRB(-_sideBleed, 0, size.width + _sideBleed, size.height);

  @override
  Rect? describeApproximatePaintClip(RenderObject child) =>
      _clips ? _visible : null;

  @override
  void paint(PaintingContext context, Offset offset) {
    final shouldClip =
        _clipEnabled && (_clips || _controller.isAnimating || _transitioning);
    _clip.layer = shouldClip
        ? context.pushClipRect(
            needsCompositing,
            offset,
            _visible,
            defaultPaint,
            oldLayer: _clip.layer,
          )
        : null;
    if (!shouldClip) defaultPaint(context, offset);
  }
}
