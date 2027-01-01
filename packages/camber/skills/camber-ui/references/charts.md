# Charts

Plot typed records, compare series and inspect individual readings.

## Plot a trend

Add `camber_charts` alongside `camber`. Provide the original records and two accessors. Numeric and date keys use their actual distance. Categories keep their input order.

```dart
import 'package:camber_charts/camber_charts.dart';

final chart = CAreaChart(
  data: const [(1, 12), (2, 18), (3, 15), (4, 24)],
  x: (sample) => sample.$1,
  y: (sample) => sample.$2,
  semanticLabel: 'Orders by day',
);
```

Use `CLineChart` for a line, `CBarChart` for bars or `CSparkline` for a compact trend. A missing reading breaks the line. Dates and numbers follow the widget locale. Use `xAxis` and `yAxis` formatters for currencies and other units.

## Compare values

Combine `CBarSeries`, `CAreaSeries` and `CLineSeries` inside a `CChart` with one shared scale. Use unique series IDs. Bars can be grouped, stacked or normalized with `barMode: .percent`. Percent stacks require nonnegative values.

Hover, tap or drag across a chart to inspect it. With keyboard focus, use arrow keys to move and Escape to clear. The `onSelected` callback receives the original row and values by series ID. Use `tooltipBuilder` for custom content.

Tap a legend item to hide or restore a series. The scale and stacked totals follow the visible series, and at least one stays visible.

## Mark points and targets

Lines and areas take a `marker`, a `dash` pattern and a `curve`. Areas and bars take a `gradient`. Add a `CChartRule` for a reference line, or give it a `to` value to shade a range.

```dart
import 'package:camber_charts/camber_charts.dart';

final chart = CLineChart(
  data: const [(1, 12), (2, 18), (3, 15), (4, 24)],
  x: (sample) => sample.$1,
  y: (sample) => sample.$2,
  marker: .circle,
  dash: const [6, 4],
  annotations: const [
    CChartRule(y: 15, to: 20, label: 'Target', dash: [4, 3]),
  ],
);
```

## Animate changes

New data moves into place with the spring of the theme. Points and bars follow their x value, series follow their ID and slices follow their label. New points slide in from the edge, new bars grow from zero, and data without a common x value, such as another week, matches by position. Changing direction halfway continues from there.

Wrap a chart in `CChartSwitcher` to crossfade when its type changes. Both follow the motion of the theme and stop when the device asks for reduced motion.

## Show proportions

Use `CDonutChart` for a ring with a center widget or `CDonutChart.pie` for a filled circle. Pass a label and a nonnegative weight for each category.

## Theme all charts

The first series uses the app accent. Add `CChartStyle` to `CThemeData.styles` to change the palette, grid, axis text, markers, gradients, legend, tooltip, locale and ring proportions. A nested `CTheme` can override individual properties.

## API

### CChart

A Cartesian plot. Supply unique series IDs and replace data on updates.

Combine lines, areas and bars on one scale.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Source observations. |
| `x`<br>`X Function(T)` | **Required** | Date, number or category. |
| `series`<br>`List<CChartSeries<T>>` | **Required** | Marks drawn on the shared axes. |
| `xAxis`<br>`CChartAxis<X>?` | `null` | Horizontal domain labels. |
| `yAxis`<br>`CChartAxis<num>` | `const CChartAxis<num>()` | Numeric labels. |
| `height`<br>`double` | `220` | Plot height, excluding its legend. |
| `style`<br>`CChartStyle?` | `null` | Local overrides. |
| `semanticLabel`<br>`String?` | `null` | Screen reader description. |
| `onSelected`<br>`ValueChanged<CChartHit<T, X>?>?` | `null` | Called on inspection changes, including dismissal. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, CChartHit<T, X>)?` | `null` | Custom content for the floating inspector. |
| `legend`<br>`CChartLegend` | `.bottom` | Placement of the key. |
| `annotations`<br>`List<CChartRule>` | `const []` | Labeled reference lines. |
| `barMode`<br>`CBarMode` | `.grouped` | Group or stack bars. |
| `horizontal`<br>`bool` | `false` | Place the category axis on the left. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CLineChart

A single line series.

Plot `data` directly without converting it to points.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Source observations. |
| `x`<br>`X Function(T)` | **Required** | Date, number or category. |
| `y`<br>`num? Function(T)` | **Required** |  |
| `color`<br>`CColor?` | `null` |  |
| `curve`<br>`CChartCurve` | `.linear` |  |
| `marker`<br>`CChartMarker?` | `null` |  |
| `dash`<br>`List<double>` | `const []` |  |
| `xAxis`<br>`CChartAxis<X>?` | `null` | Horizontal domain labels. |
| `yAxis`<br>`CChartAxis<num>` | `const CChartAxis<num>()` | Numeric labels. |
| `height`<br>`double` | `220` | Plot height, excluding its legend. |
| `style`<br>`CChartStyle?` | `null` | Local overrides. |
| `semanticLabel`<br>`String?` | `null` | Screen reader description. |
| `onSelected`<br>`ValueChanged<CChartHit<T, X>?>?` | `null` | Called on inspection changes, including dismissal. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, CChartHit<T, X>)?` | `null` | Custom content for the floating inspector. |
| `annotations`<br>`List<CChartRule>` | `const []` | Labeled reference lines. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CAreaChart

