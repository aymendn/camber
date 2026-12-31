import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CPagination].
@immutable
class CPaginationStyle extends CStyle<CPaginationStyle> {
  /// Creates a partial style.
  const new({this.item, this.gap});

  /// Each number and arrow. The current page is `selected`.
  final CPartStyle? item;

  /// The space between items.
  final double? gap;

  @override
  CPaginationStyle merge(CPaginationStyle closer) => CPaginationStyle(
    item: CPartStyle.merge(item, closer.item),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [item, gap];
}

/// Goes through the pages of a long list.
///
/// ```dart
/// CPagination(
///   page: page,
///   pageCount: 20,
///   onChanged: (value) => setState(() => page = value),
/// )
/// ```
///
/// The first page is 1. The row keeps its width while going through the pages,
/// so the arrows stay under the pointer. Where there is little room, it shows
/// fewer numbers, and at last only the current one.
class CPagination extends StatelessWidget {
  /// Creates a row of pages. It is disabled while [onChanged] is null.
  const new({
    required this.page,
    required this.pageCount,
    required this.onChanged,
    this.siblings = 1,
    this.boundaries = 1,
    this.showFirstLast = false,
    this.size = CSize.md,
    this.color,
    this.style,
    super.key,
  }) : assert(pageCount >= 1, 'There is at least one page.'),
       assert(page >= 1 && page <= pageCount, 'There is no such page.'),
       assert(siblings >= 0, 'Use a nonnegative number.'),
       assert(boundaries >= 0, 'Use a nonnegative number.');

  /// The current page, starting with 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to go to.
  final ValueChanged<int>? onChanged;

  /// How many numbers to show on each side of the current page.
  final int siblings;

  /// How many numbers to show at the start and at the end.
  final int boundaries;

  /// Whether to add arrows that go to the first and the last page.
  final bool showFirstLast;

  /// How large it is.
  final CSize size;

  /// The color of the current page. A quiet gray unless set.
  final CColor? color;

  /// Changes the look of this row only.
  final CPaginationStyle? style;

  /// The pages to show, with null for a gap. Always the same number of them.
  static List<int?> _pages(int page, int count, int siblings, int edge) {
    if (count <= (siblings + edge) * 2 + 3) {
      return [for (var i = 1; i <= count; i++) i];
    }
    // Near an end, the numbers in the middle grow into the gap.
    final from = math.max(
      math.min(page - siblings, count - edge - 2 * siblings - 1),
      edge + 2,
    );
    final to = math.min(
      math.max(page + siblings, edge + 2 * siblings + 2),
      count - edge - 1,
    );
    return [
      for (var i = 1; i <= edge; i++) i,
      if (from > edge + 2) null else edge + 1,
      for (var i = from; i <= to; i++) i,
      if (to < count - edge - 1) null else count - edge,
      for (var i = count - edge + 1; i <= count; i++) i,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final style = theme.style(
      CPaginationStyle(
        item: .new(
          radius: size == CSize.sm ? .sm : .md,
          text: switch (size) {
            CSize.sm => theme.text.sm.medium,
            CSize.md => theme.text.base.medium,
            CSize.lg => theme.text.lg.medium,
          },
          selected: const .new(background: .neutral),
        ),
        gap: 4,
      ),
      this.style,
      const [],
      color == null
          ? null
          : CPaginationStyle(
              item: .new(selected: .new(color: color)),
            ),
    );
    final gap = style.gap!;
    final padding = (style.item!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final number = _measure(
      context,
      labels.formatNumber(pageCount),
      style.item!.text!,
    );
    final box = theme.scaled(switch (size) {
      CSize.sm => 32,
      CSize.md => 40,
      CSize.lg => 48,
    });
    final least = math.max<double>(0, box - padding.horizontal);
    // Room for the longest number, inside of the padding.
    var inner = Size(
      math.max(least, number.width + 12),
      math.max(box - padding.vertical, number.height + 4),
    );
    final width = inner.width + padding.horizontal;

    Widget item({
      required Widget child,
      required String? label,
      required int? to,
      bool current = false,
    }) => CPressable(
      semanticLabel: label,
      selected: current,
      onPressed: to == null || onChanged == null
          ? null
          : () {
              if (!current) onChanged!(to);
            },
      builder: (context, state) => Semantics(
        selected: current ? true : null,
        child: CSurface(
          style: style.item!,
          state: state,
          child: SizedBox.fromSize(
            size: inner,
            child: Center(child: child),
          ),
        ),
      ),
    );

    Widget numbered(int page) => item(
      label: labels.pageNumber(labels.formatNumber(page)),
      to: page,
      current: page == this.page,
      child: ExcludeSemantics(
        child: Text(labels.formatNumber(page), maxLines: 1),
      ),
    );

    // Two arrows, close together.
    Widget end({required bool back}) => SizedBox(
      width: 24,
      child: Stack(
        children: [
          SideArrow(back: back, size: 18),
          PositionedDirectional(
            start: 6,
            child: SideArrow(back: back, size: 18),
          ),
        ],
      ),
    );

    Widget row(List<Widget> numbers) => Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
          if (showFirstLast)
            item(
              label: labels.firstPage,
              to: page == 1 ? null : 1,
              child: end(back: true),
            ),
          item(
            label: labels.previous,
            to: page == 1 ? null : page - 1,
            child: const SideArrow(back: true, size: 18),
          ),
          ...numbers,
          item(
            label: labels.next,
            to: page == pageCount ? null : page + 1,
            child: const SideArrow(size: 18),
          ),
          if (showFirstLast)
            item(
              label: labels.lastPage,
              to: page == pageCount ? null : pageCount,
              child: end(back: false),
            ),
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        final arrows = showFirstLast ? 4 : 2;
        for (var less = 0; less <= siblings + boundaries; less++) {
          // First the neighbors go, then all but the first and last page.
          final around = math.max(0, siblings - less);
          final edge = less <= siblings
              ? boundaries
              : math.max(
                  math.min(1, boundaries),
                  boundaries - (less - siblings),
                );
          final pages = _pages(page, pageCount, around, edge);
          if ((pages.length + arrows) * (width + gap) - gap > room) continue;
          return row([
            for (final page in pages)
              if (page != null)
                numbered(page)
              else
                ExcludeSemantics(
                  child: SizedBox(
                    width: width,
                    child: Center(
                      child: GlyphIcon(
                        Glyph.more,
                        size: 16,
                        color: theme.colors.muted,
                      ),
                    ),
                  ),
                ),
          ]);
        }
        // Without numbers, the arrows can be narrow.
        inner = Size(math.max(least, 24), inner.height);
        final arrow = inner.width + padding.horizontal;
        final left = math.max<double>(0, room - arrows * (arrow + gap));
        return row([
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: left),
            child: Opacity(
              opacity: onChanged == null ? theme.disabledOpacity : 1,
              child: CSurface(
                style: CPartStyle(
                  foreground: style.item!.foreground,
                  text: style.item!.text,
                ),
                child: Text(
                  '${labels.formatNumber(page)} / '
                  '${labels.formatNumber(pageCount)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ]);
      },
    );
  }

  static Size _measure(BuildContext context, String number, TextStyle style) {
    final painter = TextPainter(
      // The widest digit, whichever they are.
      text: TextSpan(
        text: number.replaceAll(RegExp('[0-9]'), '8'),
        style: style,
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }
}
