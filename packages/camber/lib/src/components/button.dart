import 'dart:async';

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/components/tooltip.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/form_scope.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CButton].
///
/// ```dart
/// CButtonStyle(
///   radius: .full,
///   pressed: .new(scale: .95),
///   sizes: {.lg: .new(height: 60)},
///   variants: {.ghost: .new(foreground: .accent)},
/// )
/// ```
@immutable
class CButtonStyle extends CStyle<CButtonStyle> {
  /// Creates a partial style.
  const new({
    this.color,
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.radius,
    this.height,
    this.padding,
    this.gap,
    this.iconSize,
    this.text,
    this.hovered,
    this.focused,
    this.pressed,
    this.disabled,
    this.sizes,
    this.variants,
  });

  /// The main color. Everything else about the paint follows from it.
  final CColor? color;

  /// The fill.
  final CColor? background;

  /// The label and icons.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners. [CRadius.lg] by default.
  final CRadius? radius;

  /// The height. Grows if large text needs more room.
  final double? height;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The space between the icon and the label.
  final double? gap;

  /// The size of icons.
  final double? iconSize;

  /// The font of the label.
  final TextStyle? text;

  /// While a mouse is over it.
  final CStateStyle? hovered;

  /// While it has the keyboard focus.
  final CStateStyle? focused;

  /// While it is held down.
  final CStateStyle? pressed;

  /// While it can't be pressed.
  final CStateStyle? disabled;

  /// More changes for one size.
  final Map<CSize, CButtonStyle>? sizes;

  /// More changes for one variant.
  final Map<CVariant, CButtonStyle>? variants;

  @override
  CButtonStyle merge(CButtonStyle closer) {
    final repaints = closer.color != null;
    CStateStyle? state(CStateStyle? a, CStateStyle? b) => CStateStyle.layer(
      a,
      b,
      repaints: repaints,
      refills: closer.background != null,
    );
    return _merge(closer, repaints: repaints, state: state);
  }

  CButtonStyle _merge(
    CButtonStyle closer, {
    bool repaints = false,
    CStateStyle? Function(CStateStyle? a, CStateStyle? b) state =
        CStateStyle.merge,
  }) => CButtonStyle(
    color: closer.color ?? color,
    background: closer.background ?? (repaints ? null : background),
    foreground: closer.foreground ?? (repaints ? null : foreground),
    border: closer.border ?? (repaints ? null : border),
    shadow: closer.shadow ?? shadow,
    radius: closer.radius ?? radius,
    height: closer.height ?? height,
    padding: closer.padding ?? padding,
    gap: closer.gap ?? gap,
    iconSize: closer.iconSize ?? iconSize,
    text: text?.merge(closer.text) ?? closer.text,
    hovered: state(hovered, closer.hovered),
    focused: state(focused, closer.focused),
    pressed: state(pressed, closer.pressed),
    disabled: CStateStyle.merge(disabled, closer.disabled),
    sizes: mergeStyles(sizes, closer.sizes),
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CButtonStyle select(List<Enum> when) {
    var result = this;
    for (final part in [
      sizes?[when.whereType<CSize>().firstOrNull],
      variants?[when.whereType<CVariant>().firstOrNull],
    ]) {
      if (part != null) {
        result = result._merge(
          part.select(when),
          repaints: part.color != null,
          state: part.color == null
              ? CStateStyle.merge
              : (a, b) => CStateStyle.layer(a, b, repaints: true),
        );
      }
    }
    return result;
  }

  @override
  List<Object?> get props => [
    color,
    background,
    foreground,
    border,
    shadow,
    radius,
    height,
    padding,
    gap,
    iconSize,
    text,
    hovered,
    focused,
    pressed,
    disabled,
    sizes,
    variants,
  ];
}

/// A button.
///
/// ```dart
/// CButton('Save', onPressed: save)
/// CButton('Cancel', onPressed: cancel, variant: .soft)
/// CButton('Delete', onPressed: delete, color: .danger)
/// CButton('Order', onPressed: order, style: .new(radius: .full))
/// ```
///
/// If [onPressed] returns a future, the button shows progress until it is done
/// and ignores more taps.
class CButton extends StatefulWidget {
  /// Creates a button. It is disabled while [onPressed] is null.
  const new(
    String this._label, {
    required this.onPressed,
    this.haptic,
    this.variant = CVariant.filled,
    this.color,
    this.size = CSize.md,
    this.leading,
    this.trailing,
    this.loading,
    this.expand = false,
    this.style,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.hoverLabel,
    super.key,
  }) : _child = null,
       enabled = true,
       _square = false,
       _submits = false;

