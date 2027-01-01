---
title: Charts
group: Display
order: 12
description: "Plot typed records, compare series and inspect individual readings."
example: charts
demo: 0
---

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

<Api name="CChart"/>

<Api name="CLineChart"/>

<Api name="CAreaChart"/>

<Api name="CBarChart"/>

<Api name="CSparkline"/>

<Api name="CDonutChart"/>

<Api name="CChartAxis"/>

<Api name="CChartStyle"/>

<Api name="CChartRule"/>

<Api name="CChartCurve"/>

<Api name="CChartMarker"/>

<Api name="CChartSwitcher"/>

<Api name="CBarMode"/>

<Api name="CChartLegend"/>
