import 'package:flutter/foundation.dart';

/// The sizes shared by components, such as `CButton(size: .sm)`.
enum CSize {
  /// Compact.
  sm,

  /// The default.
  md,

  /// Prominent.
  lg,
}

/// Spacing steps, in logical pixels.
abstract final class CSpacing {
  /// 4
  static const double xs = 4;

  /// 8
  static const double sm = 8;

  /// 12
  static const double md = 12;

  /// 16
  static const double lg = 16;

  /// 24
  static const double xl = 24;

  /// 40
  static const double xxl = 40;
}

/// Corner radii, all scaled from one [base] value.
///
/// A [base] of 0 gives a sharp interface, 8 is the default, and 12 is very
/// round.
@immutable
class CRadii {
  /// Creates a scale from [base], in logical pixels.
  const new([this.base = 8]);

  /// The value every other radius is a multiple of.
  final double base;

  /// Small details. 4 by default.
  double get sm => base * .5;

  /// Checkboxes and other small controls. 8 by default.
  double get md => base;

  /// Slider tracks and small chips. 12 by default.
  double get lg => base * 1.5;

  /// Text fields. 14 by default.
  double get field => base * 1.75;

  /// Cards, dialogs and buttons. 24 by default.
  double get xl => base * 3;

  /// Large buttons. 32 by default.
  double get xxl => base * 4;

  @override
  bool operator ==(Object other) => other is CRadii && other.base == base;

  @override
  int get hashCode => base.hashCode;
}
