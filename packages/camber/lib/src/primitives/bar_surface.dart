// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

double toolbarHeight(BuildContext context) =>
    math.max(56, MediaQuery.textScalerOf(context).scale(18) * 28 / 18 + 12);

/// How tall one line of text is.
double lineHeight(BuildContext context, TextStyle style) {
  final size = style.fontSize ?? 14;
  return (MediaQuery.textScalerOf(context).scale(size) * (style.height ?? 1.3))
      .ceilToDouble();
}

class BarScope extends InheritedWidget {
  const new({
    required this.overlap,
    required super.child,
    this.color,
    this.rail = false,
    this.scrollToTop,
    super.key,
  });

  final bool overlap;
  final bool rail;
  final Color? color;

  /// Scrolls the page to the start.
  final VoidCallback? scrollToTop;

  static BarScope? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<BarScope>();

  @override
  bool updateShouldNotify(BarScope oldWidget) =>
      overlap != oldWidget.overlap ||
      rail != oldWidget.rail ||
      color != oldWidget.color;
}

class BarSurface extends StatelessWidget {
  const new({
    required this.overlap,
    required this.color,
    required this.child,
    this.bottom = false,
    super.key,
  });

  final bool overlap;
  final Color color;
  final Widget child;
  final bool bottom;

  @override
  Widget build(BuildContext context) {
    if (BarBackground.of(context)) return child;
    final separator = CTheme.of(context).colors.separator;
    return ClipRect(
      child: CSpringBuilder(
        target: overlap ? 1 : 0,
        builder: (context, value, child) {
          final glass = value.clamp(0.0, 1.0);
          final line = BorderSide(
            color: separator.withValues(alpha: separator.a * glass),
            width: 0,
          );
          return BackdropFilter(
            enabled: glass > 0,
            filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: color.withValues(alpha: color.a * (1 - .2 * glass)),
                border: glass == 0
                    ? null
                    : bottom
                    ? Border(top: line)
                    : Border(bottom: line),
              ),
              child: child,
            ),
          );
        },
        child: child,
      ),
    );
  }
}

/// Tells the [BarSurface]s in [child] that something behind them already draws
/// the bar.
class BarBackground extends InheritedWidget {
  const new({required super.child, super.key});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<BarBackground>() != null;

  @override
  bool updateShouldNotify(BarBackground oldWidget) => false;
}
