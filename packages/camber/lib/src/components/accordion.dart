import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How a [CAccordion] sits on the page.
enum CAccordionVariant {
  /// Directly on the page.
  plain,

  /// In a card.
  surface,
}

/// The look of a [CAccordion].
@immutable
class CAccordionStyle extends CStyle<CAccordionStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.separator,
    this.radius,
    this.padding,
    this.textStyle,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The titles.
  final Color? foreground;

  /// The lines between items. Use a transparent color to remove them.
  final Color? separator;

  /// The corner radius.
  final double? radius;

  /// The space around each title. The content lines up with it.
  final EdgeInsetsGeometry? padding;

  /// The titles. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CAccordionStyle merge(CAccordionStyle? other) => other == null
      ? this
      : CAccordionStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          separator: other.separator ?? separator,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    separator,
    radius,
    padding,
    textStyle,
    ...?shadows,
  ];
}

/// One item of a [CAccordion].
@immutable
class CAccordionItem {
  /// Creates an item.
  const new({
    required this.title,
    required this.child,
    this.leading,
    this.enabled = true,
  });

  /// Always visible. Pressing it shows or hides [child].
  final Widget title;

  /// The content.
  final Widget child;

  /// Shown before the title, usually an icon.
  final Widget? leading;

  /// Whether it can be opened and closed.
  final bool enabled;
}

/// A list of titles that unfold their content.
///
/// ```dart
/// CAccordion(
///   items: const [
///     CAccordionItem(title: Text('Shipping'), child: Text('Takes two days.')),
///     CAccordionItem(title: Text('Returns'), child: Text('Within 30 days.')),
///   ],
/// );
/// ```
class CAccordion extends StatefulWidget {
  /// Creates an accordion.
  const new({
    required this.items,
    this.variant = CAccordionVariant.plain,
    this.multiple = false,
    this.initiallyOpen = const {},
    this.onChanged,
    this.style,
    super.key,
  });

  /// The items, from top to bottom.
  final List<CAccordionItem> items;

  /// How the accordion sits on the page.
  final CAccordionVariant variant;

  /// Whether several items can be open at once. Otherwise, opening one closes
  /// the other.
  final bool multiple;

  /// The indexes of the items that start open. At most one, unless [multiple]
  /// is true.
  final Set<int> initiallyOpen;

  /// Called with the indexes of the open items whenever that changes.
  final ValueChanged<Set<int>>? onChanged;

  /// Changes the look of this accordion only.
  final CAccordionStyle? style;

  @override
  State<CAccordion> createState() => _CAccordionState();
}

class _CAccordionState extends State<CAccordion> {
  late Set<int> _open = {...widget.initiallyOpen};

  @override
  void initState() {
    super.initState();
    assert(
      widget.multiple || _open.length <= 1,
      'Only one item can start open unless multiple is true.',
    );
  }

  void _toggle(int index) {
    setState(() {
      _open = _open.contains(index)
          ? _open.difference({index})
          : {if (widget.multiple) ..._open, index};
    });
    widget.onChanged?.call({..._open});
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final surface = widget.variant == CAccordionVariant.surface;
    final style = theme.resolveStyle(
      CAccordionStyle(
        background: surface ? colors.surface : const Color(0x00000000),
        foreground: colors.foreground,
        separator: colors.separator,
        radius: surface ? theme.radii.xl : theme.radii.lg,
        padding: EdgeInsets.symmetric(
          horizontal: surface ? 20 : 12,
          vertical: 16,
        ),
        textStyle: theme.typography.base.medium,
        shadows: surface ? theme.shadows.surface : const [],
      ),
      when: [widget.variant],
      style: widget.style,
    );
    final inset = style.padding!.resolve(Directionality.of(context));

    return DecoratedBox(
      decoration: boxShape(
        radius: style.radius!,
        color: style.background,
        shadows: style.shadows,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, item) in widget.items.indexed) ...[
            if (index > 0)
              Padding(
                padding: EdgeInsets.only(
                  left: surface ? inset.left : 0,
                  right: surface ? inset.right : 0,
                ),
                child: ColoredBox(
                  color: style.separator!,
                  child: const SizedBox(height: 1),
                ),
              ),
            _Item(
              item: item,
              style: style,
              open: _open.contains(index),
              onPressed: () => _toggle(index),
            ),
          ],
        ],
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const new({
    required this.item,
    required this.style,
    required this.open,
    required this.onPressed,
  });

  final CAccordionItem item;
  final CAccordionStyle style;
  final bool open;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final padding = style.padding!.resolve(Directionality.of(context));
    final leading = item.leading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Opacity(
          opacity: item.enabled ? 1 : theme.disabledOpacity,
          child: MergeSemantics(
            child: Semantics(
              expanded: open,
              child: CPressable(
                onPressed: item.enabled ? onPressed : null,
                pressedScale: 1,
                builder: (context, state) => FocusRing(
                  visible: state.focus,
                  radius: style.radius!,
                  gap: -2,
                  child: Opacity(
                    opacity: 1 - .4 * state.press.clamp(0, 1),
                    child: Padding(
                      padding: padding,
                      child: IconTheme.merge(
                        data: IconThemeData(color: colors.muted, size: 20),
                        child: Row(
                          spacing: 12,
                          children: [
                            ?leading,
                            Expanded(
                              child: DefaultTextStyle(
                                style: style.textStyle!.copyWith(
                                  color: style.foreground,
                                ),
                                child: item.title,
                              ),
                            ),
                            SpringBuilder(
                              target: open ? 1 : 0,
                              builder: (context, value, child) =>
                                  Transform.rotate(
                                    angle: value * 3.1416,
                                    child: child,
                                  ),
                              child: const GlyphIcon(Glyph.chevron, size: 18),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Expand(
          open: open,
          child: Padding(
            padding: padding.copyWith(top: 0),
            child: DefaultTextStyle(
              style: theme.typography.base.copyWith(color: colors.muted),
              child: item.child,
            ),
          ),
        ),
      ],
    );
  }
}