A single area series.

Plot `data` directly without converting it to points.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Source observations. |
| `x`<br>`X Function(T)` | **Required** | Date, number or category. |
| `y`<br>`num? Function(T)` | **Required** |  |
| `color`<br>`CColor?` | `null` |  |
| `gradient`<br>`Gradient?` | `null` |  |
| `curve`<br>`CChartCurve` | `.linear` |  |
| `marker`<br>`CChartMarker?` | `null` |  |
| `dash`<br>`List<double>` | `const []` |  |
| `xAxis`<br>`CChartAxis<X>?` | `null` | Horizontal domain labels. |
| `yAxis`<br>`CChartAxis<num>` | `const CChartAxis<num>()` | Numeric labels. |
| `height`<br>`double` | `220` | Plot height, excluding its legend. |
| `style`<br>`CChartStyle?` | `null` | Local overrides. |
| `semanticLabel`<br>`String?` | `null` | Screen reader description. |
| `onSelected`<br>`ValueChanged<CChartHit<T, X>?>?` | `null` | Called on inspection changes, including dismissal. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, CChartHit<T, X>)?` | `null` | Custom content for the floating inspector. |
| `annotations`<br>`List<CChartRule>` | `const []` | Labeled reference lines. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CBarChart

A single bar series.

Plot `data` directly without converting it to points.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Source observations. |
| `x`<br>`X Function(T)` | **Required** | Date, number or category. |
| `y`<br>`num? Function(T)` | **Required** |  |
| `color`<br>`CColor?` | `null` |  |
| `gradient`<br>`Gradient?` | `null` |  |
| `horizontal`<br>`bool` | `false` | Place the category axis on the left. |
| `xAxis`<br>`CChartAxis<X>?` | `null` | Horizontal domain labels. |
| `yAxis`<br>`CChartAxis<num>` | `const CChartAxis<num>()` | Numeric labels. |
| `height`<br>`double` | `220` | Plot height, excluding its legend. |
| `style`<br>`CChartStyle?` | `null` | Local overrides. |
| `semanticLabel`<br>`String?` | `null` | Screen reader description. |
| `onSelected`<br>`ValueChanged<CChartHit<T, X>?>?` | `null` | Called on inspection changes, including dismissal. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, CChartHit<T, X>)?` | `null` | Custom content for the floating inspector. |
| `annotations`<br>`List<CChartRule>` | `const []` | Labeled reference lines. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CSparkline

A small line for a table cell or metric.

Plot equally spaced readings.

| Parameter | Default | Description |
| --- | --- | --- |
| `values`<br>`List<num?>` | **Required** | Readings in display order. |
| `height`<br>`double` | `32` | Preferred height. |
| `color`<br>`CColor?` | `null` | Stroke color. |
| `semanticLabel`<br>`String?` | `null` | Description for assistive technology. |
| `style`<br>`CChartStyle?` | `null` | Local overrides. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CDonutChart

A proportional ring with optional center content.

