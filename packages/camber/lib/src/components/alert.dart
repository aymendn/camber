import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How strongly a [CAlert] stands out on the page.
enum CAlertVariant {
  /// Raised on its own surface, with a colored icon and title.
  surface,

  /// Tinted with its color, for banners on top of cards.
  soft,

  /// Only a border around the message.
  outline,
}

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
    this.variants,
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

  /// More changes for one variant.
  final Map<CAlertVariant, CAlertStyle>? variants;

  @override
  CAlertStyle merge(CAlertStyle closer) {
    final repaints = closer.color != null;
    return _merge(closer, repaints: repaints);
  }

  CAlertStyle _merge(CAlertStyle closer, {bool repaints = false}) =>
      CAlertStyle(
        color: closer.color ?? color,
        background: closer.background ?? (repaints ? null : background),
        foreground: closer.foreground ?? (repaints ? null : foreground),
        border: closer.border ?? (repaints ? null : border),
        shadow: closer.shadow ?? shadow,
        radius: closer.radius ?? radius,
        padding: closer.padding ?? padding,
        title: title?.merge(closer.title) ?? closer.title,
        description:
            description?.merge(closer.description) ?? closer.description,
        variants: mergeStyles(variants, closer.variants),
      );

  @override
  CAlertStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : variants?[when.first];
    return part == null
        ? this
        : _merge(part.select(when), repaints: part.color != null);
  }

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
    variants,
  ];
}

/// A message that stays on the page.
///
/// ```dart
/// CAlert('Update available', description: 'Restart to install it.')
/// CAlert('Payment failed', color: .danger, variant: .soft, trailing: retry)
/// ```
class CAlert extends StatelessWidget {
  /// Creates an alert.
  const new(
    this.title, {
    this.description,
    this.variant = CAlertVariant.surface,
    this.color,
    this.leading,
    this.showIcon = true,
    this.trailing,
    this.actions = const [],
    this.onDismissed,
    this.liveRegion = false,
    this.style,
    super.key,
  });

  /// The main message.
  final String title;

  /// More detail.
  final String? description;

  /// How strongly the alert stands out.
  final CAlertVariant variant;

  /// The meaning of the message. It also picks an icon, unless there is a
  /// [leading] one.
  final CColor? color;

  /// Replaces the icon.
  final Widget? leading;

  /// Shown at the end, usually a small button.
  final Widget? trailing;

  /// Whether there is an icon at the start.
  final bool showIcon;

  /// Buttons below the text.
  final List<Widget> actions;

  /// Shows a button that closes the alert. Remove it from the page here.
  final VoidCallback? onDismissed;

  /// Whether screen readers read it when it appears, without moving there.
  final bool liveRegion;

  /// Changes the look of this alert only.
  final CAlertStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CAlertStyle(
        color: CColor.neutral,
        radius: CRadius.lg,
        padding: const EdgeInsets.all(14),
        title: theme.text.base.medium,
        description: theme.text.sm.copyWith(color: colors.muted),
      ),
      this.style,
      [variant],
      CAlertStyle(color: color),
    );
    final description = this.description;
    final meaning = style.color!;
    final plain = meaning == CColor.neutral;
    final tone = colors.tone(meaning);
    final background = switch (variant) {
      CAlertVariant.surface => CColor.surface,
      CAlertVariant.soft => plain ? CColor.neutral : CColor.from(tone.soft),
      CAlertVariant.outline => CColor.transparent,
    };
    final border = switch (variant) {
      CAlertVariant.outline => CBorder(
        plain ? CColor.border : CColor.from(tone.solid.withValues(alpha: .4)),
      ),
      _ => CBorder.none,
    };
    final shadow = variant == CAlertVariant.surface
        ? CShadow.surface
        : CShadow.none;
    final foreground = CColor.from(
      plain ? colors.foreground : tone.softForeground,
    );
    return Semantics(
      container: true,
      liveRegion: liveRegion,
      child: CSurface(
        style: .new(
          background: style.background ?? background,
          foreground: style.foreground ?? foreground,
          border: style.border ?? border,
          shadow: style.shadow ?? shadow,
          radius: style.radius,
          padding: style.padding,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            if (showIcon)
              ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 24),
                child: IconTheme.merge(
                  data: const IconThemeData(size: 20),
                  child: Center(
                    widthFactor: 1,
                    heightFactor: 1,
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
                    Text(description, style: style.description),
                  if (actions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(spacing: 8, runSpacing: 8, children: actions),
                    ),
                ],
              ),
            ),
            ?trailing,
            if (onDismissed != null)
              CButton.icon(
                const GlyphIcon(Glyph.close, size: 18),
                label: CLabels.of(context).dismiss,
                size: CSize.sm,
                style: CButtonStyle(
                  height: 24,
                  foreground: .from(CColor.muted.of(context)),
                ),
                onPressed: onDismissed,
              ),
          ],
        ),
      ),
    );
  }
}
