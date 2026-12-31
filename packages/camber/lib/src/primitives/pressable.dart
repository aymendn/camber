import 'dart:math' as math;

import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Visual feedback painted over a [CPressable] while it is pressed.
enum CPressFeedback {
  /// Only the scale from [CPressable.pressedScale], and whatever the builder
  /// draws.
  none,

  /// A subtle wash over the surface while pressed.
  highlight,

  /// A radial wave expanding from the touch point.
  ripple,
}

/// What a [CPressable] is going through right now.
@immutable
class CPressState {
  /// Creates a snapshot.
  const new({
    this.states = const {},
    this.hover = 0,
    this.press = 0,
    this.focus = 0,
    this.selected = 0,
  });

  /// Nothing is going on.
  static const idle = CPressState();

  /// The active states.
  final Set<WidgetState> states;

  /// Hover progress, from 0 to 1.
  final double hover;

  /// Press progress, from 0 to 1.
  final double press;

  /// Keyboard focus progress, from 0 to 1.
  final double focus;

  /// How far it is selected, from 0 to 1.
  final double selected;

  /// Whether it can't be used.
  bool get disabled => states.contains(WidgetState.disabled);

  /// A copy with some values replaced.
  CPressState copyWith({
    Set<WidgetState>? states,
    double? hover,
    double? press,
    double? focus,
    double? selected,
  }) => CPressState(
    states: states ?? this.states,
    hover: hover ?? this.hover,
    press: press ?? this.press,
    focus: focus ?? this.focus,
    selected: selected ?? this.selected,
  );
}

/// The base of everything that can be pressed.
///
/// It handles touch, mouse, keyboard and screen readers, and reports progress
/// for each interaction. How that looks is up to the [builder].
class CPressable extends StatefulWidget {
  /// Creates a pressable. It is disabled while [onPressed] is null.
  const new({
    required this.onPressed,
    required this.builder,
    this.haptic = CHaptic.none,
    this.pressedScale = .985,
    this.feedback = CPressFeedback.none,
    this.radius,
    this.selected,
    this.button = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    super.key,
  });

  /// Press feedback for content that looks the same in every state.
  new child({
    required this.onPressed,
    required Widget child,
    this.haptic = CHaptic.light,
    this.pressedScale = .985,
    this.feedback = CPressFeedback.highlight,
    this.radius,
    this.selected,
    this.button = true,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    super.key,
  }) : builder = ((_, _) => child);

  /// Feedback on activation, subject to the theme.
  final CHaptic haptic;

  /// Called when pressed, or activated from the keyboard.
  final VoidCallback? onPressed;

  /// Called when held down. It needs an [onPressed] too.
  final VoidCallback? onLongPress;

  /// Builds the content for the current state.
  final Widget Function(BuildContext context, CPressState state) builder;

  /// The size while pressed, for something 300 wide. Smaller widgets shrink by
  /// more, so that the movement looks the same on all of them.
  final double pressedScale;

  /// Visual feedback painted over the content while pressed.
  final CPressFeedback feedback;

  /// Clips [feedback] to rounded corners.
  final CRadius? radius;

  /// Adds [WidgetState.selected] when true.
  final bool? selected;

  /// Whether screen readers announce a button. Turn it off for controls that
  /// describe themselves, such as a switch.
  final bool button;

  /// Read by screen readers.
  final String? semanticLabel;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  State<CPressable> createState() => _CPressableState();
}

