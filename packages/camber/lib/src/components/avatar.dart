import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAvatar].
@immutable
class CAvatarStyle extends CStyle<CAvatarStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.size,
    this.radius,
    this.textStyle,
  });

  /// The fill behind the initials.
  final Color? background;

  /// The initials.
  final Color? foreground;

  /// The width and height.
  final double? size;

  /// The corner radius.
  final double? radius;

  /// The initials. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  @override
  CAvatarStyle merge(CAvatarStyle? other) => other == null
      ? this
      : CAvatarStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          size: other.size ?? size,
          radius: other.radius ?? radius,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
        );

  @override
  List<Object?> get props => [background, foreground, size, radius, textStyle];
}

/// A person or thing, as a picture or initials.
class CAvatar extends StatelessWidget {
  /// Creates an avatar.
  const new({
    required this.name,
    this.image,
    this.size = CSize.md,
    this.color = CColor.neutral,
    this.style,
    super.key,
  });

  /// Read by screen readers, and the source of the initials.
  final String name;

  /// The picture. The initials show until it loads, or if it fails.
  final ImageProvider? image;

  /// 40, 48 or 64 across.
  final CSize size;

  /// The color of the initials.
  final CColor color;

  /// Changes the look of this avatar only.
  final CAvatarStyle? style;

  String get _initials => name
      .split(RegExp(r'\s+'))
      .where((word) => word.isNotEmpty)
      .take(2)
      .map((word) => word.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(color);
    final (extent, text) = switch (size) {
      CSize.sm => (40.0, theme.typography.xs),
      CSize.md => (48.0, theme.typography.sm),
      CSize.lg => (64.0, theme.typography.base),
    };
    final style = theme.resolveStyle(
      CAvatarStyle(
        background: color == CColor.neutral ? tone.solid : tone.soft,
        foreground: tone.softForeground,
        size: extent,
        radius: theme.radii.xxl,
        textStyle: text.medium,
      ),
      when: [size, color],
      style: this.style,
    );
    final initials = Center(
      child: Text(
        _initials,
        style: style.textStyle!.copyWith(color: style.foreground),
        textScaler: TextScaler.noScaling,
      ),
    );
    final image = this.image;
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: style.size,
        child: DecoratedBox(
          decoration: boxShape(radius: style.radius!, color: style.background),
          child: image == null
              ? initials
              : ClipRSuperellipse(
                  borderRadius: BorderRadius.circular(style.radius!),
                  child: Image(
                    image: image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => initials,
                    frameBuilder: (_, child, frame, _) => AnimatedSwitcher(
                      duration: const Duration(milliseconds: 200),
                      child: frame == null
                          ? initials
                          : SizedBox.expand(child: child),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
