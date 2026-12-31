import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/field_message.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Internal. The final style of a field. [outer] is the field style of a
/// component made of a field, such as a select.
CFieldStyle resolveFieldStyle(
  BuildContext context,
  CFieldVariant variant, {
  CSize size = CSize.md,
  CFieldStyle? outer,
  CFieldStyle? own,
  bool multiline = false,
}) {
  final theme = CTheme.of(context);
  final raised = variant == CFieldVariant.surface;
  return theme.style(
    CFieldStyle(
      background: switch (variant) {
        CFieldVariant.surface => CColor.field,
        CFieldVariant.inset => CColor.fill,
        CFieldVariant.outline => CColor.transparent,
      },
      foreground: CColor.foreground,
      placeholder: CColor.muted,
      border: variant == CFieldVariant.outline
          ? const CBorder(CColor.border)
          : CBorder.none,
      shadow: raised ? CShadow.field : CShadow.none,
      radius: CRadius.md,
      height: theme.scaled(switch (size) {
        CSize.sm => 40,
        CSize.md => 48,
        CSize.lg => 56,
      }),
      padding: EdgeInsets.symmetric(
        horizontal: size == CSize.sm ? 12 : 14,
        vertical: !multiline
            ? 4
            : size == CSize.sm
            ? 9
            : 12,
      ),
      text: size == CSize.sm ? theme.text.sm : theme.text.base,
      label: theme.text.base.medium,
      error: const CStateStyle(border: CBorder(CColor.danger)),
    ),
    own,
    [size, variant],
    outer?.select([size, variant]),
  );
}

/// The label, description and error around anything that can be filled in.
///
/// Camber's inputs have this already. Use it to give your own the same look.
class CFieldFrame extends StatelessWidget {
  /// Creates a frame around [child].
  const new({
    required this.child,
    this.enabled = true,
    this.label,
    this.description,
    this.error,
    this.counter,
    this.labelStyle,
    super.key,
  });

  /// The input.
  final Widget child;

  /// Whether the input can be used.
  final bool enabled;

  /// Shown above the input. It is not read by screen readers, because the input
  /// should have the same label itself.
  final String? label;

  /// Shown below the input, unless there is an [error].
  final String? description;

  /// What is wrong with the value.
  final String? error;

  /// Shown below, at the end.
  final Widget? counter;

  /// The font of the [label].
  final TextStyle? labelStyle;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final type = theme.text;
    final danger = colors.tone(CColor.danger).softForeground;
    final label = this.label;
    final error = this.error;
    final below = error ?? description;
    final counter = this.counter;

