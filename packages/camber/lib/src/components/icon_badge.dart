import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CIconBadge].
@immutable
class CIconBadgeStyle extends CStyle<CIconBadgeStyle> {
  /// Creates a partial style.
  const new({
    this.color,
    this.background,
    this.foreground,
    this.border,
    this.radius,
    this.size,
    this.iconSize,
    this.sizes,
    this.variants,
  });

  /// The main color. Everything else about the paint follows from it.
  final CColor? color;

  /// The fill behind the icon.
  final CColor? background;

  /// The icon color.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The corners.
  final CRadius? radius;

  /// The width and height of the box.
  final double? size;

  /// The size of the icon inside.
  final double? iconSize;

  /// More changes for one size.
  final Map<CSize, CIconBadgeStyle>? sizes;

  /// More changes for one variant.
  final Map<CVariant, CIconBadgeStyle>? variants;

  @override
  CIconBadgeStyle merge(CIconBadgeStyle closer) {
    final repaints = closer.color != null;
    return _merge(closer, repaints: repaints);
  }

  CIconBadgeStyle _merge(CIconBadgeStyle closer, {bool repaints = false}) =>
      CIconBadgeStyle(
        color: closer.color ?? color,
        background: closer.background ?? (repaints ? null : background),
        foreground: closer.foreground ?? (repaints ? null : foreground),
        border: closer.border ?? (repaints ? null : border),
        radius: closer.radius ?? radius,
        size: closer.size ?? size,
        iconSize: closer.iconSize ?? iconSize,
        sizes: mergeStyles(sizes, closer.sizes),
        variants: mergeStyles(variants, closer.variants),
      );

  @override
  CIconBadgeStyle select(List<Enum> when) {
    var result = this;
    for (final part in [
      sizes?[when.whereType<CSize>().firstOrNull],
      variants?[when.whereType<CVariant>().firstOrNull],
    ]) {
      if (part != null) {
        result = result._merge(part.select(when), repaints: part.color != null);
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
    size,
    iconSize,
    sizes,
    variants,
  ];
}

/// A tinted container for an icon, in list rows, dialogs, sheets and cards.
///
/// ```dart
/// CIconBadge(const Icon(checkIcon), color: .success)
/// CIconBadge(const Icon(trashIcon), color: .danger, size: .lg)
/// ```
class CIconBadge extends StatelessWidget {
  /// Creates an icon badge.
  const new(
    this.icon, {
    this.variant = CVariant.soft,
    this.color,
    this.size = CSize.md,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The icon to show.
  final Widget icon;

  /// How much the badge stands out.
  final CVariant variant;

  /// The meaning of the badge. Gray by default, or the accent for
  /// [CVariant.filled].
  final CColor? color;

  /// 36, 44 or 56 across.
  final CSize size;

  /// Read by screen readers. Decorative when omitted.
  final String? semanticLabel;

  /// Changes the look of this badge only.
  final CIconBadgeStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final (extent, iconSize, radius) = switch (size) {
      CSize.sm => (36.0, 18.0, CRadius.sm),
      CSize.md => (44.0, 22.0, CRadius.md),
      CSize.lg => (56.0, 28.0, CRadius.lg),
    };
    final style = theme.style(
      CIconBadgeStyle(
        size: theme.scaled(extent),
        iconSize: iconSize,
        radius: radius,
      ),
      this.style,
      [size, variant],
      CIconBadgeStyle(color: color),
    );
    final box = variant.resolve(
      theme.colors,
      color: style.color,
      own: .new(
        background: style.background,
        foreground: style.foreground,
        border: style.border,
        radius: style.radius,
        size: Size.square(style.size!),
      ),
    );
    final content = CSurface(
      style: box,
      child: Center(
        child: IconTheme.merge(
          data: IconThemeData(size: style.iconSize),
          child: icon,
        ),
      ),
    );
    if (semanticLabel case final label?) {
      return Semantics(
        label: label,
        image: true,
        excludeSemantics: true,
        child: content,
      );
    }
    return ExcludeSemantics(child: content);
  }
}
