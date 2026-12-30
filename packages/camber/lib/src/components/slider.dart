import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSlider].
@immutable
class CSliderStyle extends CStyle<CSliderStyle> {
  /// Creates a partial style.
  const new({
    this.track,
    this.fill,
    this.thumb,
    this.thickness,
    this.thumbWidth,
    this.radius,
  });

  /// The empty part.
  final Color? track;

  /// The filled part.
  final Color? fill;

  /// The knob.
  final Color? thumb;

  /// The height of the track.
  final double? thickness;

  /// The width of the thumb.
  final double? thumbWidth;

  /// The corner radius of the track.
  final double? radius;

  @override
  CSliderStyle merge(CSliderStyle? other) => other == null
      ? this
      : CSliderStyle(
          track: other.track ?? track,
          fill: other.fill ?? fill,
          thumb: other.thumb ?? thumb,
          thickness: other.thickness ?? thickness,
          thumbWidth: other.thumbWidth ?? thumbWidth,
          radius: other.radius ?? radius,
        );

  @override
  List<Object?> get props => [
    track,
    fill,
    thumb,
    thickness,
    thumbWidth,
    radius,
  ];
}

/// Picks a value from a range by dragging.
class CSlider extends StatefulWidget {
  /// Creates a slider. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.onChangeEnd,
    this.semanticLabel,
    this.format,
    this.style,
    super.key,
  }) : assert(min < max, 'min must be below max');

  /// The current value.
  final double value;

  /// Called while dragging.
  final ValueChanged<double>? onChanged;

  /// Called when a drag or tap ends.
  final ValueChanged<double>? onChangeEnd;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Limits the slider to this many equal steps.
  final int? divisions;

  /// Read by screen readers.
  final String? semanticLabel;

  /// Turns a value into text for screen readers. A percentage by default.
  final String Function(double value)? format;

  /// Changes the look of this slider only.
  final CSliderStyle? style;

  @override
  State<CSlider> createState() => _CSliderState();
}

class _CSliderState extends State<CSlider> {
  bool _focused = false;
  bool _dragging = false;

  double get _fraction =>
      ((widget.value - widget.min) / (widget.max - widget.min)).clamp(0, 1);

  double _valueAt(double fraction) {
    final divisions = widget.divisions;
    final snapped = divisions == null
        ? fraction.clamp(0.0, 1.0)
        : (fraction.clamp(0.0, 1.0) * divisions).round() / divisions;
    return widget.min + snapped * (widget.max - widget.min);
  }

  void _moveTo(double x, double width, double thumbWidth) {
    final travel = width - thumbWidth;
    if (travel <= 0) return;
    var fraction = (x - thumbWidth / 2) / travel;
    if (Directionality.of(context) == TextDirection.rtl) {
      fraction = 1 - fraction;
    }
    final value = _valueAt(fraction);
    if (value != widget.value) widget.onChanged?.call(value);
  }

  void _step(int direction) {
    final step = 1 / (widget.divisions ?? 20);
    final value = _valueAt(_fraction + step * direction);
    if (value == widget.value) return;
    widget.onChanged?.call(value);
    widget.onChangeEnd?.call(value);
  }

  void _end() {
    setState(() => _dragging = false);
    widget.onChangeEnd?.call(widget.value);
  }

  String _describe(double value) =>
      widget.format?.call(value) ??
      '${((value - widget.min) / (widget.max - widget.min) * 100).round()}%';

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(CColor.accent);
    final style = theme.resolveStyle(
      CSliderStyle(
        track: theme.colors.neutral,
        fill: tone.solid,
        thumb: tone.foreground,
        thickness: 20,
        thumbWidth: 28,
        radius: theme.radii.lg,
      ),
      style: widget.style,
    );
    final enabled = widget.onChanged != null;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final thickness = style.thickness!;
    final thumbWidth = style.thumbWidth!;
    final step = 1 / (widget.divisions ?? 20);

    return Semantics(
      container: true,
      slider: true,
      enabled: enabled,
      label: widget.semanticLabel,
      value: _describe(widget.value),
      increasedValue: _describe(_valueAt(_fraction + step)),
      decreasedValue: _describe(_valueAt(_fraction - step)),
      onIncrease: enabled ? () => _step(1) : null,
      onDecrease: enabled ? () => _step(-1) : null,
      child: Opacity(
        opacity: enabled ? 1 : theme.disabledOpacity,
        child: FocusableActionDetector(
          enabled: enabled,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onShowFocusHighlight: (value) => setState(() => _focused = value),
          shortcuts: {
            const SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(
              rtl ? -1 : 1,
            ),
            const SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(
              rtl ? 1 : -1,
            ),
            const SingleActivator(LogicalKeyboardKey.arrowUp):
                const _StepIntent(1),
            const SingleActivator(LogicalKeyboardKey.arrowDown):
                const _StepIntent(-1),
          },
          actions: {
            _StepIntent: CallbackAction<_StepIntent>(
              onInvoke: (intent) => _step(intent.direction),
            ),
          },
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                excludeFromSemantics: true,
                onTapDown: enabled
                    ? (details) =>
                          _moveTo(details.localPosition.dx, width, thumbWidth)
                    : null,
                onTapUp: enabled ? (_) => _end() : null,
                onHorizontalDragStart: enabled
                    ? (details) {
                        setState(() => _dragging = true);
                        _moveTo(details.localPosition.dx, width, thumbWidth);
                      }
                    : null,
                onHorizontalDragUpdate: enabled
                    ? (details) =>
                          _moveTo(details.localPosition.dx, width, thumbWidth)
                    : null,
                onHorizontalDragEnd: enabled ? (_) => _end() : null,
                onHorizontalDragCancel: enabled ? _end : null,
                child: SizedBox(
                  height: thickness < 44 ? 44 : thickness,
                  child: Center(
                    child: SizedBox(
                      height: thickness,
                      child: _track(style, width),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _track(CSliderStyle style, double width) {
    final thumbWidth = style.thumbWidth!;
    final radius = style.radius!;
    final start = (width - thumbWidth) * _fraction;
    return DecoratedBox(
      decoration: boxShape(radius: radius, color: style.track),
      child: Stack(
        children: [
          PositionedDirectional(
            start: 0,
            top: 0,
            bottom: 0,
            width: start + thumbWidth,
            child: DecoratedBox(
              decoration: boxShape(radius: radius, color: style.fill),
            ),
          ),
          PositionedDirectional(
            start: start,
            top: 0,
            bottom: 0,
            width: thumbWidth,
            child: SpringBuilder(
              target: _focused ? 1 : 0,
              builder: (context, focus, child) =>
                  FocusRing(visible: focus, radius: radius, child: child!),
              child: Padding(
                padding: const EdgeInsets.all(2),
                child: SpringBuilder(
                  target: _dragging ? 1 : 0,
                  builder: (context, drag, child) =>
                      Transform.scale(scale: 1 - .1 * drag, child: child),
                  child: DecoratedBox(
                    decoration: boxShape(
                      radius: radius - 2,
                      color: style.thumb,
                      shadows: const [
                        BoxShadow(
                          color: Color(0x1F000000),
                          blurRadius: 3,
                          offset: Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StepIntent extends Intent {
  const new(this.direction);

  final int direction;
}
