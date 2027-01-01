/// Charts that share Camber's colors, typography and motion.
library;

import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart' hide TextDirection;

part 'src/common.dart';
part 'src/cartesian.dart';
part 'src/donut.dart';
part 'src/inspect.dart';
part 'src/morph.dart';
part 'src/paint.dart';

/// Partial chart defaults for CThemeData.styles or one chart.
class CChartStyle extends CStyle<CChartStyle> {
  /// Creates a partial style.
  const new({
    this.palette,
    this.grid,
    this.lineWidth,
    this.barRadius,
    this.label,
    this.tooltip,
    this.legend,
    this.guide,
    this.rule,
    this.axisText,
    this.markerRadius,
    this.donutHole,
    this.sliceGap,
    this.marker,
    this.areaGradient,
    this.barGradient,
    this.tooltipGap,
    this.locale,
  });

  /// Inspector surface, padding and typography.
  final CPartStyle? tooltip;

  /// Interactive legend item.
  final CPartStyle? legend;

  /// Selection guide.
  final CColor? guide;

  /// Default annotation color.
  final CColor? rule;

  /// Axis label typography.
  final TextStyle? axisText;

  /// Point marker radius.
  final double? markerRadius;

  /// Fraction of the radius inside the ring.
  final double? donutHole;

  /// Gap between adjacent arcs in logical pixels.
  final double? sliceGap;

  /// Default line and area markers.
  final CChartMarker? marker;

  /// Default area fill.
  final Gradient? areaGradient;

  /// Default bar fill.
  final Gradient? barGradient;

  /// Space between a point and its inspector.
  final double? tooltipGap;

  /// Locale for dates and numbers. Defaults to the widget locale.
  final String? locale;

  /// Series colors in declaration order.
  final List<CColor>? palette;

  /// Horizontal reference lines.
  final CColor? grid;

  /// Width of line and area outlines.
  final double? lineWidth;

  /// Rounding on exposed bar ends.
  final CRadius? barRadius;

  /// Axis text color.
  final CColor? label;

  @override
  CChartStyle merge(CChartStyle closer) => CChartStyle(
    palette: closer.palette ?? palette,
    grid: closer.grid ?? grid,
    lineWidth: closer.lineWidth ?? lineWidth,
    barRadius: closer.barRadius ?? barRadius,
    label: closer.label ?? label,
    tooltip: CPartStyle.merge(tooltip, closer.tooltip),
    legend: CPartStyle.merge(legend, closer.legend),
    guide: closer.guide ?? guide,
    rule: closer.rule ?? rule,
    axisText: axisText?.merge(closer.axisText) ?? closer.axisText,
    markerRadius: closer.markerRadius ?? markerRadius,
    donutHole: closer.donutHole ?? donutHole,
    sliceGap: closer.sliceGap ?? sliceGap,
    marker: closer.marker ?? marker,
    areaGradient: closer.areaGradient ?? areaGradient,
    barGradient: closer.barGradient ?? barGradient,
    tooltipGap: closer.tooltipGap ?? tooltipGap,
    locale: closer.locale ?? locale,
  );
  @override
  List<Object?> get props => [
    ...?palette,
    grid,
    lineWidth,
    barRadius,
    label,
    tooltip,
    legend,
    guide,
    rule,
    axisText,
    markerRadius,
    donutHole,
    sliceGap,
    marker,
    areaGradient,
    barGradient,
    tooltipGap,
    locale,
  ];
}

const _defaults = CChartStyle(
  palette: [.accent, .teal, .amber, .violet, .blue, .orange],
  grid: .separator,
  guide: .muted,
  rule: .muted,
  markerRadius: 3,
  marker: .none,
  donutHole: .68,
  sliceGap: 2,
  tooltipGap: 12,
  tooltip: .new(
    background: .overlay,
    border: .new(.border),
    radius: .md,
    padding: .all(8),
  ),
  legend: .new(
    radius: .sm,
    padding: .symmetric(horizontal: 6, vertical: 5),
    hovered: .new(background: .fill),
  ),
  lineWidth: 2.5,
  barRadius: .sm,
  label: .muted,
);

