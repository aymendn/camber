import 'dart:math' as math;

import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// A value for each width range. Missing values inherit from smaller ranges.
@immutable
class CResponsive<T> {
  /// Only the small value is required.
  const new({required this.sm, this.md, this.lg});

  /// The base value.
  final T sm;

  /// The medium override.
  final T? md;

  /// The large override.
  final T? lg;

  /// Resolves a value for an explicit width range.
  T resolve(CSize size) => switch (size) {
    .sm => sm,
    .md => md ?? sm,
    .lg => lg ?? md ?? sm,
  };

  /// Uses the closest [CLayoutBuilder], falling back to the window.
  T of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_LayoutScope>();
    return resolve(
      scope?.size ??
          CTheme.of(context).breakpoints.at(MediaQuery.sizeOf(context).width),
    );
  }
}

/// Responsive values without constructing a [CResponsive] explicitly.
extension CResponsiveContext on BuildContext {
  /// Resolves against the nearest layout or the window.
  T responsive<T>({required T sm, T? md, T? lg}) =>
      CResponsive<T>(sm: sm, md: md, lg: lg).of(this);
}

/// The space offered by a parent.
@immutable
class CLayout {
  const new _(this.width, this.height, this.size);

  /// Available width, falling back to window width when unbounded.
  final double width;

  /// Maximum height, possibly infinite inside a vertical scroll view.
  final double height;

  /// The width range from the active theme.
  final CSize size;

  /// Below the medium breakpoint.
  bool get isSmall => size == .sm;

  /// Between the two breakpoints.
  bool get isMedium => size == .md;

  /// At or above the large breakpoint.
  bool get isLarge => size == .lg;
}

class _LayoutScope extends InheritedWidget {
  const new(this.size, {required super.child});
  final CSize size;

  @override
  bool updateShouldNotify(_LayoutScope oldWidget) => size != oldWidget.size;
}

/// Builds against local constraints and scopes responsive values to this width.
class CLayoutBuilder extends StatelessWidget {
  /// Creates a local responsive scope.
  const new({required this.builder, super.key});

  /// Builds the layout, including when the parent resizes.
  final Widget Function(BuildContext context, CLayout layout) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.hasBoundedWidth
          ? constraints.maxWidth
          : MediaQuery.sizeOf(context).width;
      final size = CTheme.of(context).breakpoints.at(width);
      final layout = CLayout._(width, constraints.maxHeight, size);
      return _LayoutScope(
        size,
        child: Builder(builder: (context) => builder(context, layout)),
      );
    },
  );
}

/// A non-scrolling grid with equal column widths and natural row heights.
class CGrid extends StatelessWidget {
  /// Chooses a positive column count from the grid's own width.
  const new({
    required this.columns,
    required this.children,
    this.gap = 0,
    super.key,
  }) : minItemWidth = null,
       assert(
         gap >= 0 && gap < double.infinity,
         'Use a finite nonnegative gap.',
       );

  /// Fits as many columns as possible, keeping at least one.
  const new auto({
    required double this.minItemWidth,
    required this.children,
    this.gap = 0,
    super.key,
  }) : columns = null,
       assert(
         minItemWidth > 0 && minItemWidth < double.infinity,
         'Use a positive finite minimum width.',
       ),
       assert(
         gap >= 0 && gap < double.infinity,
         'Use a finite nonnegative gap.',
       );

  /// Column counts by width range.
  final CResponsive<int>? columns;

  /// Preferred minimum column width for automatic grids.
  final double? minItemWidth;

  /// Horizontal and vertical spacing.
  final double gap;

  /// Cells in reading order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CLayoutBuilder(
    builder: (context, layout) {
      final width = layout.width;
      final count =
          columns?.resolve(layout.size) ??
          math.max(1, ((width + gap) / (minItemWidth! + gap)).floor());
      assert(count > 0, 'Use a positive column count.');
      final cell = math.max<double>(0, (width - gap * (count - 1)) / count);
      return SizedBox(
        width: width,
        child: Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: cell, child: child),
          ],
        ),
      );
    },
  );
}
