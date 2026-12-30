import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How much a [CChip] stands out.
enum CChipVariant {
  /// A solid fill.
  primary,

  /// Colored text on gray.
  secondary,

  /// Colored text only.
  tertiary,

  /// Colored text on a tint of the same color.
  soft,
}

/// The look of a [CChip].
@immutable
class CChipStyle extends CStyle<CChipStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.radius,
    this.padding,
    this.textStyle,
  });

  /// The fill.
  final Color? background;

  /// Text and icons.
  final Color? foreground;

  /// The corner radius.
  final double? radius;

  /// The space around the label.
  final EdgeInsetsGeometry? padding;

  /// The label. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  @override
  CChipStyle merge(CChipStyle? other) => other == null
      ? this
      : CChipStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    radius,
    padding,
    textStyle,
  ];
}

/// A small label for a status, category or count.
class CChip extends StatelessWidget {
  /// Creates a chip.
  const new({
    required this.child,
    this.variant = CChipVariant.soft,
    this.color = CColor.neutral,
    this.size = CSize.md,
    this.leading,
    this.trailing,
    this.style,
    super.key,
  });

  /// The label.
  final Widget child;

  /// How much the chip stands out.
  final CChipVariant variant;

  /// The meaning of the chip.
  final CColor color;

  /// The size.
  final CSize size;

  /// Shown before the label.
  final Widget? leading;

  /// Shown after the label.
  final Widget? trailing;

  /// Changes the look of this chip only.
  final CChipStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(color);
    final neutral = theme.colors.neutral;
    final type = theme.typography;
    final (padding, radius, text) = switch (size) {
      CSize.sm => (const EdgeInsets.fromLTRB(8, 2, 8, 2), 1.5, type.xs),
      CSize.md => (const EdgeInsets.fromLTRB(12, 4, 12, 4), 2.0, type.sm),
      CSize.lg => (const EdgeInsets.fromLTRB(16, 6, 16, 6), 3.0, type.base),
    };
    final style = theme.resolveStyle(
      CChipStyle(
        background: switch (variant) {
          CChipVariant.primary => tone.solid,
          CChipVariant.secondary => neutral,
          CChipVariant.tertiary => const Color(0x00000000),
          CChipVariant.soft => color == CColor.neutral ? neutral : tone.soft,
        },
        foreground: variant == CChipVariant.primary
            ? tone.foreground
            : tone.softForeground,
        radius: theme.radii.base * radius,
        padding: padding,
        textStyle: text.medium,
      ),
      when: [size, color, variant],
      style: this.style,
    );
    final leading = this.leading;
    final trailing = this.trailing;
    return DecoratedBox(
      decoration: boxShape(radius: style.radius!, color: style.background),
      child: Padding(
        padding: style.padding!,
        child: IconTheme.merge(
          data: IconThemeData(
            color: style.foreground,
            size: style.textStyle!.fontSize,
          ),
          child: DefaultTextStyle(
            style: style.textStyle!.copyWith(color: style.foreground),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                ?leading,
                Flexible(child: child),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
