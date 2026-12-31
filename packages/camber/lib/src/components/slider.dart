import 'dart:math' as math;

import 'package:camber/src/components/form.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSlider].
@immutable
class CSliderStyle extends CStyle<CSliderStyle> {
  /// Creates a partial style.
  const new({this.track, this.fill, this.thumb, this.label});

  /// The empty part. The height of its size is how thick the slider is.
  final CPartStyle? track;

  /// The filled part.
  final CPartStyle? fill;

  /// The knob. Its corners follow the [track] unless set.
  final CPartStyle? thumb;

  /// The font of the label.
  final TextStyle? label;

  @override
  CSliderStyle merge(CSliderStyle closer) => CSliderStyle(
    track: CPartStyle.merge(track, closer.track),
    fill: CPartStyle.merge(fill, closer.fill),
    thumb: CPartStyle.merge(thumb, closer.thumb),
    label: label?.merge(closer.label) ?? closer.label,
  );

  @override
  List<Object?> get props => [track, fill, thumb, label];
}

/// Picks a value by dragging.
///
/// ```dart
/// CSlider(value: volume, onChanged: (v) => setState(() => volume = v))
/// CSlider.range(
///   label: 'Price',
///   value: (20, 80),
///   max: 100,
///   format: (value) => '\$${value.round()}',
///   onChanged: (range) => setState(() => price = range),
/// )
/// ```
class CSlider extends StatefulWidget {
  /// Creates a slider. It is disabled while [onChanged] is null.
  const new({
    required double this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.ticks = false,
    this.onChangeStart,
    this.onChangeEnd,
    this.error,
    this.validator,
    this.label,
    this.format,
    this.color,
    this.semanticLabel,
    this.style,
    super.key,
  }) : _range = null,
       _onRangeChanged = null,
       _onRangeStart = null,
       _onRangeEnd = null,
       _rangeValidator = null,
       assert(min < max, 'min must be below max'),
       assert(divisions == null || divisions > 0, 'Use at least one step.');

  /// Creates a slider with two knobs, for the lowest and highest value.
  const new range({
    required (double, double) value,
    required ValueChanged<(double, double)>? onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.ticks = false,
    ValueChanged<(double, double)>? onChangeStart,
    ValueChanged<(double, double)>? onChangeEnd,
    this.error,
    FormFieldValidator<(double, double)>? validator,
    this.label,
    this.format,
    this.color,
    this.semanticLabel,
    this.style,
    super.key,
  }) : value = null,
       onChanged = null,
       onChangeStart = null,
       onChangeEnd = null,
       validator = null,
       _range = value,
       _onRangeChanged = onChanged,
       _onRangeStart = onChangeStart,
       _onRangeEnd = onChangeEnd,
       _rangeValidator = validator,
       assert(min < max, 'min must be below max'),
       assert(divisions == null || divisions > 0, 'Use at least one step.');

  /// The current value.
  final double? value;

  /// Called while dragging.
  final ValueChanged<double>? onChanged;

  /// Called when a drag or tap ends.
  final ValueChanged<double>? onChangeEnd;

  /// Called with the value from before when the user takes hold of a thumb.
  final ValueChanged<double>? onChangeStart;

  /// What is wrong with the value. Replaces the message of the [validator].
  final String? error;

  /// Checks the value when the `CForm` around it is submitted.
  final FormFieldValidator<double>? validator;

  final (double, double)? _range;
  final ValueChanged<(double, double)>? _onRangeChanged;
  final ValueChanged<(double, double)>? _onRangeStart;
  final ValueChanged<(double, double)>? _onRangeEnd;
  final FormFieldValidator<(double, double)>? _rangeValidator;

  /// The lowest value.
  final double min;

  /// The highest value.
  final double max;

  /// Limits the slider to this many equal steps.
  final int? divisions;

  /// Whether to mark each of the [divisions] on the track.
  final bool ticks;

  /// Shown above the slider.
  final String? label;

  /// Turns a value into text. It is shown next to the [label], and read by
  /// screen readers, which hear a percentage otherwise.
  final String Function(double value)? format;

  /// The filled part. The accent by default.
  final CColor? color;

  /// Read by screen readers instead of the [label].
  final String? semanticLabel;

  /// Changes the look of this slider only.
  final CSliderStyle? style;

  @override
  State<CSlider> createState() => _CSliderState();
}