  /// Creates a square button with only an icon. The [label] is for screen
  /// readers.
  const new icon(
    Widget icon, {
    required String label,
    required this.onPressed,
    this.haptic,
    this.variant = CVariant.ghost,
    this.color,
    this.size = CSize.md,
    this.loading,
    this.style,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.hoverLabel,
    super.key,
  }) : _child = icon,
       enabled = true,
       _label = null,
       semanticLabel = label,
       leading = null,
       trailing = null,
       expand = false,
       _square = true,
       _submits = false;

  /// Creates the button that submits the `CForm` around it.
  const new submit(
    String this._label, {
    this.haptic,
    this.variant = CVariant.filled,
    this.color,
    this.size = CSize.md,
    this.leading,
    this.trailing,
    this.loading,
    this.expand = true,
    this.style,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.enabled = true,
    this.hoverLabel,
    super.key,
  }) : _child = null,
       onPressed = null,
       onLongPress = null,
       _square = false,
       _submits = true;

  /// Creates a button with any content.
  const new custom({
    required Widget this._child,
    required this.onPressed,
    this.haptic,
    this.variant = CVariant.filled,
    this.color,
    this.size = CSize.md,
    this.loading,
    this.expand = false,
    this.style,
    this.semanticLabel,
    this.focusNode,
    this.autofocus = false,
    this.onLongPress,
    this.hoverLabel,
    super.key,
  }) : _label = null,
       enabled = true,
       leading = null,
       trailing = null,
       _square = false,
       _submits = false;

  final String? _label;
  final Widget? _child;
  final bool _square;
  final bool _submits;

  /// Called when pressed. It may be async.
  final FutureOr<void> Function()? onPressed;

  /// How much the button stands out.
  final CVariant variant;

  /// Called when held down. Offer the same in another place too, because it is
  /// hard to find.
  final VoidCallback? onLongPress;

  /// Whether [CButton.submit] can be pressed. For the others, leave out
  /// [onPressed].
  final bool enabled;

  /// A short text shown while a mouse is over the button.
  final String? hoverLabel;

  /// Overrides the feedback chosen from the color and variant.
  final CHaptic? haptic;

  /// What the button means. The accent for [CVariant.filled] and gray for the
  /// others, unless set.
  final CColor? color;

  /// 40, 48 or 56 high.
  final CSize size;

  /// Shown before the label, usually an icon.
  final Widget? leading;

  /// Shown after the label.
  final Widget? trailing;

  /// Shows a spinner and ignores presses. The button keeps its width.
  ///
  /// By default, this happens while [onPressed] is running. Use false to turn
  /// that off, such as for a button that waits for a dialog.
  final bool? loading;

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

  @override
  State<CButton> createState() => _CButtonState();
}

class _CButtonState extends State<CButton> with AsyncAction<CButton> {
  CButtonStyle _defaults(CThemeValues theme) {
    final size = widget.size;
    final (height, padding, gap, text) = switch (size) {
      CSize.sm => (40.0, 14.0, 6.0, theme.text.sm),
      CSize.md => (48.0, 16.0, 8.0, theme.text.base),
      CSize.lg => (56.0, 20.0, 10.0, theme.text.lg),
    };
    return CButtonStyle(
      radius: size == CSize.lg ? CRadius.xl : CRadius.lg,
      height: theme.scaled(height),
      padding: EdgeInsets.symmetric(
        horizontal: widget._square ? 0 : theme.scaled(padding),
      ),
      gap: gap,
      iconSize: size == CSize.sm ? 18 : 20,
      text: text.medium,
    );
  }

