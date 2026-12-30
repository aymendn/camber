import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSwitch].
@immutable
class CSwitchStyle extends CStyle<CSwitchStyle> {
  /// Creates a partial style.
  const new({
    this.track,
    this.activeTrack,
    this.thumb,
    this.activeThumb,
    this.size,
    this.radius,
  });

  /// The track while off.
  final Color? track;

  /// The track while on.
  final Color? activeTrack;

  /// The thumb while off.
  final Color? thumb;

  /// The thumb while on.
  final Color? activeThumb;

  /// The size of the track.
  final Size? size;

  /// The corner radius of the track. A pill by default.
  final double? radius;

  @override
  CSwitchStyle merge(CSwitchStyle? other) => other == null
      ? this
      : CSwitchStyle(
          track: other.track ?? track,
          activeTrack: other.activeTrack ?? activeTrack,
          thumb: other.thumb ?? thumb,
          activeThumb: other.activeThumb ?? activeThumb,
          size: other.size ?? size,
          radius: other.radius ?? radius,
        );

  @override
  List<Object?> get props => [
    track,
    activeTrack,
    thumb,
    activeThumb,
    size,
    radius,
  ];
}

/// Turns one setting on or off, effective immediately.
class CSwitch extends StatelessWidget {
  /// Creates a switch. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  });

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  /// Shown at the start of the row. Pressing it also toggles the switch.
  final Widget? label;

  /// Shown below the [label].
  final Widget? description;

  /// Read by screen readers. Give one if there is no [label].
  final String? semanticLabel;

  /// Changes the look of this switch only.
  final CSwitchStyle? style;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CSwitchStyle(
        track: colors.brightness == Brightness.dark
            ? colors.surfaceTertiary
            : const Color(0xFFDCDCDF),
        activeTrack: colors.accent,
        thumb: const Color(0xFFFFFFFF),
        activeThumb: colors.tone(CColor.accent).foreground,
        size: const Size(48, 24),
        radius: 12,
      ),
      style: this.style,
    );
    final onChanged = this.onChanged;
    final size = style.size!;
    final thumb = Size(size.width - 20, size.height - 4);

    return Opacity(
      opacity: onChanged == null ? theme.disabledOpacity : 1,
      child: CPressable(
        onPressed: onChanged == null ? null : () => onChanged(!value),
        button: false,
        selected: value,
        pressedScale: 1,
        semanticLabel: semanticLabel,
        focusNode: focusNode,
        autofocus: autofocus,
        builder: (context, state) => Semantics(
          toggled: value,
          child: ControlRow(
            label: label,
            description: description,
            controlLast: true,
            control: FocusRing(
              visible: state.focus,
              radius: style.radius!,
              child: SpringBuilder(
                target: value ? 1 : 0,
                builder: (context, on, _) {
                  final t = on.clamp(0.0, 1.0);
                  return SizedBox.fromSize(
                    size: size,
                    child: DecoratedBox(
                      decoration: boxShape(
                        radius: style.radius!,
                        color: Color.lerp(style.track, style.activeTrack, t),
                      ),
                      child: Align(
                        alignment: AlignmentDirectional(on * 2 - 1, 0),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: Transform.scale(
                            // A little squeeze while held.
                            scaleX: 1 + .06 * state.press,
                            scaleY: 1 - .06 * state.press,
                            child: SizedBox.fromSize(
                              size: thumb,
                              child: DecoratedBox(
                                decoration: boxShape(
                                  radius: style.radius! - 2,
                                  color: Color.lerp(
                                    style.thumb,
                                    style.activeThumb,
                                    t,
                                  ),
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
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