class _CSliderState extends State<CSlider> {
  int? _focused;
  int? _dragging;
  bool _hovered = false;

  /// The knob that a tap or drag moves.
  int _active = 0;

  /// Set when both thumbs are in one place, until it is clear which one moves.
  bool _undecided = false;

  bool get _enabled =>
      widget.onChanged != null || widget._onRangeChanged != null;

  List<double> get _values => switch (widget._range) {
    null => [widget.value!],
    (final low, final high) => [math.min(low, high), math.max(low, high)],
  };

  double _fraction(double value) =>
      ((value - widget.min) / (widget.max - widget.min)).clamp(0, 1);

  double _valueAt(double fraction) {
    final divisions = widget.divisions;
    final snapped = divisions == null
        ? fraction.clamp(0.0, 1.0)
        : (fraction.clamp(0.0, 1.0) * divisions).round() / divisions;
    return widget.min + snapped * (widget.max - widget.min);
  }

  /// The last value of the knob that moves. The widget may not have it yet when
  /// the finger lifts.
  double? _last;

  void _tick(double value, double current) {
    if (widget.divisions != null && value != (_last ?? current)) {
      CTheme.of(context).haptics.play(CHaptic.selection);
    }
    _last = value;
  }

  /// Moves one knob. In a range, it stops at the other one.
  bool _set(int index, double value) {
    final values = _values;
    if (widget._range == null) {
      _tick(value, values.first);
      if (value == values.first) return false;
      widget.onChanged?.call(value);
      return true;
    }
    final stopped = index == 0
        ? math.min(value, values[1])
        : math.max(value, values[0]);
    _tick(stopped, values[index]);
    if (stopped == values[index]) return false;
    widget._onRangeChanged?.call(
      index == 0 ? (stopped, values[1]) : (values[0], stopped),
    );
    return true;
  }

  double? _fractionAt(double x, double width, double thumbWidth) {
    final travel = width - thumbWidth;
    if (travel <= 0) return null;
    final fraction = (x - thumbWidth / 2) / travel;
    return Directionality.of(context) == TextDirection.rtl
        ? 1 - fraction
        : fraction;
  }

  void _grab(double x, double width, double thumbWidth) {
    final fraction = _fractionAt(x, width, thumbWidth);
    if (fraction == null) return;
    final places = _values.map(_fraction).toList();
    if (places.length > 1) {
      final (low, high) = (places[0], places[1]);
      // When both are in one place, the direction decides.
      _undecided = low == high;
      _active = low == high
          ? (fraction < low ? 0 : 1)
          : (fraction - low).abs() <= (fraction - high).abs()
          ? 0
          : 1;
    }
    _start();
    _set(_active, _valueAt(fraction));
  }

  void _start() {
    if (_held) return;
    _held = true;
    widget.onChangeStart?.call(_values.first);
    if (widget._range case final range?) widget._onRangeStart?.call(range);
  }

  /// Whether [CSlider.onChangeStart] was called without its end.
  bool _held = false;

  void _drag(double x, double width, double thumbWidth) {
    final fraction = _fractionAt(x, width, thumbWidth);
    if (fraction == null) return;
    final value = _valueAt(fraction);
    if (_undecided && value != _values.first) {
      _undecided = false;
      final index = value < _values.first ? 0 : 1;
      if (index != _active) setState(() => _dragging = _active = index);
    }
    _set(_active, value);
  }

  void _step(int index, int direction) {
    final step = 1 / (widget.divisions ?? 20);
    final value = _valueAt(_fraction(_values[index]) + step * direction);
    _jump(index, value);
  }

  void _jump(int index, double value) {
    _start();
    if (_set(index, value)) _ended(index, _last!);
    _last = null;
    _held = false;
  }

  void _ended(int index, double value) {
    widget.onChangeEnd?.call(value);
    if (widget._range case (final low, final high)) {
      widget._onRangeEnd?.call(index == 0 ? (value, high) : (low, value));
    }
  }

  void _end() {
    if (!_held) return;
    _held = _undecided = false;
    setState(() => _dragging = null);
    _ended(_active, _last ?? _values[_active]);
    _last = null;
  }

  String _describe(double value) =>
      widget.format?.call(value) ?? '${(_fraction(value) * 100).round()}%';