    return _faded(
      theme.disabledOpacity,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.only(left: 6, right: 6, bottom: 6),
                child: CSpringBuilder(
                  target: error == null ? 0 : 1,
                  spring: CSpring.move,
                  builder: (context, wrong, _) => Text(
                    label,
                    style: (labelStyle ?? type.base.medium).copyWith(
                      color: Color.lerp(
                        colors.foreground,
                        danger,
                        wrong.clamp(0, 1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          // Keeps its state when the error comes and goes.
          KeyedSubtree(key: const ValueKey('input'), child: child),
          SpringHeight(
            child: counter == null
                ? FieldMessage(
                    text: below,
                    isError: error != null,
                    padding: const EdgeInsets.only(left: 6, right: 6, top: 6),
                  )
                : Padding(
                    padding: const EdgeInsets.only(left: 6, right: 6, top: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 12,
                      children: [
                        Expanded(
                          child: FieldMessage(
                            text: below,
                            isError: error != null,
                          ),
                        ),
                        DefaultTextStyle(
                          style: type.sm.copyWith(
                            color: colors.muted,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                          child: counter,
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _faded(double opacity, Widget child) =>
      Opacity(opacity: enabled ? 1 : opacity, child: child);
}

/// Internal. The box that is filled in, with its focus ring.
class FieldBox extends StatefulWidget {
  /// Creates a box.
  const new({
    required this.style,
    required this.focused,
    required this.enabled,
    required this.error,
    required this.child,
    this.readOnly = false,
    this.padding,
    super.key,
  });

  /// From [resolveFieldStyle].
  final CFieldStyle style;

  /// Whether it is being filled in.
  final bool focused;

  /// Whether it can be used.
  final bool enabled;

  /// Whether something is wrong with the value.
  final bool error;

  /// Whether it only shows its value.
  final bool readOnly;

  /// Replaces the one in [style].
  final EdgeInsetsGeometry? padding;

  /// The content.
  final Widget child;

  @override
  State<FieldBox> createState() => _FieldBoxState();
}

class _FieldBoxState extends State<FieldBox> {
  bool _hovered = false;

  CPartStyle _box(CFieldStyle style, {bool error = false}) {
    final wrong = !error
        ? null
        : CStateStyle.merge(
            widget.readOnly ? style.readOnly : null,
            style.error,
          );
    final base = wrong ?? (widget.readOnly ? style.readOnly : null);
    final background = base?.background ?? style.background;
    return CPartStyle(
      background: background,
      foreground: base?.foreground ?? style.foreground,
      border: base?.border ?? style.border,
      shadow: base?.shadow ?? style.shadow,
      radius: style.radius,
      text: style.text,
      // Fields don't light up by themselves, unlike buttons.
      hovered: CStateStyle.merge(
        CStateStyle(background: background),
        style.hovered,
      ),
      focused: CStateStyle.merge(style.focused, wrong),
      // The frame around the field fades already.
      disabled: CStateStyle.merge(
        const CStateStyle(opacity: 1),
        style.disabled,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final theme = CTheme.of(context);
    final normalBox = _box(style);
    final errorBox = _box(style, error: true);
    final corners = style.radius!.resolve(
      theme.radius,
      Directionality.maybeOf(context),
    );
    final ownRing = style.focused?.border != null;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: style.height!),
      child: Padding(
        padding: widget.padding ?? style.padding!,
        child: IconTheme.merge(
          data: IconThemeData(color: style.placeholder!.of(context), size: 20),
          child: widget.child,
        ),
      ),
    );
    return MouseRegion(
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: CSpringBuilder(
        target: _hovered ? 1 : 0,
        builder: (context, hover, content) => CSpringBuilder(
          target: widget.focused ? 1 : 0,
          builder: (context, focus, content) => CSpringBuilder(
            target: widget.error ? 1 : 0,
            spring: CSpring.move,
            builder: (context, wrong, content) {
              final t = wrong.clamp(0.0, 1.0);
              final state = CPressState(
                states: {if (!widget.enabled) WidgetState.disabled},
                hover: hover,
                focus: focus,
              );
              final look = t <= 0
                  ? CLook.resolve(normalBox, theme, state)
                  : t >= 1
                  ? CLook.resolve(errorBox, theme, state)
                  : CLook.lerp(
                      CLook.resolve(normalBox, theme, state),
                      CLook.resolve(errorBox, theme, state),
                      t,
                    );
              return FocusRing(
                visible: ownRing ? 0 : focus,
                corners: corners,
                gap: -1,
                color: t <= 0
                    ? null
                    : Color.lerp(theme.colors.focus, theme.colors.danger, t),
                child: Opacity(
                  opacity: look.opacity,
                  child: Transform.scale(
                    scale: look.scale,
                    child: DecoratedBox(
                      decoration: look.decoration(corners),
                      child: IconTheme.merge(
                        data: IconThemeData(color: look.foreground),
                        child: DefaultTextStyle.merge(
                          style: (style.text ?? const TextStyle()).copyWith(
                            color: look.foreground,
                          ),
                          child: content!,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            child: content,
          ),
          child: content,
        ),
        child: content,
      ),
    );
  }
}
