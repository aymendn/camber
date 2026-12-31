import 'dart:math' as math;

import 'package:camber/src/foundation/labels.dart';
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
    this.style,
    super.key,
  }) : assert(pageCount >= 1, 'There is at least one page.'),
       assert(page >= 1 && page <= pageCount, 'There is no such page.');

  /// The current page, starting with 1.
  final int page;

  /// How many pages there are.
  final int pageCount;

  /// Called with the page to go to.
  final ValueChanged<int>? onChanged;

  /// How many numbers to show on each side of the current page.
  final int siblings;

  /// Changes the look of this row only.
  final CPaginationStyle? style;

  /// The pages to show, with null for a gap. Always the same number of them.
  static List<int?> _pages(int page, int count, int siblings) {
    final slots = siblings * 2 + 5;
    if (count <= slots) return [for (var i = 1; i <= count; i++) i];
    final edge = slots - 2;
    if (page <= siblings + 3) {
      return [for (var i = 1; i <= edge; i++) i, null, count];
    }
    if (page >= count - siblings - 2) {
      return [1, null, for (var i = count - edge + 1; i <= count; i++) i];
    }
    return [
      1,
      null,
      for (var i = page - siblings; i <= page + siblings; i++) i,
      null,
      count,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final style = theme.style(
      CPaginationStyle(
        item: .new(
          radius: .md,
          text: theme.text.base.medium,
          selected: const .new(background: .neutral),
        ),
        gap: 4,
      ),
      this.style,
    );
    final gap = style.gap!;
    final height = theme.scaled(40);
    // Room for the longest number.
    final digits = labels.formatNumber(pageCount).length;
    final width = MediaQuery.textScalerOf(context)
        .scale(20.0 + digits * 10)
        .clamp(height, double.infinity);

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
          child: SizedBox(
            width: width,
            height: height,
            child: Center(child: child),
          ),
        ),
      ),
    );

    Widget number(int page) => item(
      label: null,
      to: page,
      current: page == this.page,
      child: Text(labels.formatNumber(page), maxLines: 1),
    );

    Widget row(List<Widget> numbers) => Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: [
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
        ],
      ),
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth;
        for (var around = siblings; around >= 0; around--) {
          final pages = _pages(page, pageCount, around);
          if ((pages.length + 2) * (width + gap) - gap > room) continue;
          return row([
            for (final page in pages)
              if (page != null)
                number(page)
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
        final left = math.max<double>(0, room - 2 * (width + gap));
        return row([
          ConstrainedBox(
            constraints: BoxConstraints(maxWidth: left),
            child: Text(
              '${labels.formatNumber(page)} / '
              '${labels.formatNumber(pageCount)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style.item!.text,
            ),
          ),
        ]);
      },
    );
  }
}