  void _tapCancelled() {
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && _dragging == null) _end();
      })
      ..ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) => widget._range == null
      ? validated<double>(
          value: widget.value,
          validator: widget.validator,
          error: widget.error,
          builder: _build,
        )
      : validated<(double, double)>(
          value: widget._range,
          validator: widget._rangeValidator,
          error: widget.error,
          builder: _build,
        );

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final color = error == null ? widget.color : CColor.danger;
    final style = theme.style(
      CSliderStyle(
        track: const .new(
          background: .neutral,
          radius: .scaled(.5),
          size: Size(double.infinity, 20),
        ),
        fill: const .new(background: .accent),
        thumb: const .new(
          size: Size(24, 16),
          shadow: .new([
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ]),
        ),
        label: theme.text.base.medium,
      ),
      widget.style,
      const [],
      color == null ? null : CSliderStyle(fill: .new(background: color)),
    );
    final enabled = _enabled;
    final thickness = style.track!.size!.height;
    final thumbWidth = style.thumb!.size!.width + 4;
    final knob = style.thumb!.size!.height;

    Widget slider = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTapDown: enabled
              ? (details) => _grab(details.localPosition.dx, width, thumbWidth)
              : null,
          onTapUp: enabled ? (_) => _end() : null,
          // Not when it goes on as a drag, which starts right after.
          onTapCancel: enabled ? _tapCancelled : null,
          onHorizontalDragStart: enabled
              ? (details) {
                  _grab(details.localPosition.dx, width, thumbWidth);
                  setState(() => _dragging = _active);
                }
              : null,
          onHorizontalDragUpdate: enabled
              ? (details) => _drag(details.localPosition.dx, width, thumbWidth)
              : null,
          onHorizontalDragEnd: enabled ? (_) => _end() : null,
          onHorizontalDragCancel: enabled ? _end : null,
          child: SizedBox(
            width: width,
            height: math.max(44, math.max(thickness, knob)),
            child: Center(
              child: SizedBox(
                height: math.max(thickness, knob),
                child: _track(theme, style, width, thumbWidth),
              ),
            ),
          ),
        );
      },
    );
    // One knob takes the whole slider. Two need to be told apart.
    if (widget._range == null) slider = _control(0, slider);
    slider = MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: ErrorBelow(error: error, stretch: true, child: slider),
    );

    final label = widget.label;
    final result = Opacity(
      opacity: enabled ? 1 : theme.disabledOpacity,
      child: label == null
          ? slider
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: Row(
                    children: [
                      Expanded(child: Text(label, style: style.label)),
                      if (widget.format case final format?)
                        Text(
                          _values.map(format).join(' – '),
                          style: theme.text.sm.copyWith(
                            color: theme.colors.muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                    ],
                  ),
                ),
                slider,
              ],
            ),
    );
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedWidth
          ? result
          : SizedBox(width: 240, child: result),
    );
  }

  /// Makes [child] move one knob with the keyboard and screen readers.
  Widget _control(int index, Widget child) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final value = _values[index];
    final step = 1 / (widget.divisions ?? 20);
    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.semanticLabel ?? widget.label,
      value: _describe(value),
      increasedValue: _describe(_valueAt(_fraction(value) + step)),
      decreasedValue: _describe(_valueAt(_fraction(value) - step)),
      onIncrease: _enabled ? () => _step(index, 1) : null,
      onDecrease: _enabled ? () => _step(index, -1) : null,
      child: FocusableActionDetector(
        enabled: _enabled,
        mouseCursor: _enabled
            ? SystemMouseCursors.click
            : SystemMouseCursors.basic,
        onShowFocusHighlight: (value) => setState(() {
          if (value) {
            _focused = index;
          } else if (_focused == index) {
            _focused = null;
          }
        }),
        shortcuts: {
          const SingleActivator(LogicalKeyboardKey.arrowRight): _StepIntent(
            rtl ? -1 : 1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowLeft): _StepIntent(
            rtl ? 1 : -1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowUp): const _StepIntent(
            1,
          ),
          const SingleActivator(LogicalKeyboardKey.arrowDown):
              const _StepIntent(-1),
          const SingleActivator(LogicalKeyboardKey.pageUp): const _StepIntent(
            5,
          ),
          const SingleActivator(LogicalKeyboardKey.pageDown): const _StepIntent(
            -5,
          ),
          const SingleActivator(LogicalKeyboardKey.home): const _EdgeIntent(0),
          const SingleActivator(LogicalKeyboardKey.end): const _EdgeIntent(1),
        },
        actions: {
          _StepIntent: CallbackAction<_StepIntent>(
            onInvoke: (intent) => _step(index, intent.direction),
          ),
          _EdgeIntent: CallbackAction<_EdgeIntent>(
            onInvoke: (intent) => _jump(index, _valueAt(intent.fraction)),
          ),
        },
        child: child,
      ),
    );
  }

  Widget _track(
    CThemeValues theme,
    CSliderStyle style,
    double width,
    double thumbWidth,
  ) {
    final travel = math.max<double>(0, width - thumbWidth);
    final starts = [for (final value in _values) travel * _fraction(value)];
    final range = widget._range != null;
    final track = style.track!;
    final fill = CPartStyle.merge(.new(radius: track.radius), style.fill)!;
    final corner = theme.corner(track.radius!);
    final thumb = CPartStyle.merge(
      .new(
        // Text on the filled part would have this color.
        background: .from(CLook.resolve(fill, theme).foreground),
        radius: .all(math.max(0, corner - 2)),
      ),
      style.thumb,
    )!;
    final from = range ? starts.first : 0.0;
    final thickness = track.size!.height;
    final height = math.max(thickness, style.thumb!.size!.height);
    final inset = (height - thickness) / 2;
    final divisions = widget.divisions;
    return CSpringBuilder(
      target: _hovered && _enabled ? 1 : 0,
      builder: (context, hover, _) => CSpringBuilder(
        target: _dragging == null ? 0 : 1,
        builder: (context, press, _) {
          final state = CPressState(
            states: {if (!_enabled) WidgetState.disabled},
            hover: hover,
            press: press,
          );
          return Stack(
            children: [
              Positioned.fill(
                top: inset,
                bottom: inset,
                child: CSurface(
                  style: _still(track),
                  state: state,
                  ring: false,
                  child: const SizedBox.expand(),
                ),
              ),
              PositionedDirectional(
                start: from,
                top: inset,
                bottom: inset,
                width: starts.last + thumbWidth - from,
                child: CSurface(
                  style: _still(fill),
                  state: state,
                  ring: false,
                  child: const SizedBox.expand(),
                ),
              ),
              if (widget.ticks && divisions != null)
                for (var i = 0; i <= divisions; i++)
                  PositionedDirectional(
                    start: travel * i / divisions + thumbWidth / 2 - 1.5,
                    top: height / 2 - 1.5,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: _tickColor(
                          theme,
                          fill,
                          starts,
                          travel * i / divisions,
                        ),
                      ),
                      child: const SizedBox.square(dimension: 3),
                    ),
                  ),
              for (final (index, start) in starts.indexed)
                PositionedDirectional(
                  start: start,
                  top: 0,
                  bottom: 0,
                  width: thumbWidth,
                  child: _maybeControl(
                    index,
                    CSpringBuilder(
                      target: _focused == index ? 1 : 0,
                      builder: (context, focus, _) => FocusRing(
                        visible: focus,
                        radius: corner,
                        child: Center(
                          child: CSpringBuilder(
                            target: _dragging == index ? 1 : 0,
                            builder: (context, drag, _) => Transform.scale(
                              scale: 1 - .1 * drag,
                              child: CSurface(
                                style: _still(thumb),
                                state: state.copyWith(
                                  press: drag,
                                  focus: focus,
                                ),
                                ring: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    range: range,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  /// The slider as a whole fades and shrinks already.
  static CPartStyle _still(CPartStyle style) => CPartStyle.merge(
    CPartStyle(
      hovered: CStateStyle(background: style.background),
      disabled: const CStateStyle(opacity: 1),
    ),
    style,
  )!;

  /// A mark on the filled part looks like the thumb, and the others like text.
  Color _tickColor(
    CThemeValues theme,
    CPartStyle fill,
    List<double> starts,
    double place,
  ) {
    final from = widget._range == null ? 0 : starts.first;
    final filled = place >= from && place <= starts.last;
    return filled
        ? CLook.resolve(fill, theme).foreground.withValues(alpha: .6)
        : theme.colors.muted.withValues(alpha: .6);
  }

  Widget _maybeControl(int index, Widget child, {required bool range}) =>
      range ? _control(index, child) : child;
}

class _StepIntent extends Intent {
  const new(this.direction);

  final int direction;
}

class _EdgeIntent extends Intent {
  const new(this.fraction);

  final double fraction;
}
