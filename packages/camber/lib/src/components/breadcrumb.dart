import 'dart:math' as math;

import 'package:camber/src/components/menu.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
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
  const new(this.label, {this.leading, this.onPressed});

  /// The name of the page.
  final String label;

  /// An icon before the label, such as a house.
  final Widget? leading;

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
  const new({
    required this.items,
    this.maxVisible = 4,
    this.separator,
    this.style,
    super.key,
  }) : assert(maxVisible >= 2, 'Show at least the first and the last step.');

  /// The steps, from the top to the current page.
  final List<CCrumb> items;

  /// How many steps to show at most.
  final int maxVisible;

  /// Between two steps, instead of the arrow, such as `Text('/')`.
  final Widget? separator;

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

    // A finger needs 44 for something to press.
    final touch = switch (defaultTargetPlatform) {
      .android ||
      .iOS ||
      .fuchsia => math.max<double>(0, 44 - (item.padding?.vertical ?? 0)),
      _ => 0.0,
    };
    Widget target(Widget child) => ConstrainedBox(
      constraints: BoxConstraints(minHeight: touch),
      child: Align(widthFactor: 1, heightFactor: 1, child: child),
    );

    Widget crumb(int index) {
      final crumb = items[index];
      final current = index == items.length - 1;
      final leading = crumb.leading;
      final label = leading == null
          ? Text(crumb.label)
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                IconTheme.merge(
                  data: const IconThemeData(size: 16),
                  child: leading,
                ),
                Flexible(child: Text(crumb.label)),
              ],
            );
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
            CSurface(style: item, state: state, child: target(label)),
      );
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Wrap(
        spacing: style.gap!,
        runSpacing: style.gap!,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final (index, step) in [
            if (items.isNotEmpty) crumb(0),
            if (hidden.isNotEmpty)
              CMenu(
                items: [
                  for (final step in hidden)
                    CMenuItem(
                      step.label,
                      leading: step.leading,
                      onPressed: step.onPressed,
                    ),
                ],
                builder: (context, menu) => CPressable(
                  onPressed: menu.toggle,
                  semanticLabel: CLabels.of(context).more,
                  builder: (context, state) => CSurface(
                    style: item,
                    state: state,
                    child: target(const GlyphIcon(Glyph.more, size: 18)),
                  ),
                ),
              ),
            if (items.isNotEmpty)
              for (var i = items.length - tail; i < items.length; i++) crumb(i),
          ].indexed)
            // The arrow stays with its step when the path wraps.
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: style.gap!,
              children: [
                if (index > 0)
                  ExcludeSemantics(
                    child: DefaultTextStyle.merge(
                      style: theme.text.sm.copyWith(color: colors.muted),
                      child: IconTheme.merge(
                        data: IconThemeData(color: colors.muted, size: 14),
                        child: separator ?? const SideArrow(size: 14),
                      ),
                    ),
                  ),
                Flexible(child: step),
              ],
            ),
        ],
      ),
    );
  }
}
