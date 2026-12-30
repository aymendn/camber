import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The text styles of a theme. They carry no color, so text keeps
/// the color of what is around it.
///
/// Text is set in Inter, which comes with Camber, or in San Francisco in iOS
/// and macOS apps. Give a [fontFamily] to use your own font everywhere.
@immutable
class CTypography {
  /// Creates a type scale in one font.
  const new({this.fontFamily, this.fontFamilyFallback});

  /// Your own font for all text, or null for the default.
  final String? fontFamily;

  /// Fonts to try for characters missing from the main one.
  final List<String>? fontFamilyFallback;

  // Null means the system font. Browsers don't give Flutter access to it, so
  // the web always uses Inter.
  static String? get _defaultFamily => switch (defaultTargetPlatform) {
    TargetPlatform.iOS || TargetPlatform.macOS when !kIsWeb => null,
    _ => 'packages/camber/Inter',
  };

  /// 12 on 16. Captions and small chips.
  TextStyle get xs => _style(12, 16);

  /// 14 on 20. Descriptions.
  TextStyle get sm => _style(14, 20);

  /// 16 on 24. Body text and labels.
  TextStyle get base => _style(16, 24);

  /// 18 on 28. Card and dialog titles.
  TextStyle get lg => _style(18, 28);

  /// 24 on 32. Section titles.
  TextStyle get xl => _style(24, 32, spacing: -.3);

  /// 34 on 40. Page titles.
  TextStyle get xxl => _style(34, 40, spacing: -.7);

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
      other is CTypography &&
          other.fontFamily == fontFamily &&
          listEquals(other.fontFamilyFallback, fontFamilyFallback);

  @override
  int get hashCode => Object.hash(
    fontFamily,
    fontFamilyFallback == null ? null : Object.hashAll(fontFamilyFallback!),
  );
}

/// Shorthands for the weights Camber uses.
extension CTextStyles on TextStyle {
  /// Weight 500, for labels and titles.
  TextStyle get medium => copyWith(fontWeight: FontWeight.w500);

  /// Weight 600, for headings.
  TextStyle get semibold => copyWith(fontWeight: FontWeight.w600);
}
