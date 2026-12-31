import 'package:camber/src/components/menu.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CBreadcrumb].
@immutable
class CBreadcrumbStyle extends CStyle<CBreadcrumbStyle> {
  /// Creates a partial style.
  const new({this.item, this.gap});

  /// Each step. The last one is `selected`.
  final CPartStyle? item;

  /// The space around the arrows.
  final double? gap;

  @override
  CBreadcrumbStyle merge(CBreadcrumbStyle closer) => CBreadcrumbStyle(
    item: CPartStyle.merge(item, closer.item),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [item, gap];
}

/// One step of a [CBreadcrumb].
@immutable
class CCrumb {
  /// Creates a step.
  const new(this.label, {this.onPressed});

  /// The name of the page.
  final String label;

  /// Goes to the page. Leave it out for the current one.
  final VoidCallback? onPressed;
}

/// Shows where a page is, and the way back up.
///
/// ```dart
/// CBreadcrumb(
///   items: [
///     CCrumb('Projects', onPressed: openProjects),
///     CCrumb('Camber', onPressed: openProject),
///     const CCrumb('Settings'),
///   ],
/// )
/// ```
///
/// With more than [maxVisible] steps, the ones in the middle move into a menu.
class CBreadcrumb extends StatelessWidget {
  /// Creates a path.
  const new({required this.items, this.maxVisible = 4, this.style, super.key})
    : assert(maxVisible >= 2, 'Show at least the first and the last step.');

  /// The steps, from the top to the current page.
  final List<CCrumb> items;

  /// How many steps to show at most.
  final int maxVisible;

  /// Changes the look of this path only.
  final CBreadcrumbStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CBreadcrumbStyle(
        item: .new(
          foreground: .muted,
          radius: .xs,
          padding: const .symmetric(horizontal: 4, vertical: 2),
          text: theme.text.sm.medium,
          hovered: const .new(
            background: .transparent,
            foreground: .foreground,
          ),
          selected: const .new(foreground: .foreground),
        ),
        gap: 2,
      ),
      this.style,
    );
    final item = style.item!;
    // The first one, a menu, and as many of the last ones as fit.
    final tail = items.length <= maxVisible ? items.length - 1 : maxVisible - 1;
    final hidden = items.isEmpty
        ? const <CCrumb>[]
        : items.sublist(1, items.length - tail);

    Widget crumb(CCrumb crumb) {
      final current = crumb == items.last;
      final label = Text(crumb.label);
      if (crumb.onPressed == null) {
        return Semantics(
          selected: current ? true : null,
          child: CSurface(
            style: item,
            state: CPressState(selected: current ? 1 : 0),
            child: label,
          ),
        );
      }
      return CPressable(
        onPressed: crumb.onPressed,
        selected: current,
        builder: (context, state) =>
            CSurface(style: item, state: state, child: label),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: style.gap!,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (index, step) in [
            if (items.isNotEmpty) crumb(items.first),
            if (hidden.isNotEmpty)
              CMenu(
                items: [
                  for (final step in hidden)
                    CMenuItem(step.label, onPressed: step.onPressed),
                ],
                builder: (context, menu) => CPressable(
                  onPressed: menu.toggle,
                  semanticLabel: CLabels.of(context).more,
                  builder: (context, state) => CSurface(
                    style: item,
                    state: state,
                    child: const GlyphIcon(Glyph.more, size: 18),
                  ),
                ),
              ),
            if (items.isNotEmpty)
              for (final step in items.skip(items.length - tail)) crumb(step),
          ].indexed)
            // The arrow stays with its step when the path wraps.
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: style.gap!,
              children: [
                if (index > 0) SideArrow(size: 14, color: colors.muted),
                Flexible(child: step),
              ],
            ),
        ],
      ),
    );
  }
}