Draw a ring.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Categories in clockwise order. |
| `label`<br>`String Function(T)` | **Required** | Category name. |
| `value`<br>`num Function(T)` | **Required** | Nonnegative weight. |
| `child`<br>`Widget?` | `null` | Content inside the ring. |
| `height`<br>`double` | `180` | Diameter, excluding the key. |
| `style`<br>`CChartStyle?` | `null` | Local style overrides. |
| `legend`<br>`CChartLegend` | `.bottom` | Placement of the key. |
| `onSelected`<br>`ValueChanged<T?>?` | `null` | Original category on inspection. |
| `semanticLabel`<br>`String?` | `null` | Description for screen readers. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, T)?` | `null` | Replace the inspector content for a category. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |

#### CDonutChart.pie

Fill the center.

| Parameter | Default | Description |
| --- | --- | --- |
| `data`<br>`List<T>` | **Required** | Categories in clockwise order. |
| `label`<br>`String Function(T)` | **Required** | Category name. |
| `value`<br>`num Function(T)` | **Required** | Nonnegative weight. |
| `height`<br>`double` | `180` | Diameter, excluding the key. |
| `style`<br>`CChartStyle?` | `null` | Local style overrides. |
| `legend`<br>`CChartLegend` | `.bottom` | Placement of the key. |
| `onSelected`<br>`ValueChanged<T?>?` | `null` | Original category on inspection. |
| `semanticLabel`<br>`String?` | `null` | Description for screen readers. |
| `tooltipBuilder`<br>`Widget Function(BuildContext, T)?` | `null` | Replace the inspector content for a category. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CChartAxis

Labels and visibility for an axis.

Customize how the original domain values are shown.

| Parameter | Default | Description |
| --- | --- | --- |
| `format`<br>`String Function(X)?` | `null` | Overrides the default label. |
| `visible`<br>`bool` | `true` | Hides ticks and labels when false. |
| `categorical`<br>`bool` | `false` | Space numeric or date keys evenly in input order. |



### CChartStyle

Partial chart defaults for CThemeData.styles or one chart.

Creates a partial style.

| Parameter | Default | Description |
| --- | --- | --- |
| `palette`<br>`List<CColor>?` | `null` | Series colors in declaration order. |
| `grid`<br>`CColor?` | `null` | Horizontal reference lines. |
| `lineWidth`<br>`double?` | `null` | Width of line and area outlines. |
| `barRadius`<br>`CRadius?` | `null` | Rounding on exposed bar ends. |
| `label`<br>`CColor?` | `null` | Axis text color. |
| `tooltip`<br>`CPartStyle?` | `null` | Inspector surface, padding and typography. |
| `legend`<br>`CPartStyle?` | `null` | Interactive legend item. |
| `guide`<br>`CColor?` | `null` | Selection guide. |
| `rule`<br>`CColor?` | `null` | Default annotation color. |
| `axisText`<br>`TextStyle?` | `null` | Axis label typography. |
| `markerRadius`<br>`double?` | `null` | Point marker radius. |
| `donutHole`<br>`double?` | `null` | Fraction of the radius inside the ring. |
| `sliceGap`<br>`double?` | `null` | Gap between adjacent arcs in logical pixels. |
| `marker`<br>`CChartMarker?` | `null` | Default line and area markers. |
| `areaGradient`<br>`Gradient?` | `null` | Default area fill. |
| `barGradient`<br>`Gradient?` | `null` | Default bar fill. |
| `tooltipGap`<br>`double?` | `null` | Space between a point and its inspector. |
| `locale`<br>`String?` | `null` | Locale for dates and numbers. Defaults to the widget locale. |



### CChartRule

A labeled reference value.

Include this value in the chart's domain.

| Parameter | Default | Description |
| --- | --- | --- |
| `y`<br>`num` | **Required** | Vertical axis value. |
| `label`<br>`String` | **Required** | Visible description. |
| `color`<br>`CColor?` | `null` | Rule color. |
| `width`<br>`double` | `1` | Boundary thickness. |
| `dash`<br>`List<double>` | `const []` | Alternating painted and skipped lengths. |
| `to`<br>`num?` | `null` | Optional second boundary for a shaded target range. |



### CChartCurve

How the marks between observations are drawn.

| Value | Meaning |
| --- | --- |
| `linear` | Straight segments. |
| `step` | Hold each value until the next observation. |
| `monotone` | Smooth transitions bounded by neighboring values. |


### CChartMarker

Mark every finite sample on a line or area.

| Value | Meaning |
| --- | --- |
| `none` | Only highlight inspected points. |
| `circle` | Solid disc. |
| `square` | Four equal sides. |
| `diamond` | Rotated square. |


### CChartSwitcher

Crossfade when swapping chart widget types in one slot. Use distinct keys when both children have the same runtime type.

Keeps the incoming chart interactive throughout the transition.

| Parameter | Default | Description |
| --- | --- | --- |
| `child`<br>`Widget` | **Required** | The current chart. |
| `key`<br>`Key?` | `null` | Controls how one widget replaces another widget in the tree. |



### CBarMode

Placement of multiple bar series.

| Value | Meaning |
| --- | --- |
| `grouped` | Side by side. |
| `stacked` | Separate positive and negative totals. |
| `percent` | Normalize each nonnegative stack to 100. |


### CChartLegend

Where to show the series key.

| Value | Meaning |
| --- | --- |
| `none` | Hide the key. |
| `bottom` | Under the plot. |