List<Color> _palette(CThemeValues theme, CChartStyle style) {
  final colors = [for (final c in style.palette!) theme.colors.tone(c).solid];
  if (colors.isEmpty) return [theme.colors.accent];
  return identical(style.palette, _defaults.palette)
      ? colors.toSet().toList()
      : colors;
}

/// Labels and visibility for an axis.
class CChartAxis<X> {
  /// Customize how the original domain values are shown.
  const new({this.format, this.visible = true, this.categorical = false});

  /// Overrides the default label.
  final String Function(X)? format;

  /// Hides ticks and labels when false.
  final bool visible;

  /// Space numeric or date keys evenly in input order.
  final bool categorical;
}

/// How the marks between observations are drawn.
enum CChartCurve {
  /// Straight segments.
  linear,

  /// Hold each value until the next observation.
  step,

  /// Smooth transitions bounded by neighboring values.
  monotone,
}

/// Placement of multiple bar series.
enum CBarMode {
  /// Side by side.
  grouped,

  /// Separate positive and negative totals.
  stacked,

  /// Normalize each nonnegative stack to 100.
  percent,
}

/// Where to show the series key.
enum CChartLegend {
  /// Hide the key.
  none,

  /// Under the plot.
  bottom,
}

/// Mark every finite sample on a line or area.
enum CChartMarker {
  /// Only highlight inspected points.
  none,

  /// Solid disc.
  circle,

  /// Four equal sides.
  square,

  /// Rotated square.
  diamond,
}

/// One series on a shared x axis.
sealed class CChartSeries<T> {
  const new _({
    required this.id,
    required this.label,
    required this.y,
    this.color,
    this.curve = .linear,
    this.dash = const [],
    this.marker,
    this.gradient,
  });

  /// Stable identifier for hit values.
  final String id;

  /// Name in the legend and inspector.
  final String label;

  /// Missing observations break the path.
  final num? Function(T) y;

  /// Overrides the palette slot.
  final CColor? color;

  /// Interpolation between observations.
  final CChartCurve curve;

  /// Shape at each sample.
  final CChartMarker? marker;

  /// Area or bar fill.
  final Gradient? gradient;

  /// Alternating painted and skipped lengths.
  final List<double> dash;
}

/// A line on a shared plot.
class CLineSeries<T> extends CChartSeries<T> {
  /// Creates a line.
  const new({
    required super.id,
    required super.label,
    required super.y,
    super.color,
    super.curve,
    super.dash,
    super.marker,
  }) : super._();
}

/// A line filled to zero.
class CAreaSeries<T> extends CChartSeries<T> {
  /// Creates an area.
  const new({
    required super.id,
    required super.label,
    required super.y,
    super.color,
    super.curve,
    super.marker,
    super.gradient,
    super.dash,
  }) : super._();
}

/// One group or layer of bars.
class CBarSeries<T> extends CChartSeries<T> {
  /// Creates a bar series.
  const new({
    required super.id,
    required super.label,
    required super.y,
    super.color,
    super.gradient,
  }) : super._();
}

/// A labeled reference value.
class CChartRule {
  /// Include this value in the chart's domain.
  const new({
    required this.y,
    required this.label,
    this.color,
    this.width = 1,
    this.dash = const [],
    this.to,
  });

  /// Optional second boundary for a shaded target range.
  final num? to;

  /// Boundary thickness.
  final double width;

  /// Alternating painted and skipped lengths.
  final List<double> dash;

  /// Vertical axis value.
  final num y;

  /// Visible description.
  final String label;

  /// Rule color.
  final CColor? color;
}

/// The original record at the inspected x position.
typedef CChartHit<T, X> = ({T row, X x, Map<String, num?> values});

/// A Cartesian plot. Supply unique series IDs and replace data on updates.
class CChart<T, X extends Object> extends StatelessWidget {
  /// Combine lines, areas and bars on one scale.
  const new({
    required this.data,
    required this.x,
    required this.series,
    this.xAxis,
    this.yAxis = const CChartAxis<num>(),
    this.height = 220,
    this.style,
    this.semanticLabel,
    this.onSelected,
    this.tooltipBuilder,
    this.legend = .bottom,
    this.annotations = const [],
    this.barMode = .grouped,
    this.horizontal = false,
    super.key,
  });

  /// Source observations.
  final List<T> data;

