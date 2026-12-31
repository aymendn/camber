import 'package:camber/src/components/slider.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:flutter/widgets.dart';

/// A color field with a saturation/value plane and keyboard-accessible sliders.
class CColorPicker extends StatefulWidget {
  /// Edits [value] in HSV. Hidden opacity is preserved.
  const new({
    required this.value,
    required this.onChanged,
    this.showAlpha = false,
    this.hueLabel = 'Hue',
    this.saturationLabel = 'Saturation',
    this.brightnessLabel = 'Brightness',
    this.opacityLabel = 'Opacity',
    super.key,
  });

  /// Selected sRGB color.
  final Color value;

  /// Receives live changes. Null disables editing.
  final ValueChanged<Color>? onChanged;

  /// Allow editing opacity.
  final bool showAlpha;

  /// Hue slider label.
  final String hueLabel;

  /// Saturation slider label.
  final String saturationLabel;

  /// Brightness slider label.
  final String brightnessLabel;

  /// Opacity slider label.
  final String opacityLabel;
  @override
  State<CColorPicker> createState() => _ColorPickerState();
}

class _ColorPickerState extends State<CColorPicker> {
  late HSVColor _hsv = HSVColor.fromColor(widget.value);
  @override
  void didUpdateWidget(CColorPicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == _hsv.toColor()) return;
    var next = HSVColor.fromColor(widget.value);
    if (next.saturation == 0) next = next.withHue(_hsv.hue);
    if (next.value == 0) next = next.withSaturation(_hsv.saturation);
    _hsv = next;
  }

  void _change(HSVColor next) {
    if (widget.onChanged == null) return;
    if (next.toColor() == widget.value) {
      setState(() => _hsv = next);
    } else {
      _hsv = next;
    }
    widget.onChanged!(next.toColor());
  }

  @override
  Widget build(BuildContext context) {
    final hsv = _hsv;
    final hex = widget.value.toARGB32().toRadixString(16).padLeft(8, '0');
    Widget channel(
      String title,
      double value,
      HSVColor Function(double) update, {
      double max = 1,
    }) => CSlider(
      label: title,
      value: value,
      max: max,
      format: (v) => max == 1 ? '${(100 * v).round()}%' : '${v.round()}°',
      onChanged: widget.onChanged == null ? null : (v) => _change(update(v)),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 10,
      children: [
        Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: widget.value,
                shape: BoxShape.circle,
                border: Border.all(color: CColor.border.of(context)),
              ),
            ),
            const SizedBox(width: 10),
            Text('#${hex.substring(widget.showAlpha ? 0 : 2).toUpperCase()}'),
          ],
        ),
        SizedBox(
          height: 156,
          child: LayoutBuilder(
            builder: (context, box) {
              void pick(Offset point) {
                if (box.maxWidth == 0) return;
                _change(
                  hsv
                      .withSaturation((point.dx / box.maxWidth).clamp(0, 1))
                      .withValue((1 - point.dy / box.maxHeight).clamp(0, 1)),
                );
              }

              return GestureDetector(
                excludeFromSemantics: true,
                onTapDown: widget.onChanged == null
                    ? null
                    : (d) => pick(d.localPosition),
                onPanUpdate: widget.onChanged == null
                    ? null
                    : (d) => pick(d.localPosition),
                child: Stack(
                  fit: StackFit.expand,
                  clipBehavior: Clip.none,
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: LinearGradient(
                          colors: [
                            const Color(0xFFFFFFFF),
                            HSVColor.fromAHSV(1, hsv.hue, 1, 1).toColor(),
                          ],
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x00000000), Color(0xFF000000)],
                        ),
                      ),
                    ),
                    Positioned(
                      left: hsv.saturation * box.maxWidth - 8,
                      top: (1 - hsv.value) * box.maxHeight - 8,
                      child: Container(
                        width: 16,
                        height: 16,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: const Color(0xFFFFFFFF),
                            width: 2,
                          ),
                          boxShadow: const [BoxShadow(blurRadius: 3)],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        channel(widget.hueLabel, hsv.hue, hsv.withHue, max: 360),
        channel(widget.saturationLabel, hsv.saturation, hsv.withSaturation),
        channel(widget.brightnessLabel, hsv.value, hsv.withValue),
        if (widget.showAlpha)
          channel(widget.opacityLabel, hsv.alpha, hsv.withAlpha),
      ],
    );
  }
}
