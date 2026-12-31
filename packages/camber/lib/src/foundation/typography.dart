import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text styles of a theme, ready to use. Read them with `context.text`.
///
/// They carry no color, so text keeps the color of what is around it.
///
/// Text is set in Inter, which comes with Camber, or in San Francisco in iOS
/// and macOS apps. Give a [fontFamily] to use your own font everywhere.
@immutable
class CTextValues {
  /// Creates a type scale in one font.
  const new({
    this.fontFamily,
    this.fontFamilyFallback,
    this.headingFont,
    this.codeFont,
    this.changes = const CTypography(),
  });

  /// Your own font for all text, or null for the default.
  final String? fontFamily;

  /// Fonts to try for characters missing from the main one.
  final List<String>? fontFamilyFallback;

  /// The font of titles, or null for [fontFamily].
  final String? headingFont;

  /// The font of code, or null for the default of the device.
  final String? codeFont;

  /// What the theme changes about each size.
  final CTypography changes;

  // Null means the system font. Browsers don't give Flutter access to it, so
  // the web always uses Inter.
  static String? get _defaultFamily => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS when !kIsWeb => null,
    _ => 'packages/camber/Inter',
  };

  /// 12 on 16. Captions and small chips.
  TextStyle get xs => _style(12, 16).merge(changes.xs);

  /// 14 on 20. Descriptions.
  TextStyle get sm => _style(14, 20).merge(changes.sm);

  /// 16 on 24. Body text and labels.
  TextStyle get base => _style(16, 24).merge(changes.base);

  /// 18 on 28. Card and dialog titles.
  TextStyle get lg => _style(18, 28).merge(changes.lg);

  /// 24 on 32. Section titles.
  TextStyle get xl => heading(_style(24, 32, spacing: -.3)).merge(changes.xl);

  /// 34 on 40. Page titles.
  TextStyle get xxl => heading(_style(34, 40, spacing: -.7)).merge(changes.xxl);

  /// [style] in the font of titles.
  TextStyle heading(TextStyle style) =>
      headingFont == null ? style : style.copyWith(fontFamily: headingFont);

  /// [sm] in the font of code.
  TextStyle get code => sm.copyWith(
    fontFamily: codeFont ?? 'monospace',
    fontFamilyFallback: const ['Menlo', 'Roboto Mono', 'monospace'],
  );

  TextStyle _style(double size, double line, {double spacing = 0}) => TextStyle(
    // Everything but the color, which comes from the surrounding text.
    fontFamily: fontFamily ?? _defaultFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: size,
    height: line / size,
    letterSpacing: spacing,
    fontWeight: FontWeight.w400,
    textBaseline: TextBaseline.alphabetic,
    leadingDistribution: TextLeadingDistribution.even,
    decoration: TextDecoration.none,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CTextValues &&
          other.fontFamily == fontFamily &&
          other.headingFont == headingFont &&
          other.codeFont == codeFont &&
          other.changes == changes &&
          listEquals(other.fontFamilyFallback, fontFamilyFallback);

  @override
  int get hashCode => Object.hash(
    fontFamily,
    headingFont,
    codeFont,
    changes,
    fontFamilyFallback == null ? null : Object.hashAll(fontFamilyFallback!),
  );
}

/// Changes the text sizes of a theme. Everything you leave out stays the same.
///
/// ```dart
/// CThemeData(
///   typography: .new(xxl: TextStyle(fontSize: 40, height: 1.1)),
/// )
/// ```
///
/// For another font, `CThemeData.font` is enough.
@immutable
class CTypography {
  /// Creates a partial scale.
  const new({this.xs, this.sm, this.base, this.lg, this.xl, this.xxl});

  /// Captions and small chips.
  final TextStyle? xs;

  /// Descriptions.
  final TextStyle? sm;

  /// Body text and labels.
  final TextStyle? base;

  /// Card and dialog titles.
  final TextStyle? lg;

  /// Section titles.
  final TextStyle? xl;

  /// Page titles.
  final TextStyle? xxl;

  /// These changes, with [closer] on top.
  CTypography merge(CTypography? closer) => closer == null
      ? this
      : CTypography(
          xs: xs?.merge(closer.xs) ?? closer.xs,
          sm: sm?.merge(closer.sm) ?? closer.sm,
          base: base?.merge(closer.base) ?? closer.base,
          lg: lg?.merge(closer.lg) ?? closer.lg,
          xl: xl?.merge(closer.xl) ?? closer.xl,
          xxl: xxl?.merge(closer.xxl) ?? closer.xxl,
        );

  @override
  bool operator ==(Object other) =>
      other is CTypography &&
      other.xs == xs &&
      other.sm == sm &&
      other.base == base &&
      other.lg == lg &&
      other.xl == xl &&
      other.xxl == xxl;

  @override
  int get hashCode => Object.hash(xs, sm, base, lg, xl, xxl);
}

/// Shorthands for the weights Camber uses.
extension CTextStyles on TextStyle {
  /// Weight 500, for labels and titles.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  /// Weight 600, for headings.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);
}
