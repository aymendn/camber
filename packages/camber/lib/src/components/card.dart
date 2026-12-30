import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How a [CCard] sits on the page.
enum CCardVariant {
  /// Raised, for content on the page.
  primary,

  /// Flat, for content inside another card.
  secondary,

  /// Flat and quieter still.
  tertiary,
}

/// The look of a [CCard].
@immutable
class CCardStyle extends CStyle<CCardStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.border,
    this.radius,
    this.padding,
    this.shadows,
  });

  /// The fill. Accepts a [WidgetStateColor].
  final Color? background;

  /// The outline.
  final BorderSide? border;

  /// The corner radius.
  final double? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CCardStyle merge(CCardStyle? other) => other == null
      ? this
      : CCardStyle(
          background: other.background ?? background,
          border: other.border ?? border,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [background, border, radius, padding, ...?shadows];
}

/// A surface that groups related content.
class CCard extends StatelessWidget {
  /// Creates a card. It can be pressed if [onPressed] is given.
  const new({
    required this.child,
    this.variant = CCardVariant.primary,
    this.onPressed,
    this.style,
    super.key,
  });

  /// The content.
  final Widget child;

  /// How the card sits on the page.
  final CCardVariant variant;

  /// Called when pressed.
  final VoidCallback? onPressed;

  /// Changes the look of this card only.
  final CCardStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CCardStyle(
        background: switch (variant) {
          CCardVariant.primary => colors.surface,
          CCardVariant.secondary => colors.surfaceSecondary,
          CCardVariant.tertiary => colors.surfaceTertiary,
        },
        border: BorderSide.none,
        radius: theme.radii.xl,
        padding: const EdgeInsets.all(16),
        shadows: variant == CCardVariant.primary
            ? theme.shadows.surface
            : const [],
      ),
      when: [variant],
      style: this.style,
    );
    final content = Padding(
      padding: style.padding!,
      child: DefaultTextStyle(
        style: theme.typography.base.copyWith(color: colors.foreground),
        child: IconTheme.merge(
          data: IconThemeData(color: colors.foreground),
          child: child,
        ),
      ),
    );
    Widget surface(Color color) => DecoratedBox(
      decoration: boxShape(
        radius: style.radius!,
        color: color,
        border: style.border,
        shadows: style.shadows,
      ),
      child: content,
    );

    if (onPressed == null) {
      return surface(CStateColors.resolve(style.background, const {}).rest);
    }
    return CPressable(
      onPressed: onPressed,
      builder: (context, state) => FocusRing(
        visible: state.focus,
        radius: style.radius!,
        child: surface(
          CStateColors.resolve(
            style.background,
            state.states,
            highlight: (rest) => Color.alphaBlend(
              colors.foreground.withValues(alpha: .04),
              rest,
            ),
          ).at(hover: state.hover, press: state.press),
        ),
      ),
    );
  }
}
