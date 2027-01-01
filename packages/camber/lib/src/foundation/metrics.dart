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

/// How much room controls take.
enum CDensity {
  /// Smaller controls, for dense tools used with a mouse.
  compact(5 / 6),

  /// The default.
  regular(1),

  /// Larger controls.
  comfortable(7 / 6);

  new(this.scale);

  /// What sizes are multiplied by.
  final double scale;
}

/// Minimum widths in logical pixels for medium and large layouts.
class CBreakpoints {
  /// Small layouts use widths below [md].
  const new({this.md = 600, this.lg = 1024})
    : assert(
        md > 0 && lg > md && lg < double.infinity,
        'Use finite breakpoints with 0 < md < lg.',
      );

  /// Start of the medium range.
  final double md;

  /// Start of the large range.
  final double lg;

  /// The range containing [width].
  CSize at(double width) => width < md
      ? .sm
      : width < lg
      ? .md
      : .lg;
}
