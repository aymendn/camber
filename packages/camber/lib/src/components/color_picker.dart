import 'dart:math' as math;

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/slider.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CColorPicker].
@immutable
class CColorPickerStyle extends CStyle<CColorPickerStyle> {
  /// Creates a partial style.
  const new({
    this.plane,
    this.planeHeight,
    this.thumb,
    this.swatch,
    this.slider,
    this.hex,
    this.gap,
  });

  /// The large field of colors. Only its radius and border are used.
  final CPartStyle? plane;

  /// The height of the [plane].
  final double? planeHeight;

  /// The circle in the [plane]. It shows the color unless it has a fill.
  final CPartStyle? thumb;

  /// The preview, and each preset. Its fill is the color.
  final CPartStyle? swatch;

  /// The sliders. Their track is the gradient.
  final CSliderStyle? slider;

  /// The field for the code of the color.
  final CFieldStyle? hex;

  /// The space between the parts.
  final double? gap;

  @override
  CColorPickerStyle merge(CColorPickerStyle closer) => CColorPickerStyle(
    plane: CPartStyle.merge(plane, closer.plane),
    planeHeight: closer.planeHeight ?? planeHeight,
    thumb: CPartStyle.merge(thumb, closer.thumb),
    swatch: CPartStyle.merge(swatch, closer.swatch),
    slider: mergeStyle(slider, closer.slider),
    hex: mergeStyle(hex, closer.hex),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [
    plane,
    planeHeight,
    thumb,
    swatch,
    slider,
    hex,
    gap,
  ];
}

/// A color field with a saturation/value plane and keyboard-accessible sliders.
class CColorPicker extends StatefulWidget {
  /// Edits [value] in HSV. Hidden opacity is preserved.
  const new({
    required this.value,
    required this.onChanged,
    this.onChangeEnd,
    this.showAlpha = false,
    this.showHex = true,
    this.swatches = const [],
    this.label,
    this.description,
    this.error,
    this.validator,
    this.hueLabel,
    this.saturationLabel,
    this.brightnessLabel,
    this.opacityLabel,
    this.style,
    super.key,
  });

  /// Selected sRGB color.
  final Color value;

  /// Receives live changes. Null disables editing.
  final ValueChanged<Color>? onChanged;

  /// Called once with the last color when a drag, tap or edit ends. A good
  /// moment to save.
  final ValueChanged<Color>? onChangeEnd;

  /// Allow editing opacity.
  final bool showAlpha;

  /// Whether the code of the color can be read and typed, such as `#FF8800`.
  /// With [showAlpha], it starts with the opacity: `#80FF8800`.
  final bool showHex;

  /// Colors to pick with one tap.
  final List<Color> swatches;

  /// Shown above the picker.
  final String? label;

  /// Shown below the picker, unless there is an [error].
  final String? description;

  /// What is wrong with the color.
  final String? error;

  /// Returns what is wrong with the color, or null. See `CForm`.
  final FormFieldValidator<Color>? validator;

  /// Hue slider label, instead of [CLabels.hue].
  final String? hueLabel;

  /// Saturation slider label, instead of [CLabels.saturation].
  final String? saturationLabel;

  /// Brightness slider label, instead of [CLabels.brightness].
  final String? brightnessLabel;

  /// Opacity slider label, instead of [CLabels.opacity].
  final String? opacityLabel;

  /// Changes the look of this picker only.
  final CColorPickerStyle? style;

  @override
  State<CColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<CColorPicker> {
  late HSVColor _hsv = HSVColor.fromColor(widget.value);
  late final Color _initial;
  late final _hex = TextEditingController(text: _code(widget.value));
  final _hexFocus = FocusNode();

  /// While a finger is on the plane, it decides, and not a late [_sync].
  bool _dragging = false;

  bool get _enabled => widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    _initial = widget.value;
    _hexFocus.addListener(_hexFocused);
  }

  @override
  void didUpdateWidget(CColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging) _sync();
    if (oldWidget.showAlpha != widget.showAlpha) _writeHex();
  }

