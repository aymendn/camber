import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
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
    this.border,
    this.radius,
    this.size,
    this.text,
    this.sizes,
  });

  /// The fill behind the initials.
  final CColor? background;

  /// The initials.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The corners. [CRadius.full] by default, which is round.
  final CRadius? radius;

  /// The width and height.
  final double? size;

  /// The font of the initials.
  final TextStyle? text;

  /// More changes for one size.
  final Map<CSize, CAvatarStyle>? sizes;

  @override
  CAvatarStyle merge(CAvatarStyle closer) => CAvatarStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    border: closer.border ?? border,
    radius: closer.radius ?? radius,
    size: closer.size ?? size,
    text: text?.merge(closer.text) ?? closer.text,
    sizes: mergeStyles(sizes, closer.sizes),
  );

  @override
  CAvatarStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : sizes?[when.first];
    return part == null ? this : merge(part);
  }

  @override
  List<Object?> get props => [
    background,
    foreground,
    border,
    radius,
    size,
    text,
    sizes,
  ];
}

/// A person or thing, as a picture or initials.
///
/// ```dart
/// CAvatar('Ada Lovelace', image: NetworkImage(url))
/// ```
class CAvatar extends StatelessWidget {
  /// Creates an avatar.
  const new(
    this.name, {
    this.image,
    this.size = CSize.md,
    this.color,
    this.fallback,
    this.onPressed,
    this.style,
    super.key,
  });

  /// Read by screen readers, and the source of the initials.
  final String name;

  /// The picture. The initials show until it loads, or if it fails.
  final ImageProvider? image;

  /// 40, 48 or 64 across.
  final CSize size;

  /// Shown instead of the initials, usually an icon.
  final Widget? fallback;

  /// Called when pressed, for example to open a profile.
  final VoidCallback? onPressed;

  /// Tints the initials. Gray by default.
  final CColor? color;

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
    final (extent, text) = switch (size) {
      CSize.sm => (40.0, theme.text.xs),
      CSize.md => (48.0, theme.text.sm),
      CSize.lg => (64.0, theme.text.base),
    };
    final paint = CVariant.soft.paint(theme.colors, color);
    final style = theme.style(
      CAvatarStyle(
        background: paint.background,
        foreground: paint.foreground,
        size: extent,
        radius: CRadius.full,
        text: text.medium,
      ),
      this.style,
      [size],
      color == null
          ? null
          : CAvatarStyle(
              background: paint.background,
              foreground: paint.foreground,
            ),
    );
    final short = _initials;
    final fallback = this.fallback ?? (short.isEmpty ? const _Person() : null);
    final initials = Center(
      child: fallback == null
          ? Text(short, textScaler: TextScaler.noScaling)
          : IconTheme.merge(
              data: IconThemeData(size: style.size! * .5),
              child: fallback,
            ),
    );
    final image = this.image;
    Widget face([CPressState state = CPressState.idle]) => CSurface(
      state: state,
      style: .new(
        background: style.background,
        foreground: style.foreground,
        border: style.border,
        radius: style.radius,
        size: Size.square(style.size!),
        text: style.text,
      ),
      clip: image != null,
      child: image == null
          ? initials
          : Image(
              image: image,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => initials,
              frameBuilder: (_, child, frame, _) => AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: frame == null ? initials : SizedBox.expand(child: child),
              ),
            ),
    );
    if (onPressed != null) {
      return CPressable(
        onPressed: onPressed,
        semanticLabel: name,
        builder: (context, state) => ExcludeSemantics(child: face(state)),
      );
    }
    return Semantics(
      label: name,
      image: true,
      excludeSemantics: true,
      child: face(),
    );
  }
}

/// Somebody without a name.
class _Person extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: Size.square(IconTheme.of(context).size ?? 20),
    painter: _PersonPainter(
      IconTheme.of(context).color ?? CColor.muted.of(context),
    ),
  );
}

class _PersonPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final unit = size.shortestSide / 24;
    final paint = Paint()..color = color;
    canvas
      ..drawCircle(Offset(12 * unit, 8 * unit), 4.5 * unit, paint)
      ..drawRRect(
        RRect.fromLTRBAndCorners(
          3.5 * unit,
          14.5 * unit,
          20.5 * unit,
          21.5 * unit,
          topLeft: Radius.circular(6 * unit),
          topRight: Radius.circular(6 * unit),
          bottomLeft: Radius.circular(3 * unit),
          bottomRight: Radius.circular(3 * unit),
        ),
        paint,
      );
  }

  @override
  bool shouldRepaint(_PersonPainter oldDelegate) => oldDelegate.color != color;
}
