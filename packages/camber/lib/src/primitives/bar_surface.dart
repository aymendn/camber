// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

double toolbarHeight(BuildContext context) =>
    math.max(56, MediaQuery.textScalerOf(context).scale(18) * 28 / 18 + 12);

double destinationHeight(BuildContext context) =>
    52 + (MediaQuery.textScalerOf(context).scale(12) * 4 / 3).ceilToDouble();

class BarScope extends InheritedWidget {
  const new({
    required this.overlap,
    required super.child,
    this.color,
    this.rail = false,
    super.key,
  });

  final bool overlap;
  final bool rail;
  final Color? color;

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
    final line = BorderSide(
      color: CTheme.of(context).colors.separator,
      width: 0,
    );
    return ClipRect(
      child: BackdropFilter(
        enabled: overlap,
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: overlap ? color.withValues(alpha: color.a * .8) : color,
            border: !overlap
                ? null
                : bottom
                ? Border(top: line)
                : Border(bottom: line),
          ),
          child: child,
        ),
      ),
    );
  }
}
