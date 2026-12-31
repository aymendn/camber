import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How a [CCard] sits on the page.
enum CCardVariant {
  /// Raised, for content on the page.
  elevated,

  /// Flat, for content inside another card.
  filled,

  /// Only an outline.
  outlined,
}

/// The look of a [CCard].
@immutable
class CCardStyle extends CStyle<CCardStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.radius,
    this.padding,
    this.title,
    this.description,
    this.hovered,
    this.focused,
    this.pressed,
    this.selected,
    this.disabled,
    this.variants,
  });

  /// The fill.
  final CColor? background;

  /// Text and icons.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners. [CRadius.lg] by default.
  final CRadius? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// While a mouse is over it, if it can be pressed.
  final CStateStyle? hovered;

  /// While it has the keyboard focus.
  final CStateStyle? focused;

  /// While it is held down.
  final CStateStyle? pressed;

  /// While it is chosen.
  final CStateStyle? selected;

  /// While it can't be pressed.
  final CStateStyle? disabled;

  /// More changes for one variant.
  final Map<CCardVariant, CCardStyle>? variants;

  @override
  CCardStyle merge(CCardStyle closer) => _merge(
    closer,
    (a, b) => CStateStyle.layer(
      a,
      b,
      repaints: false,
      refills: closer.background != null,
    ),
  );

  CCardStyle _merge(
    CCardStyle closer,
    CStateStyle? Function(CStateStyle? a, CStateStyle? b) state,
  ) => CCardStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    border: closer.border ?? border,
    shadow: closer.shadow ?? shadow,
    radius: closer.radius ?? radius,
    padding: closer.padding ?? padding,
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    hovered: state(hovered, closer.hovered),
    focused: state(focused, closer.focused),
    pressed: state(pressed, closer.pressed),
    selected: CStateStyle.merge(selected, closer.selected),
    disabled: CStateStyle.merge(disabled, closer.disabled),
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CCardStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : variants?[when.first];
    return part == null ? this : _merge(part, CStateStyle.merge);
  }

  @override
  List<Object?> get props => [
    background,
    foreground,
    border,
    shadow,
    radius,
    padding,
    title,
    description,
    hovered,
    focused,
    pressed,
    selected,
    disabled,
    variants,
  ];
}

/// A box that groups related content.
///
/// ```dart
/// CCard(title: 'Storage', description: '12 of 50 GB', child: meter)
/// CCard(onPressed: open, child: preview)
/// ```
class CCard extends StatelessWidget {
  /// Creates a card. It can be pressed if [onPressed] is given.
  const new({
    this.child,
    this.title,
    this.description,
    this.trailing,
    this.actions = const [],
    this.variant = CCardVariant.elevated,
    this.media,
    this.onPressed,
    this.selected,
    this.enabled = true,
    this.clip = false,
    this.focusNode,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The content.
  final Widget? child;

  /// What the card is about.
  final String? title;

  /// More detail, below the [title].
  final String? description;

  /// Shown at the end of the [title].
  final Widget? trailing;

  /// Buttons below the content, in reading order.
  final List<Widget> actions;

  /// How the card sits on the page.
  final CCardVariant variant;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Goes from edge to edge above everything else, such as an image.
  final Widget? media;

  /// Whether it is chosen. Null for a card that can't be.
  final bool? selected;

  /// Whether it can be pressed. It fades otherwise.
  final bool enabled;

  /// Whether to cut off what goes over the corners. A card with [media] always
  /// does.
  final bool clip;

  /// Controls the keyboard focus of a card with [onPressed].
  final FocusNode? focusNode;

  /// Read by screen readers instead of the content.
  final String? semanticLabel;

  /// Changes the look of this card only.
  final CCardStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final raised = variant == CCardVariant.elevated;
    final style = theme.style(
      CCardStyle(
        background: switch (variant) {
          CCardVariant.elevated => CColor.surface,
          CCardVariant.filled => .from(colors.surfaceSecondary),
          CCardVariant.outlined => CColor.transparent,
        },
        border: variant == CCardVariant.outlined
            ? const CBorder(CColor.border)
            : CBorder.none,
        shadow: raised ? CShadow.surface : CShadow.none,
        radius: CRadius.lg,
        padding: const EdgeInsets.all(16),
        title: theme.text.lg.medium,
        description: theme.text.sm.copyWith(color: colors.muted),
        selected: const .new(border: .new(.accent, width: 2)),
      ),
      this.style,
      [variant],
    );
    final box = CPartStyle(
      background: style.background,
      foreground: style.foreground,
      border: style.border,
      shadow: style.shadow,
      radius: style.radius,
      padding: media == null ? style.padding : null,
      text: theme.text.base,
      hovered: style.hovered,
      focused: style.focused,
      pressed: style.pressed,
      selected: style.selected,
      disabled: style.disabled,
    );
    var content = _content(style);
    if (media case final media?) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          media,
          if (content != null) Padding(padding: style.padding!, child: content),
        ],
      );
    }
    if (semanticLabel != null) content = ExcludeSemantics(child: content);
    final clip = this.clip || media != null;
    if (onPressed == null) {
      return Semantics(
        label: semanticLabel,
        selected: selected,
        child: CSurface(
          style: box,
          clip: clip,
          state: CPressState(
            states: {if (!enabled) WidgetState.disabled},
            selected: selected ?? false ? 1 : 0,
          ),
          child: content,
        ),
      );
    }
    return CPressable(
      onPressed: enabled ? onPressed : null,
      selected: selected,
      focusNode: focusNode,
      semanticLabel: semanticLabel,
      pressedScale: pressScale(style.pressed),
      builder: (context, state) => Semantics(
        selected: selected,
        child: CSurface(style: box, state: state, clip: clip, child: content),
      ),
    );
  }

  Widget? _content(CCardStyle style) {
    final title = this.title;
    final description = this.description;
    final hasHeader = title != null || description != null || trailing != null;
    if (!hasHeader && actions.isEmpty) return child;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        if (hasHeader)
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (title != null) Text(title, style: style.title),
                    if (description != null)
                      Text(description, style: style.description),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ?child,
        if (actions.isNotEmpty)
          Wrap(
            alignment: WrapAlignment.end,
            spacing: 8,
            runSpacing: 8,
            children: actions,
          ),
      ],
    );
  }
}