  VoidCallback? get _onPressed {
    if (widget._submits) {
      if (!widget.enabled) return null;
      return () {
        final form = FormScope.maybeOf(context);
        if (form == null) {
          throw FlutterError('CButton.submit has no CForm around it.');
        }
        unawaited(run(form.submit));
      };
    }
    final onPressed = widget.onPressed;
    return onPressed == null ? null : () => run(onPressed);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(_defaults(theme), widget.style, [
      widget.size,
      widget.variant,
    ], CButtonStyle(color: widget.color));
    final loading =
        widget.loading ??
        (busy || widget._submits && FormScope.submittingOf(context));
    final height = style.height!;
    // The padding in a theme is for labels. An icon stays in its square.
    final padding = widget._square
        ? widget.style?.padding ?? EdgeInsets.zero
        : style.padding!;
    final box = widget.variant.resolve(
      theme.colors,
      color: style.color,
      own: CPartStyle(
        background: style.background,
        foreground: style.foreground,
        border: style.border,
        shadow: style.shadow,
        radius: style.radius,
        text: style.text,
        hovered: style.hovered,
        focused: style.focused,
        pressed: style.pressed,
        disabled: style.disabled,
      ),
    );

    final button = CPressable(
      haptic:
          widget.haptic ??
          (style.color == CColor.danger
              ? CHaptic.medium
              : widget.variant == CVariant.filled ||
                    widget.variant == CVariant.soft
              ? CHaptic.light
              : CHaptic.none),
      onPressed: loading ? null : _onPressed,
      pressedScale: pressScale(style.pressed),
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      onLongPress: widget.onLongPress,
      semanticLabel: widget.semanticLabel,
      builder: (context, state) => CSurface(
        style: box,
        // Busy is not the same as disabled.
        state: loading ? state.copyWith(states: const {}) : state,
        child: IconTheme.merge(
          data: IconThemeData(size: style.iconSize),
          child: DefaultTextStyle.merge(
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: height,
                minWidth: widget.expand ? double.infinity : height,
              ),
              child: Padding(
                padding: padding,
                child: _content(style.gap!, loading: loading),
              ),
            ),
          ),
        ),
      ),
    );
    final announced = Semantics(
      liveRegion: loading,
      value: loading ? CLabels.of(context).loading : null,
      child: button,
    );
    final hoverLabel = widget.hoverLabel;
    return MergeSemantics(
      child: hoverLabel == null
          ? announced
          : CTooltip(hoverLabel, child: announced),
    );
  }

  Widget _content(double gap, {required bool loading}) {
    final label = widget._child ?? Text(widget._label!);
    return CSpringBuilder(
      target: loading ? 1 : 0,
      builder: (context, value, child) {
        final progress = value.clamp(0.0, 1.0);
        return Stack(
          alignment: Alignment.center,
          children: [
            IgnorePointer(
              ignoring: loading,
              child: Opacity(
                opacity: 1 - progress,
                alwaysIncludeSemantics: true,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: gap,
                  children: [
                    ?widget.leading,
                    Flexible(
                      child: widget.semanticLabel == null
                          ? label
                          : ExcludeSemantics(child: label),
                    ),
                    ?widget.trailing,
                  ],
                ),
              ),
            ),
            if (loading || progress > 0)
              ExcludeSemantics(
                child: Opacity(
                  opacity: progress,
                  child: Transform.scale(
                    scale: .8 + .2 * progress,
                    child: const CSpinner(size: CSize.sm),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
