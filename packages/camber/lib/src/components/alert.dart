import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAlert].
@immutable
class CAlertStyle extends CStyle<CAlertStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.radius,
    this.padding,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The icon and title.
  final Color? foreground;

  /// The corner radius.
  final double? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CAlertStyle merge(CAlertStyle? other) => other == null
      ? this
      : CAlertStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    radius,
    padding,
    ...?shadows,
  ];
}

/// A message that stays on the page.
class CAlert extends StatelessWidget {
  /// Creates an alert.
  const new({
    required this.title,
    this.description,
    this.color = CColor.neutral,
    this.icon,
    this.action,
    this.style,
    super.key,
  });

  /// The main message.
  final Widget title;

  /// More detail.
  final Widget? description;

  /// The meaning of the message.
  final CColor color;

  /// Replaces the default icon.
  final Widget? icon;

  /// Shown at the end, usually a small button.
  final Widget? action;

  /// Changes the look of this alert only.
  final CAlertStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CAlertStyle(
        background: colors.surface,
        foreground: colors.tone(color).softForeground,
        radius: theme.radii.xl,
        padding: const EdgeInsets.all(14),
        shadows: theme.shadows.surface,
      ),
      when: [color],
      style: this.style,
    );
    final description = this.description;
    final action = this.action;
    return Semantics(
      container: true,
      child: DecoratedBox(
        decoration: boxShape(
          radius: style.radius!,
          color: style.background,
          shadows: style.shadows,
        ),
        child: Padding(
          padding: style.padding!,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              SizedBox(
                height: 24,
                child: IconTheme.merge(
                  data: IconThemeData(color: style.foreground, size: 20),
                  child: Center(
                    child:
                        icon ??
                        GlyphIcon(switch (color) {
                          CColor.accent || CColor.neutral => Glyph.info,
                          CColor.success => Glyph.check,
                          CColor.warning || CColor.danger => Glyph.alert,
                        }),
                  ),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DefaultTextStyle(
                      style: theme.typography.base.medium.copyWith(
                        color: style.foreground,
                      ),
                      child: title,
                    ),
                    if (description != null)
                      DefaultTextStyle(
                        style: theme.typography.sm.copyWith(
                          color: colors.muted,
                        ),
                        child: description,
                      ),
                  ],
                ),
              ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}
