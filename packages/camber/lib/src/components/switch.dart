import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/control_row.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSwitch].
///
/// ```dart
/// CSwitchStyle(
///   track: .new(selected: .new(background: .success)),
///   thumb: .new(radius: .sm),
/// )
/// ```
@immutable
class CSwitchStyle extends CStyle<CSwitchStyle> {
  /// Creates a partial style.
  const new({this.track, this.thumb, this.label});

  /// The background. It is `selected` while on.
  final CPartStyle? track;

  /// What moves. Its size and corners follow the [track] unless set.
  final CPartStyle? thumb;

  /// The font of the label.
  final TextStyle? label;

  @override
  CSwitchStyle merge(CSwitchStyle closer) => CSwitchStyle(
    track: CPartStyle.merge(track, closer.track),
    thumb: CPartStyle.merge(thumb, closer.thumb),
    label: label?.merge(closer.label) ?? closer.label,
  );

  @override
  List<Object?> get props => [track, thumb, label];
}

/// Turns one setting on or off, effective immediately.
///
/// ```dart
/// CSwitch(
///   label: 'Notifications',
///   value: notify,
///   onChanged: (value) => setState(() => notify = value),
/// )
/// ```
class CSwitch extends StatelessWidget {
  /// Creates a switch. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.color,
    this.size = CSize.md,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _child = null;

  /// Creates a switch with your own content in place of the label.
  const new custom({
    required Widget this._child,
    required this.value,
    required this.onChanged,
    this.color,
    this.size = CSize.md,
    this.semanticLabel,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : label = null,
       description = null;

  final Widget? _child;

  /// Whether the switch is on.
  final bool value;

  /// Called with the new value.
  final ValueChanged<bool>? onChanged;

  /// Shown at the start of the row. Pressing it also toggles the switch.
  final String? label;

  /// Shown below the [label].
  final String? description;

  /// The track while on. The accent by default.
  final CColor? color;

  /// How large the switch is. The label stays as it is.
  final CSize size;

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
    final color = this.color;
    final style = theme.style(
      CSwitchStyle(
        track: .new(
          background: .from(
            colors.brightness == Brightness.dark
                ? colors.surfaceTertiary
                : const Color(0xFFDCDCDF),
          ),
          radius: .full,
          size: switch (this.size) {
            CSize.sm => const Size(38, 20),
            CSize.md => const Size(48, 24),
            CSize.lg => const Size(60, 30),
          },
          selected: const .new(background: .accent),
          // The whole row fades already.
          disabled: const .new(opacity: 1),
        ),
        thumb: const .new(
          background: .white,
          shadow: .new([
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 3,
              offset: Offset(0, 1),
            ),
          ]),
          disabled: .new(opacity: 1),
        ),
        label: theme.text.base.medium,
      ),
      this.style,
      const [],
      color == null
          ? null
          : CSwitchStyle(
              track: .new(selected: .new(background: color)),
            ),
    );
    final onChanged = this.onChanged;
    final track = style.track!;
    final size = track.size!;
    final corner = theme.corner(track.radius!);
    // While on, the thumb has the color of text on the track, unless it was
    // given one.
    final ownThumb =
        theme.style(const CSwitchStyle(), this.style).thumb?.background != null;
    final thumb = CPartStyle.merge(
      .new(
        radius: .all((corner - 2).clamp(0, double.infinity)),
        // Wider than high, and with room to move in a track of any size.
        size: Size(
          (size.width * 7 / 12).clamp(0, math.max(0, size.width - 4)),
          math.max(0, size.height - 4),
        ),
        selected: ownThumb
            ? null
            : .new(
                background: .from(
                  CLook.resolve(
                    track,
                    theme,
                    const CPressState(selected: 1),
                  ).foreground,
                ),
              ),
      ),
      style.thumb,
    )!;

    return Opacity(
      opacity: onChanged == null ? theme.disabledOpacity : 1,
      child: CPressable(
        haptic: CHaptic.selection,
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
            labelStyle: style.label,
            description: description,
            controlLast: true,
            control: CSurface(
              style: track,
              state: state,
              child: Align(
                alignment: AlignmentDirectional(state.selected * 2 - 1, 0),
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Transform.scale(
                    // A little squeeze while held.
                    scaleX: 1 + .06 * state.press,
                    scaleY: 1 - .06 * state.press,
                    child: CSurface(
                      style: thumb,
                      ring: false,
                      state: state.copyWith(hover: 0, press: 0),
                    ),
                  ),
                ),
              ),
            ),
            child: _child,
          ),
        ),
      ),
    );
  }
}
