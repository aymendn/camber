import 'dart:math' as math;

import 'package:camber/src/components/avatar.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAvatarGroup].
@immutable
class CAvatarGroupStyle extends CStyle<CAvatarGroupStyle> {
  /// Creates a partial style.
  const new({
    this.extent,
    this.overlap,
    this.ring,
    this.ringWidth,
    this.overflow,
    this.sizes,
  });

  /// Diameter of a portrait, including the ring.
  final double? extent;

  /// Distance shared by adjacent portraits.
  final double? overlap;

  /// Separates the portraits. Use the color of what is behind them.
  final CColor? ring;

  /// How thick the [ring] is.
  final double? ringWidth;

  /// The count of those who don't fit.
  final CPartStyle? overflow;

  /// More changes for one size.
  final Map<CSize, CAvatarGroupStyle>? sizes;

  @override
  CAvatarGroupStyle merge(CAvatarGroupStyle closer) => CAvatarGroupStyle(
    extent: closer.extent ?? extent,
    overlap: closer.overlap ?? overlap,
    ring: closer.ring ?? ring,
    ringWidth: closer.ringWidth ?? ringWidth,
    overflow: CPartStyle.merge(overflow, closer.overflow),
    sizes: mergeStyles(sizes, closer.sizes),
  );

  @override
  CAvatarGroupStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : sizes?[when.first];
    return part == null ? this : merge(part);
  }

  @override
  List<Object?> get props => [
    extent,
    overlap,
    ring,
    ringWidth,
    overflow,
    sizes,
  ];
}

/// Overlapping portraits with a count for people who do not fit.
class CAvatarGroup extends StatelessWidget {
  /// Shows up to [maxVisible] portraits plus the overflow count.
  const new({
    required this.children,
    this.maxVisible = 4,
    this.size = CSize.md,
    this.extent,
    this.overlap,
    this.ring,
    this.reverse = false,
    this.overflowBuilder,
    this.onOverflowPressed,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(maxVisible > 0, 'Show at least one portrait.'),
       assert(extent == null || extent > 4, 'Leave room for the ring.'),
       assert(overlap == null || overlap >= 0, 'Overlap cannot be negative.');

  /// Portraits in reading order. A [CAvatar] is scaled to fit. Everything else
  /// gets the size of a portrait and is cut to a circle.
  final List<Widget> children;

  /// Maximum number of portraits, excluding the count.
  final int maxVisible;

  /// 32, 40 or 52 across.
  final CSize size;

  /// Diameter including the ring, instead of the one of the [size].
  final double? extent;

  /// Distance shared by adjacent portraits. A quarter of them by default.
  final double? overlap;

  /// Separates the portraits. The page background by default.
  final CColor? ring;

  /// Whether each portrait covers the next one, instead of the one before.
  final bool reverse;

  /// Replaces the count badge.
  final Widget Function(BuildContext, int)? overflowBuilder;

  /// Called when the count is pressed, for example to show everybody.
  final VoidCallback? onOverflowPressed;

  /// Read by screen readers before the portraits, such as "Members".
  final String? semanticLabel;

  /// Changes the look of this group only.
  final CAvatarGroupStyle? style;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final theme = CTheme.of(context);
    final (diameter, text) = switch (size) {
      CSize.sm => (32.0, theme.text.xs),
      CSize.md => (40.0, theme.text.sm),
      CSize.lg => (52.0, theme.text.base),
    };
    final style = theme.style(
      CAvatarGroupStyle(
        extent: diameter,
        ring: .background,
        ringWidth: 2,
        overflow: .new(
          background: .fill,
          foreground: .foreground,
          text: text.medium,
        ),
      ),
      this.style,
      [size],
      CAvatarGroupStyle(extent: extent, overlap: overlap, ring: ring),
    );
    final width = style.extent!;
    final shared = style.overlap ?? width / 4;
    assert(shared < width, 'Overlap must be smaller than the portrait.');
    final step = width - shared;
    final visible = children.take(maxVisible).toList();
    final extra = children.length - visible.length;

    final items = [
      for (final child in visible) _portrait(context, style, child),
      if (extra > 0) _overflow(context, style, extra),
    ];
    final placed = [
      for (final (i, item) in items.indexed)
        PositionedDirectional(
          start: i * step,
          width: width,
          height: width,
          child: item,
        ),
    ];
    return Semantics(
      container: semanticLabel != null,
      explicitChildNodes: semanticLabel != null,
      label: semanticLabel,
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        widthFactor: 1,
        heightFactor: 1,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: SizedBox(
            width: width + (items.length - 1) * step,
            height: width,
            // The last one is painted on top.
            child: Stack(children: reverse ? placed.reversed.toList() : placed),
          ),
        ),
      ),
    );
  }

  Widget _ringed(CAvatarGroupStyle style, CRadius radius, Widget child) =>
      CSurface(
        style: .new(
          background: style.ring,
          radius: radius,
          padding: .all(style.ringWidth!),
        ),
        child: child,
      );

  Widget _portrait(
    BuildContext context,
    CAvatarGroupStyle style,
    Widget child,
  ) {
    if (child is! CAvatar) {
      return _ringed(style, .full, ClipOval(child: child));
    }
    // The ring follows the corners of the portrait.
    final theme = CTheme.of(context);
    final natural = switch (child.size) {
      CSize.sm => 40.0,
      CSize.md => 48.0,
      CSize.lg => 64.0,
    };
    final avatar = theme.style(
      CAvatarStyle(size: natural, radius: .full),
      child.style,
      [child.size],
    );
    final inner = style.extent! - 2 * style.ringWidth!;
    final corner = math.min(theme.corner(avatar.radius!), avatar.size! / 2);
    return _ringed(
      style,
      .all(corner * inner / avatar.size! + style.ringWidth!),
      FittedBox(child: child),
    );
  }

  Widget _overflow(BuildContext context, CAvatarGroupStyle style, int extra) {
    final count = CLabels.of(context).formatNumber(extra);
    final part = style.overflow!;
    var badge =
        overflowBuilder?.call(context, extra) ??
        CSurface(
          style: CPartStyle.merge(const .new(radius: .full), part)!,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                // The plus stays in front, also in a page from right to left.
                child: Text('+$count', textDirection: TextDirection.ltr),
              ),
            ),
          ),
        );
    if (overflowBuilder != null) badge = ClipOval(child: badge);
    if (onOverflowPressed != null) {
      badge = CPressable.child(
        onPressed: onOverflowPressed,
        radius: .full,
        child: badge,
      );
    }
    return _ringed(
      style,
      overflowBuilder == null ? part.radius ?? .full : .full,
      badge,
    );
  }
}
