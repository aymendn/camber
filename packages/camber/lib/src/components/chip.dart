import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CChip].
@immutable
class CChipStyle extends CStyle<CChipStyle> {
  /// Creates a partial style.
  const new({
    this.color,
    this.background,
    this.foreground,
    this.border,
    this.radius,
    this.padding,
    this.text,
    this.hovered,
    this.pressed,
    this.selected,
    this.sizes,
    this.variants,
  });

  /// The main color. Everything else about the paint follows from it.
  final CColor? color;

  /// The fill.
  final CColor? background;

  /// Text and icons.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The corners.
  final CRadius? radius;

  /// The space around the label.
  final EdgeInsetsGeometry? padding;

  /// The font of the label.
  final TextStyle? text;

  /// While a mouse is over it, if it can be pressed.
  final CStateStyle? hovered;

  /// While it is held down.
  final CStateStyle? pressed;

  /// While it is chosen.
  final CStateStyle? selected;

  /// More changes for one size.
  final Map<CSize, CChipStyle>? sizes;

  /// More changes for one variant.
  final Map<CVariant, CChipStyle>? variants;

  @override
  CChipStyle merge(CChipStyle closer) {
    final repaints = closer.color != null;
    return _merge(
      closer,
      repaints: repaints,
      state: (a, b) => CStateStyle.layer(
        a,
        b,
        repaints: repaints,
        refills: closer.background != null,
      ),
    );
  }

  CChipStyle _merge(
    CChipStyle closer, {
    bool repaints = false,
    CStateStyle? Function(CStateStyle? a, CStateStyle? b) state =
        CStateStyle.merge,
  }) => CChipStyle(
    color: closer.color ?? color,
    background: closer.background ?? (repaints ? null : background),
    foreground: closer.foreground ?? (repaints ? null : foreground),
    border: closer.border ?? (repaints ? null : border),
    radius: closer.radius ?? radius,
    padding: closer.padding ?? padding,
    text: text?.merge(closer.text) ?? closer.text,
    hovered: state(hovered, closer.hovered),
    pressed: state(pressed, closer.pressed),
    selected: CStateStyle.merge(selected, closer.selected),
    sizes: mergeStyles(sizes, closer.sizes),
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CChipStyle select(List<Enum> when) {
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
    radius,
    padding,
    text,
    hovered,
    pressed,
    selected,
    sizes,
    variants,
  ];
}

/// A small label for a status, category, filter or count.
///
/// ```dart
/// CChip('Paid', color: .success)
/// CChip('Unread', selected: unread, onPressed: toggle)   // a filter
/// CChip('Flutter', onRemoved: remove)
/// ```
class CChip extends StatelessWidget {
  /// Creates a chip. It can be pressed if [onPressed] is given.
  const new(
    this.label, {
    this.variant = CVariant.soft,
    this.color,
    this.size = CSize.md,
    this.leading,
    this.trailing,
    this.onPressed,
    this.onRemoved,
    this.selected,
    this.enabled = true,
    this.focusNode,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The text.
  final String label;

  /// How much the chip stands out.
  final CVariant variant;

  /// The meaning of the chip. Gray by default, or the accent for
  /// [CVariant.filled].
  final CColor? color;

  /// The size.
  final CSize size;

  /// Shown before the label.
  final Widget? leading;

  /// Shown after the label.
  final Widget? trailing;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Shows a button to remove the chip, and is called when it is pressed.
  final VoidCallback? onRemoved;

  /// Whether it is chosen. Null for chips that can't be.
  final bool? selected;

  /// Whether it can be used. It fades otherwise.
  final bool enabled;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Read by screen readers instead of the [label].
  final String? semanticLabel;

  /// Changes the look of this chip only.
  final CChipStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final type = theme.text;
    final (padding, radius, text) = switch (size) {
      CSize.sm => (const EdgeInsets.fromLTRB(8, 2, 8, 2), .5, type.xs),
      CSize.md => (const EdgeInsets.fromLTRB(12, 4, 12, 4), 2 / 3, type.sm),
      CSize.lg => (const EdgeInsets.fromLTRB(16, 6, 16, 6), 1.0, type.base),
    };
    final style = theme.style(
      CChipStyle(
        radius: .scaled(radius),
        padding: padding,
        text: text.medium,
        selected: const .new(color: .accent),
      ),
      this.style,
      [size, variant],
      // For one that can be chosen, it is the color of being chosen.
      selected == null
          ? CChipStyle(color: color)
          : CChipStyle(selected: color == null ? null : .new(color: color)),
    );
    final box = variant.resolve(
      theme.colors,
      color: style.color,
      own: .new(
        background: style.background,
        foreground: style.foreground,
        border: style.border,
        radius: style.radius,
        text: style.text,
        hovered: style.hovered,
        pressed: style.pressed,
        selected: style.selected,
      ),
    );
    final label = Flexible(
      child: Text(
        this.label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        semanticsLabel: semanticLabel,
      ),
    );
    final inset = style.padding!.resolve(Directionality.of(context));
    final ltr = Directionality.of(context) == TextDirection.ltr;
    final removable = onRemoved != null;
    final states = {if (!enabled) WidgetState.disabled};
    Widget content = Padding(
      padding: !removable
          ? inset
          : ltr
          ? inset.copyWith(right: 0)
          : inset.copyWith(left: 0),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [?leading, label, ?trailing],
      ),
    );
    if (removable) {
      final end = ltr ? inset.right : inset.left;
      content = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(child: content),
          CPressable(
            onPressed: enabled ? onRemoved : null,
            semanticLabel: CLabels.of(context).remove,
            builder: (context, state) => Padding(
              // Easy to hit: it goes up to the edges of the chip.
              padding: EdgeInsetsDirectional.fromSTEB(
                4,
                inset.top,
                end,
                inset.bottom,
              ),
              child: Opacity(
                opacity: .6 + .4 * state.hover.clamp(0, 1),
                child: CSurface(
                  state: state.copyWith(states: const {}, hover: 0, press: 0),
                  style: const .new(radius: .full),
                  child: GlyphIcon(
                    Glyph.close,
                    size: style.text!.fontSize! + 2,
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }
    content = IconTheme.merge(
      data: IconThemeData(size: style.text!.fontSize),
      child: content,
    );
    if (onPressed == null) {
      final surface = CSurface(
        style: box,
        state: CPressState(states: states, selected: selected ?? false ? 1 : 0),
        child: content,
      );
      return selected == null
          ? surface
          : Semantics(selected: selected, enabled: false, child: surface);
    }
    return CPressable(
      onPressed: enabled ? onPressed : null,
      focusNode: focusNode,
      haptic: selected == null ? CHaptic.none : CHaptic.selection,
      selected: selected,
      builder: (context, state) => Semantics(
        selected: selected,
        child: CSurface(style: box, state: state, child: content),
      ),
    );
  }
}
