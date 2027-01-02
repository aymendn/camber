import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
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
    this.group,
    this.header,
    this.content,
    this.separator,
    this.text,
    this.variants,
  });

  /// The box around all items.
  final CPartStyle? group;

  /// The title of each item.
  final CPartStyle? header;

  /// The space around the content. It lines up with the title by default.
  final EdgeInsetsGeometry? content;

  /// The lines between items. Use [CColor.transparent] to remove them.
  final CColor? separator;

  /// The font of plain text in the content.
  final TextStyle? text;

  /// More changes for one variant.
  final Map<CAccordionVariant, CAccordionStyle>? variants;

  @override
  CAccordionStyle merge(CAccordionStyle closer) => CAccordionStyle(
    group: CPartStyle.merge(group, closer.group),
    header: CPartStyle.merge(header, closer.header),
    content: closer.content ?? content,
    separator: closer.separator ?? separator,
    text: text?.merge(closer.text) ?? closer.text,
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CAccordionStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : variants?[when.first];
    return part == null ? this : merge(part);
  }

  @override
  List<Object?> get props => [
    group,
    header,
    content,
    separator,
    text,
    variants,
  ];
}

/// One item of a [CAccordion].
@immutable
class CAccordionItem {
  /// Creates an item.
  const new(
    this.title, {
    required this.child,
    this.leading,
    this.trailing,
    this.enabled = true,
  });

  /// Always visible. Pressing it shows or hides [child].
  final String title;

  /// The content.
  final Widget child;

  /// Shown before the title, usually an icon.
  final Widget? leading;

  /// Shown after the title, such as a status. It moves below the title when
  /// there is no room beside it.
  final Widget? trailing;

  /// Whether it can be opened and closed.
  final bool enabled;
}

/// A list of titles that unfold their content.
///
/// ```dart
/// CAccordion(
///   items: const [
///     CAccordionItem('Shipping', child: Text('Takes two days.')),
///     CAccordionItem('Returns', child: Text('Within 30 days.')),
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
    this.open,
    this.collapsible = true,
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

  /// The indexes of the open items. With it, the accordion no longer decides
  /// itself: store what [onChanged] reports.
  final Set<int>? open;

  /// Whether the last open item can be closed too.
  final bool collapsible;

  /// Called with the indexes of the open items whenever that changes.
  final ValueChanged<Set<int>>? onChanged;

  /// Changes the look of this accordion only.
  final CAccordionStyle? style;

  @override
  State<CAccordion> createState() => _CAccordionState();
}

class _CAccordionState extends State<CAccordion> {
  late Set<int> _own = {...widget.initiallyOpen};

  Set<int> get _open => widget.open ?? _own;

  @override
  void initState() {
    super.initState();
    assert(
      widget.multiple || _open.length <= 1,
      'Only one item can start open unless multiple is true.',
    );
  }

  @override
  void didUpdateWidget(CAccordion oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Start from here if it decides itself again.
    if (widget.open == null && oldWidget.open != null) {
      _own = {...oldWidget.open!};
    }
    if (widget.items.length < oldWidget.items.length) {
      _own.removeWhere((index) => index >= widget.items.length);
    }
  }

  void _toggle(int index) {
    final open = _open;
    if (!widget.collapsible && open.contains(index) && open.length == 1) {
      return;
    }
    final next = open.contains(index)
        ? open.difference({index})
        : {if (widget.multiple) ...open, index};
    if (widget.open == null) setState(() => _own = next);
    widget.onChanged?.call({...next});
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final surface = widget.variant == CAccordionVariant.surface;
    final style = theme.style(
      CAccordionStyle(
        group: surface
            ? const .new(background: .surface, shadow: .surface, radius: .lg)
            : const .new(radius: .scaled(.5)),
        header: .new(
          foreground: .foreground,
          padding: .symmetric(horizontal: surface ? 20 : 12, vertical: 16),
          text: theme.text.base.medium,
        ),
        separator: CColor.separator,
        text: theme.text.base.copyWith(color: theme.colors.muted),
      ),
      widget.style,
      [widget.variant],
    );
    final inset = style.header!.padding!.resolve(Directionality.of(context));

    return CSurface(
      style: style.group!,
      // The fill of a header must not go over the corners.
      clip: surface,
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
                  color: style.separator!.or(.separator).of(context),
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
    final header = style.header!;
    final padding = header.padding!.resolve(Directionality.of(context));
    final leading = item.leading;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MergeSemantics(
          child: Semantics(
            expanded: open,
            child: CPressable(
              onPressed: item.enabled ? onPressed : null,
              pressedScale: 1,
              builder: (context, state) => FocusRing(
                visible: state.focus,
                corners: (header.radius ?? style.group!.radius)?.of(context),
                gap: -2,
                child: Opacity(
                  opacity: header.pressed == null
                      ? 1 - .4 * state.press.clamp(0, 1)
                      : 1,
                  child: CSurface(
                    style: header,
                    ring: false,
                    // Fading is enough here, unless the style says more.
                    state: state.copyWith(
                      hover: header.hovered == null ? 0 : null,
                      press: header.hovered == null && header.pressed == null
                          ? 0
                          : null,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: colors.muted, size: 20),
                      child: Row(
                        spacing: 12,
                        children: [
                          ?leading,
                          Expanded(
                            child: item.trailing == null
                                ? Text(item.title)
                                : Wrap(
                                    spacing: 8,
                                    runSpacing: 2,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      Text(item.title),
                                      item.trailing!,
                                    ],
                                  ),
                          ),
                          CSpringBuilder(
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
        Expand(
          open: open,
          child: Padding(
            padding: style.content ?? padding.copyWith(top: 0),
            child: DefaultTextStyle(
              style: style.text!,
              // Starts below the title, however narrow it is.
              child: Align(
                alignment: AlignmentDirectional.topStart,
                heightFactor: 1,
                child: item.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
