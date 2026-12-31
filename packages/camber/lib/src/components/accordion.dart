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
  const new({this.group, this.header, this.content, this.separator, this.text});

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

  @override
  CAccordionStyle merge(CAccordionStyle closer) => CAccordionStyle(
    group: CPartStyle.merge(group, closer.group),
    header: CPartStyle.merge(header, closer.header),
    content: closer.content ?? content,
    separator: closer.separator ?? separator,
    text: text?.merge(closer.text) ?? closer.text,
  );

  @override
  List<Object?> get props => [group, header, content, separator, text];
}

/// One item of a [CAccordion].
@immutable
class CAccordionItem {
  /// Creates an item.
  const new(
    this.title, {
    required this.child,
    this.leading,
    this.enabled = true,
  });

  /// Always visible. Pressing it shows or hides [child].
  final String title;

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
        text: theme.text.base,
      ),
      widget.style,
    );
    final inset = style.header!.padding!.resolve(Directionality.of(context));

    return CSurface(
      style: style.group!,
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
                  color: style.separator!.of(context),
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
                  corners: (header.radius ?? style.group!.radius)?.of(context),
                  gap: -2,
                  child: Opacity(
                    opacity: 1 - .4 * state.press.clamp(0, 1),
                    child: CSurface(
                      style: header,
                      ring: false,
                      // Fading is enough here, unless the style says more.
                      state: header.hovered == null
                          ? state.copyWith(hover: 0, press: 0)
                          : state,
                      child: IconTheme.merge(
                        data: IconThemeData(color: colors.muted, size: 20),
                        child: Row(
                          spacing: 12,
                          children: [
                            ?leading,
                            Expanded(child: Text(item.title)),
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
        ),
        Expand(
          open: open,
          child: Padding(
            padding: style.content ?? padding.copyWith(top: 0),
            child: DefaultTextStyle(
              style: style.text!.copyWith(color: colors.muted),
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