class _CPressableState extends State<CPressable> with TickerProviderStateMixin {
  late final _hover = AnimationController.unbounded(vsync: this);
  late final _press = AnimationController.unbounded(vsync: this);
  late final _focus = AnimationController.unbounded(vsync: this);
  late final _selected = AnimationController.unbounded(
    vsync: this,
    value: widget.selected ?? false ? 1 : 0,
  );
  late final _ripple = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );
  late final _all = Listenable.merge([
    _hover,
    _press,
    _focus,
    _selected,
    _ripple,
  ]);

  bool _hovered = false;
  bool _pressed = false;
  bool _focused = false;
  Offset? _origin;

  bool get _enabled => widget.onPressed != null;

  @override
  void didUpdateWidget(CPressable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_enabled && _pressed) _release();
    final selected = widget.selected ?? false;
    if (selected != (oldWidget.selected ?? false)) {
      _selected.springTo(context, selected ? 1 : 0);
    }
  }

  @override
  void dispose() {
    _hover.dispose();
    _press.dispose();
    _focus.dispose();
    _selected.dispose();
    _ripple.dispose();
    super.dispose();
  }

  void _startRipple(Offset? origin) {
    _origin = origin;
    if (widget.feedback != CPressFeedback.ripple) return;
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _ripple.value = 1;
    } else {
      _ripple.forward(from: 0);
    }
  }

  void _down(Offset origin) {
    setState(() => _pressed = true);
    _startRipple(origin);
    _press.springTo(context, 1);
  }

  void _release() {
    _pressed = false;
    // A quick tap still shows the press before letting go.
    if (_press.isAnimating && _press.value < .7) {
      _press.springTo(
        context,
        1,
        then: () {
          if (mounted && !_pressed) _press.springTo(context, 0);
        },
      );
    } else {
      _press.springTo(context, 0);
    }
  }

  void _up() => setState(_release);

  void _activate() {
    if (!_enabled) return;
    setState(() => _pressed = true);
    _startRipple(null);
    _up();
    _invoke();
  }

  void _invoke() {
    CTheme.of(context).haptics.play(widget.haptic);
    widget.onPressed!();
  }

  void _hold() {
    CTheme.of(context).haptics.play(CHaptic.medium);
    widget.onLongPress!();
  }

  @override
  Widget build(BuildContext context) {
    final states = {
      if (!_enabled) WidgetState.disabled,
      if (_hovered && _enabled) WidgetState.hovered,
      if (_pressed) WidgetState.pressed,
      if (_focused) WidgetState.focused,
      if (widget.selected ?? false) WidgetState.selected,
    };
    return Semantics(
      container: true,
      enabled: _enabled,
      button: widget.button ? true : null,
      label: widget.semanticLabel,
      onTap: _enabled ? _activate : null,
      onLongPress: _enabled ? widget.onLongPress : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
          ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(
            onInvoke: (_) => _activate(),
          ),
        },
        onShowHoverHighlight: (value) {
          setState(() => _hovered = value);
          _hover.springTo(context, value ? 1 : 0);
        },
        onShowFocusHighlight: (value) {
          setState(() => _focused = value);
          _focus.springTo(context, value ? 1 : 0);
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: _enabled ? (d) => _down(d.localPosition) : null,
          onTapUp: _enabled ? (_) => _up() : null,
          onTapCancel: _enabled ? _up : null,
          onTap: _enabled ? _invoke : null,
          onLongPress: _enabled && widget.onLongPress != null ? _hold : null,
          child: AnimatedBuilder(
            animation: _all,
            builder: (context, _) {
              final child = widget.builder(
                context,
                CPressState(
                  states: states,
                  hover: _hover.value,
                  press: _press.value,
                  focus: _focus.value,
                  selected: _selected.value,
                ),
              );
              final content = widget.feedback == CPressFeedback.none
                  ? child
                  : _feedback(context, child);
              return _PressScale(
                shrink: 1 - widget.pressedScale,
                press: _press.value,
                child: content,
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _feedback(BuildContext context, Widget child) {
    final theme = CTheme.of(context);
    final corners = (widget.radius ?? CRadius.none).resolve(
      theme.radius,
      Directionality.maybeOf(context),
    );
    return _PressOverlay(
      feedback: widget.feedback,
      color: theme.colors.foreground,
      brightness: theme.brightness,
      press: _press.value,
      ripple: _ripple.value,
      origin: _origin,
      corners: corners,
      child: child,
    );
  }
}

/// Paints a press highlight or radial ripple over its child without affecting
/// layout.
class _PressOverlay extends SingleChildRenderObjectWidget {
  const new({
    required this.feedback,
    required this.color,
    required this.brightness,
    required this.press,
    required this.ripple,
    required this.origin,
    required this.corners,
    super.child,
  });

  final CPressFeedback feedback;
  final Color color;
  final Brightness brightness;
  final double press;
  final double ripple;
  final Offset? origin;
  final BorderRadius corners;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPressOverlay(
    feedback,
    color,
    brightness,
    press,
    ripple,
    origin,
    corners,
  );

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPressOverlay renderObject,
  ) => renderObject.update(
    feedback: feedback,
    color: color,
    brightness: brightness,
    press: press,
    ripple: ripple,
    origin: origin,
    corners: corners,
  );
}

class _RenderPressOverlay extends RenderProxyBox {
  new(
    this._feedback,
    this._color,
    this._brightness,
    this._press,
    this._ripple,
    this._origin,
    this._corners,
  );

  CPressFeedback _feedback;
  Color _color;
  Brightness _brightness;
  double _press;
  double _ripple;
  Offset? _origin;
  BorderRadius _corners;

  void update({
    required CPressFeedback feedback,
    required Color color,
    required Brightness brightness,
    required double press,
    required double ripple,
    required Offset? origin,
    required BorderRadius corners,
  }) {
    if (feedback == _feedback &&
        color == _color &&
        brightness == _brightness &&
        press == _press &&
        ripple == _ripple &&
        origin == _origin &&
        corners == _corners) {
      return;
    }
    _feedback = feedback;
    _color = color;
    _brightness = brightness;
    _press = press;
    _ripple = ripple;
    _origin = origin;
    _corners = corners;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    super.paint(context, offset);
    if (_feedback == CPressFeedback.none || size.isEmpty) return;
    final dark = _brightness == Brightness.dark;
    final press = _press.clamp(0.0, 1.0);
    final ripple = _ripple.clamp(0.0, 1.0);
    final strength = switch (_feedback) {
      CPressFeedback.none => 0.0,
      CPressFeedback.highlight => (dark ? .12 : .08) * press,
      CPressFeedback.ripple => (dark ? .14 : .10) * math.max(press, 1 - ripple),
    };
    if (strength <= .001) return;
    final rect = offset & size;
    final canvas = context.canvas..save();
    if (_corners != BorderRadius.zero) {
      canvas.clipPath(CShape.only(_corners).getOuterPath(rect));
    } else {
      canvas.clipRect(rect);
    }
    final paint = Paint()..color = _color.withValues(alpha: strength);
    if (_feedback == CPressFeedback.highlight) {
      canvas.drawRect(rect, paint);
    } else {
      final local = _origin ?? size.center(Offset.zero);
      final dx = math.max(local.dx, size.width - local.dx);
      final dy = math.max(local.dy, size.height - local.dy);
      final maxRadius = math.sqrt(dx * dx + dy * dy);
      final progress = Curves.easeOutCubic.transform(ripple);
      canvas.drawCircle(offset + local, maxRadius * progress, paint);
    }
    canvas.restore();
  }
}

/// Shrinks its child while pressed. Paint only, so it never causes layout.
class _PressScale extends SingleChildRenderObjectWidget {
  const new({required this.shrink, required this.press, super.child});

  final double shrink;
  final double press;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderPressScale(shrink, press);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderPressScale renderObject,
  ) => renderObject.update(shrink, press);
}

class _RenderPressScale extends RenderProxyBox {
  new(this._shrink, this._press);

  double _shrink;
  double _press;

  void update(double shrink, double press) {
    if (shrink == _shrink && press == _press) return;
    _shrink = shrink;
    _press = press;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_press == 0 || size.isEmpty) {
      layer = null;
      return super.paint(context, offset);
    }
    final scale = 1 - (_shrink * 300 / size.width).clamp(0, .06) * _press;
    final center = size.center(Offset.zero);
    layer = context.pushTransform(
      needsCompositing,
      offset,
      Matrix4.translationValues(center.dx, center.dy, 0)
        ..scaleByDouble(scale, scale, 1, 1)
        ..translateByDouble(-center.dx, -center.dy, 0, 1),
      super.paint,
      oldLayer: layer as TransformLayer?,
    );
  }
}
