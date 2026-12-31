import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAlert].
@immutable
class CAlertStyle extends CStyle<CAlertStyle> {
  /// Creates a partial style.
  const new({
    this.color,
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.radius,
    this.padding,
    this.title,
    this.description,
  });

  /// The meaning of the message, which colors the icon and title.
  final CColor? color;

  /// The fill.
  final CColor? background;

  /// The icon and title.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners. [CRadius.lg] by default.
  final CRadius? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  @override
  CAlertStyle merge(CAlertStyle closer) => CAlertStyle(
    color: closer.color ?? color,
    background: closer.background ?? background,
    foreground: closer.foreground ?? (closer.color == null ? foreground : null),
    border: closer.border ?? border,
    shadow: closer.shadow ?? shadow,
    radius: closer.radius ?? radius,
    padding: closer.padding ?? padding,
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
  );

  @override
  List<Object?> get props => [
    color,
    background,
    foreground,
    border,
    shadow,
    radius,
    padding,
    title,
    description,
  ];
}

/// A message that stays on the page.
///
/// ```dart
/// CAlert('Update available', description: 'Restart to install it.')
/// CAlert('Payment failed', color: .danger, trailing: retryButton)
/// ```
class CAlert extends StatelessWidget {
  /// Creates an alert.
  const new(
    this.title, {
    this.description,
    this.color,
    this.leading,
    this.trailing,
    this.style,
    super.key,
  });

  /// The main message.
  final String title;

  /// More detail.
  final String? description;

  /// The meaning of the message. It also picks an icon, unless there is a
  /// [leading] one.
  final CColor? color;

  /// Replaces the icon.
  final Widget? leading;

  /// Shown at the end, usually a small button.
  final Widget? trailing;

  /// Changes the look of this alert only.
  final CAlertStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CAlertStyle(
        color: CColor.neutral,
        background: CColor.surface,
        shadow: CShadow.surface,
        radius: CRadius.lg,
        padding: const EdgeInsets.all(14),
        title: theme.text.base.medium,
        description: theme.text.sm,
      ),
      this.style,
      const [],
      CAlertStyle(color: color),
    );
    final description = this.description;
    final meaning = style.color!;
    return Semantics(
      container: true,
      child: CSurface(
        style: .new(
          background: style.background,
          foreground:
              style.foreground ?? .from(colors.tone(meaning).softForeground),
          border: style.border,
          shadow: style.shadow,
          radius: style.radius,
          padding: style.padding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            SizedBox(
              height: 24,
              child: IconTheme.merge(
                data: const IconThemeData(size: 20),
                child: Center(
                  child:
                      leading ??
                      GlyphIcon(switch (meaning) {
                        CColor.success => Glyph.check,
                        CColor.warning || CColor.danger => Glyph.alert,
                        _ => Glyph.info,
                      }),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: style.title),
                  if (description != null)
                    Text(
                      description,
                      style: style.description!.copyWith(color: colors.muted),
                    ),
                ],
              ),
            ),
            ?trailing,
          ],
        ),
      ),
    );
  }
}
