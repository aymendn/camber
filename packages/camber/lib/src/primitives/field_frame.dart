import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/typography.dart';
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
      height: theme.scaled(48),
      padding: EdgeInsets.symmetric(
        horizontal: 14,
        vertical: multiline ? 12 : 4,
      ),
      text: theme.text.base,
      label: theme.text.base.medium,
      error: const CStateStyle(border: CBorder(CColor.danger)),
    ),
    own,
    [variant],
    outer?.select([variant]),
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
    if (label == null && below == null && counter == null) {
      return _faded(theme.disabledOpacity, child);
    }

    return _faded(
      theme.disabledOpacity,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (label != null)
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  style: (labelStyle ?? type.base.medium).copyWith(
                    color: error == null ? colors.foreground : danger,
                  ),
                ),
              ),
            ),
          // Keeps its state when the error comes and goes.
          KeyedSubtree(key: const ValueKey('input'), child: child),
          if (below != null || counter != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: below == null
                        ? const SizedBox()
                        : Semantics(
                            liveRegion: error != null,
                            child: Text(
                              below,
                              style: type.sm.copyWith(
                                color: error == null ? colors.muted : danger,
                              ),
                            ),
                          ),
                  ),
                  if (counter != null)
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

  /// Replaces the one in [style].
  final EdgeInsetsGeometry? padding;

  /// The content.
  final Widget child;

  @override
  State<FieldBox> createState() => _FieldBoxState();
}

class _FieldBoxState extends State<FieldBox> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final style = widget.style;
    final theme = CTheme.of(context);
    final wrong = widget.error ? style.error : null;
    final focused = CStateStyle.merge(style.focused, wrong);
    final ownRing = style.focused?.border != null && wrong == null;
    final background = wrong?.background ?? style.background;
    final box = CPartStyle(
      background: background,
      foreground: wrong?.foreground ?? style.foreground,
      border: wrong?.border ?? style.border,
      shadow: wrong?.shadow ?? style.shadow,
      radius: style.radius,
      text: style.text,
      // Fields don't light up by themselves, unlike buttons.
      hovered: CStateStyle.merge(
        CStateStyle(background: background),
        style.hovered,
      ),
      focused: focused,
      // The frame around the field fades already.
      disabled: CStateStyle.merge(
        const CStateStyle(opacity: 1),
        style.disabled,
      ),
    );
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
          builder: (context, focus, content) => FocusRing(
            visible: ownRing ? 0 : focus,
            corners: style.radius!.resolve(
              theme.radius,
              Directionality.maybeOf(context),
            ),
            gap: -1,
            color: widget.error ? theme.colors.danger : null,
            child: CSurface(
              style: box,
              ring: false,
              state: CPressState(
                states: {if (!widget.enabled) WidgetState.disabled},
                hover: hover,
                focus: focus,
              ),
              child: content,
            ),
          ),
          child: content,
        ),
        child: content,
      ),
    );
  }
}
