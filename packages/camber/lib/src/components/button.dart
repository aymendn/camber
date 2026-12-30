import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color_math.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// How much a [CButton] stands out.
enum CButtonVariant {
  /// The main action. Use one per screen.
  primary,

  /// An important action next to the main one.
  secondary,

  /// A neutral action.
  tertiary,

  /// A neutral action with only an outline.
  outline,

  /// No background until touched.
  ghost,

  /// A destructive action.
  danger,

  /// A quieter destructive action.
  dangerSoft,
}

/// The look of a [CButton].
@immutable
class CButtonStyle extends CStyle<CButtonStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.highlight,
    this.border,
    this.radius,
    this.height,
    this.padding,
    this.gap,
    this.iconSize,
    this.textStyle,
    this.pressedScale,
  });

  /// The fill. Accepts a [WidgetStateColor].
  final Color? background;

  /// Text and icons. Accepts a [WidgetStateColor].
  final Color? foreground;

  /// The fill while hovered or pressed. Without it, the [background] shifts
  /// slightly towards the [foreground].
  final Color? highlight;

  /// The outline. Use [BorderSide.none] to remove one.
  final BorderSide? border;

  /// The corner radius.
  final double? radius;

  /// The height. Grows if large text needs more room.
  final double? height;

  /// The space on the left and right.
  final double? padding;

  /// The space between the icon and the label.
  final double? gap;

  /// The size of icons.
  final double? iconSize;

  /// The label. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  /// See [CPressable.pressedScale].
  final double? pressedScale;

  @override
  CButtonStyle merge(CButtonStyle? other) => other == null
      ? this
      : CButtonStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          // A new background makes the old highlight meaningless.
          highlight:
              other.highlight ?? (other.background == null ? highlight : null),
          border: other.border ?? border,
          radius: other.radius ?? radius,
          height: other.height ?? height,
          padding: other.padding ?? padding,
          gap: other.gap ?? gap,
          iconSize: other.iconSize ?? iconSize,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
          pressedScale: other.pressedScale ?? pressedScale,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    highlight,
    border,
    radius,
    height,
    padding,
    gap,
    iconSize,
    textStyle,
    pressedScale,
  ];
}

/// A button.
///
/// ```dart
/// CButton(onPressed: save, child: const Text('Save'));
/// ```
class CButton extends StatelessWidget {
  /// Creates a button. It is disabled while [onPressed] is null.
  const new({
    required this.onPressed,
    required this.child,
    this.variant = CButtonVariant.primary,
    this.size = CSize.md,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = false,
    this.style,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : _iconOnly = false;

  /// Creates a square button with only an icon.
  const new icon({
    required this.onPressed,
    required Widget icon,
    required String this.semanticLabel,
    this.variant = CButtonVariant.primary,
    this.size = CSize.md,
    this.loading = false,
    this.style,
    this.focusNode,
    this.autofocus = false,
    super.key,
  }) : child = icon,
       leading = null,
       trailing = null,
       expand = false,
       _iconOnly = true;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// The label, usually a [Text].
  final Widget child;

  /// How much the button stands out.
  final CButtonVariant variant;

  /// 40, 48 or 56 high.
  final CSize size;

  /// Shown before the label.
  final Widget? leading;

  /// Shown after the label.
  final Widget? trailing;

  /// Shows a spinner and ignores presses. The button keeps its width.
  final bool loading;

  /// Whether to fill the available width.
  final bool expand;

  /// Changes the look of this button only.
  final CButtonStyle? style;

  /// Read by screen readers instead of the label.
  final String? semanticLabel;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  final bool _iconOnly;

  CButtonStyle _defaults(CThemeData theme) {
    final colors = theme.colors;
    final accent = colors.tone(CColor.accent);
    final neutral = colors.tone(CColor.neutral);
    final danger = colors.tone(CColor.danger);
    const clear = Color(0x00000000);
    final quiet = neutral.solid.withValues(alpha: neutral.solid.a * .6);

    final (background, foreground, highlight) = switch (variant) {
      CButtonVariant.primary => (accent.solid, accent.foreground, null),
      CButtonVariant.secondary => (
        neutral.solid,
        accent.softForeground,
        neutral.hover,
      ),
      CButtonVariant.tertiary => (
        neutral.solid,
        neutral.foreground,
        neutral.hover,
      ),
      CButtonVariant.outline => (clear, neutral.foreground, quiet),
      CButtonVariant.ghost => (clear, neutral.foreground, neutral.solid),
      CButtonVariant.danger => (danger.solid, danger.foreground, null),
      CButtonVariant.dangerSoft => (
        danger.soft,
        danger.softForeground,
        danger.softHover,
      ),
    };
    final type = theme.typography;
    final radii = theme.radii;
    final (height, padding, gap, radius, text) = switch (size) {
      CSize.sm => (40.0, 14.0, 6.0, radii.xl, type.sm),
      CSize.md => (48.0, 16.0, 8.0, radii.xl, type.base),
      CSize.lg => (56.0, 20.0, 10.0, radii.xxl, type.lg),
    };
    return CButtonStyle(
      background: background,
      foreground: foreground,
      highlight: highlight,
      border: variant == CButtonVariant.outline
          ? BorderSide(color: colors.border)
          : BorderSide.none,
      radius: radius,
      height: height,
      padding: _iconOnly ? 0 : padding,
      gap: gap,
      iconSize: size == CSize.sm ? 18 : 20,
      textStyle: text.medium,
      pressedScale: .985,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.resolveStyle(
      _defaults(theme),
      when: [size, variant],
      style: this.style,
    );
    final enabled = onPressed != null;
    final height = style.height!;
    final radius = style.radius!;

    return Opacity(
      opacity: enabled ? 1 : theme.disabledOpacity,
      child: CPressable(
        onPressed: loading ? null : onPressed,
        pressedScale: style.pressedScale!,
        focusNode: focusNode,
        autofocus: autofocus,
        semanticLabel: semanticLabel,
        builder: (context, state) {
          final foreground = CStateColors.resolve(
            style.foreground,
            state.states,
          ).at(hover: state.hover, press: state.press);
          final background = CStateColors.resolve(
            style.background,
            state.states,
            highlight: (rest) =>
                style.highlight ?? mixOklab(rest, foreground, .1),
          ).at(hover: state.hover, press: state.press);

          return FocusRing(
            visible: state.focus,
            radius: radius,
            child: DecoratedBox(
              decoration: boxShape(
                radius: radius,
                color: background,
                border: style.border,
              ),
              child: IconTheme.merge(
                data: IconThemeData(color: foreground, size: style.iconSize),
                child: DefaultTextStyle(
                  style: style.textStyle!.copyWith(color: foreground),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: height,
                      minWidth: expand ? double.infinity : height,
                    ),
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: style.padding!),
                      child: _content(style.gap!),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _content(double gap) {
    final leading = this.leading;
    final trailing = this.trailing;
    return Stack(
      alignment: Alignment.center,
      children: [
        Visibility(
          visible: !loading,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          maintainSemantics: true,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: gap,
            children: [
              ?leading,
              if (semanticLabel == null)
                Flexible(child: child)
              else
                Flexible(child: ExcludeSemantics(child: child)),
              ?trailing,
            ],
          ),
        ),
        if (loading) const CSpinner(size: CSize.sm),
      ],
    );
  }
}