  @override
  void dispose() {
    _hex.dispose();
    _hexFocus.dispose();
    super.dispose();
  }

  /// Follows the value. Gray has no hue and black no saturation, so those stay
  /// where they were.
  void _sync() {
    if (widget.value.toARGB32() == _hsv.toColor().toARGB32()) return;
    var next = HSVColor.fromColor(widget.value);
    if (next.saturation == 0) next = next.withHue(_hsv.hue);
    if (next.value == 0) next = next.withSaturation(_hsv.saturation);
    _hsv = next;
    _writeHex();
  }

  void _change(HSVColor next) {
    if (!_enabled) return;
    setState(() => _hsv = next);
    _writeHex();
    widget.onChanged!(next.toColor());
  }

  void _ended() {
    setState(() => _dragging = false);
    if (!_enabled) return;
    widget.onChangeEnd?.call(_hsv.toColor());
    // Whoever owns the value may not have taken it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !_dragging) setState(_sync);
    });
  }

  String _code(Color color) {
    final code = color.toARGB32().toRadixString(16).padLeft(8, '0');
    return '#${code.substring(widget.showAlpha ? 0 : 2).toUpperCase()}';
  }

  /// Never while it is being typed.
  void _writeHex({bool force = false}) {
    if (_hexFocus.hasFocus && !force) return;
    final code = _code(_hsv.toColor());
    if (_hex.text != code) _hex.text = code;
  }

  void _hexFocused() {
    if (!_hexFocus.hasFocus) _writeHex();
  }

  void _typed(String text, {bool done = false}) {
    var code = text.replaceAll('#', '');
    if (done && code.length == 3) {
      code = [for (final digit in code.split('')) digit * 2].join();
    }
    final Color color;
    if (code.length == 6) {
      final rgb = int.parse(code, radix: 16);
      // Eight digits start with these six, so wait for the others.
      if (widget.showAlpha && !done) return;
      color = Color(rgb).withValues(alpha: _hsv.alpha);
    } else if (code.length == 8 && widget.showAlpha) {
      color = Color(int.parse(code, radix: 16));
    } else {
      if (done) _writeHex(force: true);
      return;
    }
    if (color.toARGB32() != _hsv.toColor().toARGB32()) _pick(color);
    if (done) _writeHex(force: true);
  }

  void _pick(Color color) {
    var next = HSVColor.fromColor(color);
    if (next.saturation == 0) next = next.withHue(_hsv.hue);
    _change(next);
    _ended();
  }

  @override
  Widget build(BuildContext context) => validated<Color>(
    value: widget.value,
    validator: widget.validator,
    error: widget.error,
    onReset: () => widget.onChanged?.call(_initial),
    builder: _build,
  );

  Widget _build(BuildContext context, String? error) {
    final labels = CLabels.of(context);
    final style = CTheme.of(context).style(
      const CColorPickerStyle(
        plane: .new(radius: .all(8)),
        planeHeight: 156,
        thumb: .new(
          size: Size.square(16),
          radius: .full,
          border: .new(CColor.from(Color(0xFFFFFFFF)), width: 2),
          shadow: .new([BoxShadow(blurRadius: 3)]),
        ),
        swatch: .new(
          size: Size.square(28),
          radius: .full,
          border: .new(CColor.border),
        ),
        slider: .new(
          track: .new(
            background: .transparent,
            radius: .scaled(.5),
            size: Size(double.infinity, 20),
          ),
          fill: .new(background: .transparent),
          thumb: .new(background: .from(Color(0xFFFFFFFF))),
        ),
        hex: .new(height: 36),
        gap: 10,
      ),
      widget.style,
    );
    final hsv = _hsv;
    final solid = hsv.withAlpha(1);
    return CFieldFrame(
      enabled: _enabled,
      label: widget.label,
      description: widget.description,
      error: error,
      child: Semantics(
        container: widget.label != null,
        explicitChildNodes: widget.label != null,
        label: widget.label,
        // The frame fades everything at once.
        child: CTheme(
          data: const CThemeData(disabledOpacity: 1),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: style.gap!,
            children: [
              Row(
                spacing: 10,
                children: [
                  _Swatch(hsv.toColor(), style.swatch!),
                  if (widget.showHex) _hexField(style, labels),
                ],
              ),
              _plane(style),
              _channel(
                style,
                widget.hueLabel ?? labels.hue,
                hsv.hue,
                hsv.withHue,
                max: 360,
                colors: [
                  for (var hue = 0.0; hue <= 360; hue += 60)
                    HSVColor.fromAHSV(1, hue, 1, 1).toColor(),
                ],
              ),
              _channel(
                style,
                widget.saturationLabel ?? labels.saturation,
                hsv.saturation,
                hsv.withSaturation,
                colors: [
                  solid.withSaturation(0).toColor(),
                  solid.withSaturation(1).toColor(),
                ],
              ),
              _channel(
                style,
                widget.brightnessLabel ?? labels.brightness,
                hsv.value,
                hsv.withValue,
                colors: [
                  solid.withValue(0).toColor(),
                  solid.withValue(1).toColor(),
                ],
              ),
              if (widget.showAlpha)
                _channel(
                  style,
                  widget.opacityLabel ?? labels.opacity,
                  hsv.alpha,
                  hsv.withAlpha,
                  colors: [hsv.withAlpha(0).toColor(), solid.toColor()],
                ),
              if (widget.swatches.isNotEmpty)
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final color in widget.swatches)
                      _preset(color, style.swatch!),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hexField(CColorPickerStyle style, CLabels labels) => Flexible(
    child: SizedBox(
      width: 132,
      child: MergeSemantics(
        child: Semantics(
          label: labels.hex,
          // A code is written the same way everywhere.
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: CTextField(
              controller: _hex,
              focusNode: _hexFocus,
              enabled: _enabled,
              style: style.hex,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9a-fA-F#]')),
                LengthLimitingTextInputFormatter(widget.showAlpha ? 9 : 7),
              ],
              onChanged: _typed,
              onSubmitted: (text) => _typed(text, done: true),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _preset(Color color, CPartStyle style) {
    final selected = color.toARGB32() == _hsv.toColor().toARGB32();
    final gap = style.size!.shortestSide / 2;
    return CPressable(
      onPressed: _enabled ? () => _pick(color) : null,
      semanticLabel: _code(color),
      selected: selected,
      builder: (context, state) => CustomPaint(
        foregroundPainter: selected || state.focus > 0
            ? _RingPainter(
                state.focus > 0
                    ? CTheme.of(context).colors.focus
                    : CColor.foreground.of(context),
                gap,
              )
            : null,
        child: _Swatch(color, style),
      ),
    );
  }

  Widget _channel(
    CColorPickerStyle style,
    String title,
    double value,
    HSVColor Function(double) update, {
    required List<Color> colors,
    double max = 1,
  }) {
    final track = style.slider!.track!;
    final thickness = track.size!.height;
    return Stack(
      children: [
        // The slider is below its label, in the middle of at least 44.
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: (math.max(44, thickness) - thickness) / 2,
          height: thickness,
          child: CustomPaint(
            painter: _FillPainter(
              colors: colors,
              corners: track.radius!.of(context),
              direction: Directionality.of(context),
            ),
          ),
        ),
        CSlider(
          label: title,
          value: value,
          max: max,
          format: (v) => max == 1 ? '${(100 * v).round()}%' : '${v.round()}°',
          style: style.slider,
          onChanged: _enabled ? (v) => _change(update(v)) : null,
          onChangeEnd: (_) => _ended(),
        ),
      ],
    );
  }

  Widget _plane(CColorPickerStyle style) {
    final corners = style.plane!.radius!.of(context);
    final thumb = style.thumb!.size!;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return SizedBox(
      height: style.planeHeight,
      child: LayoutBuilder(
        builder: (context, box) {
          // The circle stays inside, so its middle has less room.
          final width = math.max<double>(0, box.maxWidth - thumb.width);
          final height = math.max<double>(0, box.maxHeight - thumb.height);
          void pick(Offset point) {
            if (width == 0 || height == 0) return;
            final x = ((point.dx - thumb.width / 2) / width).clamp(0.0, 1.0);
            final y = ((point.dy - thumb.height / 2) / height).clamp(0.0, 1.0);
            _change(_hsv.withSaturation(rtl ? 1 - x : x).withValue(1 - y));
          }

          return RawGestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            gestures: {
              if (_enabled)
                _GrabRecognizer:
                    GestureRecognizerFactoryWithHandlers<_GrabRecognizer>(
                      _GrabRecognizer.new,
                      (grab) => grab
                        ..dragStartBehavior = DragStartBehavior.down
                        ..onStart = (details) {
                          _dragging = true;
                          pick(details.localPosition);
                        }
                        ..onUpdate = ((details) => pick(details.localPosition))
                        ..onEnd = ((_) => _ended())
                        ..onCancel = _canceled,
                    ),
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                CustomPaint(
                  painter: _FillPainter(
                    colors: [
                      const Color(0xFFFFFFFF),
                      HSVColor.fromAHSV(1, _hsv.hue, 1, 1).toColor(),
                    ],
                    corners: corners,
                    direction: Directionality.of(context),
                    shade: true,
                  ),
                ),
                if (style.plane!.border case final border?)
                  CSurface(
                    style: .new(border: border, radius: style.plane!.radius),
                  ),
                PositionedDirectional(
                  start: _hsv.saturation * width,
                  top: (1 - _hsv.value) * height,
                  child: CSurface(
                    style: CPartStyle.merge(
                      .new(background: .from(_hsv.withAlpha(1).toColor())),
                      style.thumb,
                    )!,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _canceled() {
    if (_dragging) _ended();
  }
}

/// Takes the pointer at once, so that a page around it doesn't scroll.
class _GrabRecognizer extends PanGestureRecognizer {
  @override
  void addAllowedPointer(PointerDownEvent event) {
    super.addAllowedPointer(event);
    resolve(GestureDisposition.accepted);
  }
}

/// One color on a checkerboard, which shows how see-through it is.
class _Swatch extends StatelessWidget {
  const new(this.color, this.style);

  final Color color;
  final CPartStyle style;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _FillPainter(
      colors: [color, color],
      corners: (style.radius ?? .none).of(context),
      direction: TextDirection.ltr,
    ),
    child: CSurface(style: style),
  );
}

class _RingPainter extends CustomPainter {
  const new(this.color, this.radius);

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawPath(
    CShape(radius + 3).getOuterPath((Offset.zero & size).inflate(3)),
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color,
  );

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.radius != radius;
}

/// A gradient in reading direction, on a checkerboard if it is see-through.
class _FillPainter extends CustomPainter {
  const new({
    required this.colors,
    required this.corners,
    required this.direction,
    this.shade = false,
  });

  final List<Color> colors;
  final BorderRadius corners;
  final TextDirection direction;

  /// Whether it gets black at the bottom.
  final bool shade;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    canvas
      ..save()
      ..clipPath(CShape.only(corners).getOuterPath(rect));
    if (colors.any((color) => color.a < 1)) {
      canvas.drawRect(rect, Paint()..color = const Color(0xFFFFFFFF));
      final dark = Paint()..color = const Color(0xFFCCCCCC);
      const side = 5.0;
      for (var y = 0; y * side < size.height; y++) {
        for (var x = y % 2; x * side < size.width; x += 2) {
          canvas.drawRect(Rect.fromLTWH(x * side, y * side, side, side), dark);
        }
      }
    }
    void fill(Gradient gradient) => canvas.drawRect(
      rect,
      Paint()..shader = gradient.createShader(rect, textDirection: direction),
    );
    fill(
      LinearGradient(
        begin: AlignmentDirectional.centerStart,
        end: AlignmentDirectional.centerEnd,
        colors: colors,
      ),
    );
    if (shade) {
      fill(
        const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00000000), Color(0xFF000000)],
        ),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_FillPainter oldDelegate) =>
      !listEquals(oldDelegate.colors, colors) ||
      oldDelegate.corners != corners ||
      oldDelegate.direction != direction ||
      oldDelegate.shade != shade;
}