  /// Date, number or category.
  final X Function(T) x;

  /// Marks drawn on the shared axes.
  final List<CChartSeries<T>> series;

  /// Horizontal domain labels.
  final CChartAxis<X>? xAxis;

  /// Numeric labels.
  final CChartAxis<num> yAxis;

  /// Plot height, excluding its legend.
  final double height;

  /// Local overrides.
  final CChartStyle? style;

  /// Screen reader description.
  final String? semanticLabel;

  /// Called on inspection changes, including dismissal.
  final ValueChanged<CChartHit<T, X>?>? onSelected;

  /// Custom content for the floating inspector.
  final Widget Function(BuildContext, CChartHit<T, X>)? tooltipBuilder;

  /// Placement of the key.
  final CChartLegend legend;

  /// Labeled reference lines.
  final List<CChartRule> annotations;

  /// Group or stack bars.
  final CBarMode barMode;

  /// Place the category axis on the left.
  final bool horizontal;

  @override
  Widget build(BuildContext context) => _Visibility(
    ids: [for (final item in series) item.id],
    enabled: legend != .none,
    builder: (hidden, toggle) => _cartesian(context, this, hidden, toggle),
  );
}

/// A single line series.
class CLineChart<T, X extends Object> extends CChart<T, X> {
  /// Plot [data] directly without converting it to points.
  new({
    required super.data,
    required super.x,
    required num? Function(T) y,
    CColor? color,
    CChartCurve curve = .linear,
    CChartMarker? marker,
    List<double> dash = const [],
    super.xAxis,
    super.yAxis,
    super.height,
    super.style,
    super.semanticLabel,
    super.onSelected,
    super.tooltipBuilder,
    super.annotations,
    super.key,
  }) : super(
         legend: .none,
         series: [
           CLineSeries<T>(
             id: 'value',
             label: '',
             y: y,
             color: color,
             curve: curve,
             marker: marker,
             dash: dash,
           ),
         ],
       );
}

/// A single area series.
class CAreaChart<T, X extends Object> extends CChart<T, X> {
  /// Plot [data] directly without converting it to points.
  new({
    required super.data,
    required super.x,
    required num? Function(T) y,
    CColor? color,
    Gradient? gradient,
    CChartCurve curve = .linear,
    CChartMarker? marker,
    List<double> dash = const [],
    super.xAxis,
    super.yAxis,
    super.height,
    super.style,
    super.semanticLabel,
    super.onSelected,
    super.tooltipBuilder,
    super.annotations,
    super.key,
  }) : super(
         legend: .none,
         series: [
           CAreaSeries<T>(
             id: 'value',
             label: '',
             y: y,
             color: color,
             gradient: gradient,
             curve: curve,
             marker: marker,
             dash: dash,
           ),
         ],
       );
}

/// A single bar series.
class CBarChart<T, X extends Object> extends CChart<T, X> {
  /// Plot [data] directly without converting it to points.
  new({
    required super.data,
    required super.x,
    required num? Function(T) y,
    CColor? color,
    Gradient? gradient,
    super.horizontal,
    super.xAxis,
    super.yAxis,
    super.height,
    super.style,
    super.semanticLabel,
    super.onSelected,
    super.tooltipBuilder,
    super.annotations,
    super.key,
  }) : super(
         legend: .none,
         series: [
           CBarSeries<T>(
             id: 'value',
             label: '',
             y: y,
             color: color,
             gradient: gradient,
           ),
         ],
       );
}

/// A small line for a table cell or metric.
class CSparkline extends StatelessWidget {
  /// Plot equally spaced readings.
  const new({
    required this.values,
    this.height = 32,
    this.color,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Readings in display order.
  final List<num?> values;

  /// Preferred height.
  final double height;

  /// Stroke color.
  final CColor? color;

  /// Description for assistive technology.
  final String? semanticLabel;

  /// Local overrides.
  final CChartStyle? style;
  @override
  Widget build(BuildContext context) => CLineChart<int, int>(
    data: List.generate(values.length, (i) => i),
    x: (i) => i,
    y: (i) => values[i],
    color: color,
    height: height,
    style: style,
    semanticLabel: semanticLabel,
    xAxis: const .new(visible: false),
    yAxis: const .new(visible: false),
  );
}
