# Camber Charts

Proposed package • January 2027 • [Interactive study](charts.html)

Build for someone adding a chart to a screen they already have. A developer should be able to plot their own records, put the result inside a CCard, and change the app accent without touching chart code. Spend the first release on the parts that tend to become application code today, especially label layout, comparison tooltips and selection.

## What competitors already do well

| Library | What to borrow | Where Camber should differ |
| --- | --- | --- |
| [fl_chart 1.3.2](https://pub.dev/packages/fl_chart/versions/1.3.2/changelog) • [API](https://pub.dev/documentation/fl_chart/latest/fl_chart/) | Line with area fill, bar, pie with cutout, scatter, radar, candles and gauge. Extensive control of drawing, annotations, touch and transforms. Recent releases optimize touch rebuilds and offscreen dots. | Accept application records and calendar dates directly. Keep a single selection model across chart types. Let the theme supply defaults and Flutter widgets supply tooltip content. |
| [Syncfusion](https://pub.dev/packages/syncfusion_flutter_charts) | 30+ types, date and category axes, trackball, zoom, spark charts and live updates. Commercial or eligible community license required. | Use Camber's MIT model and keep the common path small. Recommend Syncfusion today for extensive enterprise requirements. |
| [Graphic](https://pub.dev/packages/graphic) | Declarative mapping, scales, transforms, layered marks and selections. | Offer typed widget constructors first. Let users combine series later without learning a visualization grammar. |
| [Material Charts](https://pub.dev/packages/material_charts) | Accessible examples, interactive editor and ready-made charts. | Integrate with the existing Camber playground, scoped themes and native controls. Avoid introducing Material dependencies. |
| [interactive_chart](https://pub.dev/packages/interactive_chart) | Specialized candle gestures, overlays, pinch and pan. | Keep trading workflows separate until there is demand for session calendars, price precision and synchronized volume. |

### What people ask for

I reviewed the titles of 266 issues in the first six 100-entry pages of [fl_chart's GitHub issue feed](https://api.github.com/repos/imaNNeo/fl_chart/issues?state=all&per_page=100) on January 1, 2027. The snapshot spans entries #1584–#2206, February 2024 to January 2027. Removed 334 pull requests. Count each issue once per matching row, case insensitive, with the patterns below. The rows overlap. These are topics in reports, questions and requests, including closed ones. They cannot measure prevalence among users or prove a bug still exists.

| Topic | Titles | Open then | Title pattern | Evidence and design consequence |
| --- | ---: | ---: | --- | --- |
| Axes and labels | 59 | 23 | axis, axes, title, label, interval, grid | [Overlap](https://github.com/imaNNeo/fl_chart/issues/2061), [bounds](https://github.com/imaNNeo/fl_chart/issues/2178). Measure formatted labels and reserve space automatically. |
| Pointer input | 31 | 16 | touch, tap, hover, gesture, cursor, click | [Pan events](https://github.com/imaNNeo/fl_chart/issues/1940), [live data](https://github.com/imaNNeo/fl_chart/issues/2125). Preserve the selected datum across changes. |
| Tooltips | 26 | 6 | tooltip, tool tip | [Edge placement](https://github.com/imaNNeo/fl_chart/issues/1861), [multiple values](https://github.com/imaNNeo/fl_chart/issues/2019), [custom content](https://github.com/imaNNeo/fl_chart/issues/1612). One shared widget overlay with aligned rows. |
| Navigation | 10 | 3 | zoom, pan with trailing word boundary, scroll | [Visible range](https://github.com/imaNNeo/fl_chart/issues/1928), [range selector](https://github.com/imaNNeo/fl_chart/issues/1906). Expose domain values for linked charts. |
| Boundary data | 9 | 4 | null, empty, nan with trailing word boundary, zero | [All null](https://github.com/imaNNeo/fl_chart/issues/2115), [empty](https://github.com/imaNNeo/fl_chart/issues/2193). Define these states before drawing. |
| Performance | 6 | 4 | performance, lag with trailing word boundary, slow, memory, fps | [Zoom memory](https://github.com/imaNNeo/fl_chart/issues/1937). Build visible labels only and dispose cached painters. |
| Animation | 4 | 1 | animat, transition, interpolat, lerp | [Switching datasets](https://github.com/imaNNeo/fl_chart/issues/2030). Key by identity and crossfade incompatible changes. |

Some needs cross libraries. [Syncfusion users describe scrolling inside lists](https://www.syncfusion.com/forums/181765/scrolling-issues-with-multiple-sfcartesiancharts-in-a-flutter-listview). Test charts inside real scrolling screens. [Pattern requests](https://github.com/imaNNeo/fl_chart/issues/2082) and [tooltip semantics](https://github.com/imaNNeo/fl_chart/issues/1746) justify non-color cues and keyboard inspection from day one. Accessibility is a release requirement regardless of title counts.

## API proposal

These examples specify intended behavior. No chart classes ship yet.

### One series

```dart
typedef Sale = ({DateTime day, double? revenue, double target});

CLineChart(
  data: sales, // List<Sale>
  x: (sale) => sale.day,
  y: (sale) => sale.revenue,
  semanticLabel: 'Daily revenue',
)
```

With [fl_chart](https://pub.dev/documentation/fl_chart/latest/fl_chart/LineChartData-class.html), the equivalent line typically maps records to numeric FlSpots, formats [SideTitles](https://pub.dev/documentation/fl_chart/latest/fl_chart/SideTitles-class.html) back into dates and configures [tooltip items and fit flags](https://pub.dev/documentation/fl_chart/latest/fl_chart/LineTouchTooltipData-class.html). It already supports custom labels, positioning and interaction. Camber should own that mapping and sizing by default. Retain the original record for callbacks.

```dart
CAreaChart(
  data: sales,
  x: (s) => s.day,
  y: (s) => s.revenue,
  color: .teal,
  curve: .monotone,
  yAxis: .new(format: money),
  tooltipBuilder: (context, hit) => Text(money(hit.row.revenue!)),
  onSelected: (hit) => setState(() => selected = hit?.row),
)

CBarChart(data: orders, x: (o) => o.channel, y: (o) => o.count)
CSparkline(values: [14, 16, 11, 18, 21], semanticLabel: 'Weekly orders')
CDonutChart(
  data: orders,
  label: (o) => o.channel,
  value: (o) => o.count,
  child: Text('800'),
)
```

Use CLineChart<T, X extends Object> with List<T>, X Function(T) x and num? Function(T) y. Infer time, numeric or category from X and validate the values. CChartAxis<X> accepts format, bounds, interval policy and visibility. Use an explicit category axis for numeric IDs. A formatter changes display only. Support lists of immutable records, document replacement on change and offer a revision token for reused buffers. Avoid per-frame deep comparisons.

### Multiple series

```dart
CChart<Sale, DateTime>(
  data: sales,
  x: (s) => s.day,
  yAxis: .new(format: money),
  series: [
    CBarSeries(id: 'actual', label: 'Revenue', y: (s) => s.revenue),
    CLineSeries(id: 'goal', label: 'Target', y: (s) => s.target,
      color: .teal, dash: [5, 4]),
  ],
  annotations: [CChartRule(y: 2000, label: 'Break even')],
  legend: .bottom,
)
```

All Cartesian shortcuts build this same model. One x per row, one y unit per plot. Join unequal series on x with nulls for missing readings. Support independent sources later if common. Default to exact x for comparisons. Never imply two readings occurred together by silently choosing the nearest from each series.

CChartHit<T, X> carries row, x, focused series ID and the visible series values at x. onSelected accepts a nullable hit. Use onInspect for ephemeral hover and drag. A later CChartController<X> exposes inspect(x), clear(), visibleRange and setRange(start, end). Sync by domain, suppress unchanged notifications and let the creator dispose it. Keep donut selection keyed by category.

## Theming contract

```dart
CApp(
  theme: const CThemeData(
    accent: .violet,
    radius: 12,
    styles: [
      CChartStyle(
        palette: [.accent, .teal, .amber],
        grid: .separator,
        lineWidth: 2.5,
        barRadius: .sm,
      ),
    ],
  ),
  home: Home(),
)

// One subtree changes the buttons, chart and active legend together.
CTheme(data: .new(accent: .blue), child: SalesPanel())
```

Implement CChartStyle extends CStyle<CChartStyle> in camber_charts. Use only public Camber exports. Follow [CProgressStyle](../packages/camber/lib/src/components/progress.dart) for merge, select and props. Use [theme.style](../packages/camber/lib/src/theme/theme_data.dart) with defaults, own style, [kind, size] selectors and parameter style. Resolve each layer's kind and size before merging. Precedence runs from defaults through outer and inner themes, color parameters and local style. Explicit series colors override their palette slot. A nearer palette replaces the list. Merge CPartStyle fields individually. Avoid a separate inherited chart theme.

| Part | Defaults |
| --- | --- |
| Plot | Transparent, no card, title, total or padding around the screen. Let CCard, CTabs and CTable own their usual styling. Default height 220 logical pixels where unbounded, sparkline 32. Respect tight parent constraints. |
| Marks | First series .accent, then distinct palette tokens. Resolve through theme.colors.tone. Use solid for lines and soft for fills. Reserve success and danger for explicit meanings. Assign slots by stable series ID before filtering. Skip duplicates when the accent is already teal. |
| Line and area | 2.5 logical pixels, rounded joins, linear by default, optional monotone or step. Dots on inspection. Fade a soft area to transparent at baseline. High contrast uses solid boundaries and a dash or marker per series. |
| Bars | Use theme.corner, capped at half width and height. Round exposed ends only, including negative bars. Use density-scaled spacing. Keep zero at its true location. |
| Donut | 68% inner diameter, narrow gaps capped for tiny slices, centered widget and external value list. Switch to a ranked bar list for crowded categories by explicit choice. |
| Axes | theme.text.sm, .muted labels, .separator horizontal rules, stronger zero line when signs differ. Use .foreground in high contrast. Keep numbers aligned and honor text scaling. |
| Inspector | .overlay surface, theme shadow, radius and text. One marker and vertical guide, one row per visible series. Flip around the anchor, clamp to safe bounds and use an inline readout when too narrow. |
| Motion | Use public CSpringBuilder with CSpring.press on emphasis and CSpring.move on updates. Clamp geometry progress. Honor reduced motion. Track the pointer directly without spring lag. |

Resolve theme values at build time. Invalidate labels on font, locale, density, direction and text scale changes. A color change should repaint without rebuilding the data index. Check contrast against the actual surface and provide patterns, dashes and text where series collide. Never change a developer's explicit palette silently.

## What to ship

| Order | Public surface | Scope and reason |
| --- | --- | --- |
| 1 | CLineChart, CAreaChart, CSparkline | One line path serves all three. Prove time ticks, missing values, inspection, theme changes and large-series behavior first. |
| 2 | CBarChart, CChart, CLineSeries, CAreaSeries, CBarSeries | Vertical and horizontal, grouped, stacked and percent stacks. Mixed bar and line, target rules, shared legend and tooltip. Compare actuals against targets. |
| 3 | CDonutChart, CDonutChart.pie, CChartLegend | Share arc layout and selection. Support center content, label, value, percent and hide/show. Ship these first three steps as v1. |
| 4 | CChartController, CChartRangeSelector, CChartBand, CChartPoint | Linked inspection, range selection, zoom, thresholds, event markers and live windows. |
| 5 | CScatterChart, CBubbleSeries, CHeatmap, CCalendarHeatmap, CHistogram | Scatter uses spatial hit testing, heatmaps use discrete cells, histograms expose bin boundaries and counts. Prioritize based on real screens. |
| Later | CRangeBarSeries, CBoxPlot, CWaterfallChart, CCandlestickChart | Add interval, distribution, accounting or finance features when the underlying semantics are tested. Defer radar, gauges, 3D and dual axes. Existing CProgress.circle already covers simple completion. |

Provide gallery recipes for a revenue dashboard, inline trends in a CTable, a spending breakdown, a CCalendar-driven range and linked traffic charts. Compose titles, filters, loading, error and export controls with existing Camber widgets. Avoid shipping a second set of dashboard controls.

## Rendering and interaction

1. **Normalize once.** Keep the original rows and indices. Sort time and numeric x stably, preserve category order and use a row key for duplicates. Split lines at null and nonfinite values. Keep duplicate observations available to inspection. Require explicit aggregation for duplicate bars. Show CEmpty for no finite samples. Draw a single dot for one point. Reject negative donut weights and handle zero totals without division.
2. **Choose honest scales.** Use elapsed instants for time distance and calendar boundaries for ticks in the displayed zone. Test DST, leap days and month boundaries. Start bars and filled areas at zero, stack positive and negative separately, and reject mixed signs for percentage stacks. Give constant domains padding. In a tiny plot prefer fewer labels over reducing text size.
3. **Measure before painting.** Generate candidate steps from 1, 2, 2.5, 5 times powers of ten or calendar units. Format with the app locale or caller callback, measure using TextPainter and reserve gutters. Recompute once for final width. Drop colliding labels by priority, including endpoints. Fall back to a compact readout if labels cannot fit. Mirror label placement for RTL while keeping chronological direction configurable.
4. **Share geometry.** Build immutable scale and plot snapshots used by CustomPainter, hit tests, annotations and semantics. Separate stationary grid, marks and cursor repaint boundaries. Use normal Flutter widgets for legends and OverlayPortal content. Own the renderer to control measurement and hit testing. Validate the cost against an fl_chart implementation before committing to all chart families.
5. **Respect parent gestures.** Hover inspects, tap pins, Escape clears. On touch, allow vertical scroll until a horizontal drag wins or long press activates inspection. Keep zoom opt-in. Navigate with arrows, Home and End. Expose a summary, adjustable selected value and an accessible data table. Announce changes only when the selected datum changes.
6. **Bound the work.** Binary-search visible x and include one neighbor on each side. For dense lines preserve first, minimum, maximum and last per pixel bucket in source order within each finite segment. Inspect original samples. Never decimate sums or discard gaps. Cache bounded text measurements and dispose painters. Coalesce streaming updates to frame cadence.
7. **Animate identity.** Match series and observations by stable keys. Interpolate matching geometry only. Fade incompatible datasets. Preserve a pinned x across append, clear it when removed and never tween invented tooltip values.

## Release checks

- First milestone is the same revenue screen in Camber and fl_chart. Compare application code, custom layout work, selection correctness and profile timings. Stop expanding the renderer if the simpler adapter meets all requirements at lower maintenance cost.
- Golden tests at 280, 390 and 1024 logical pixels, light and dark, nested accents, large text, Arabic RTL, long German months and high contrast. Verify no clipped first or last label and no change in series identity after filtering.
- Unit tests for scale round trips, date boundaries, null gaps, duplicate x, constant and empty domains, negative stacks, tiny slices and percentage rounding. Widget tests for page scrolling, keyboard focus, overlay edges, interrupted updates and reduced motion.
- Profile 100, 10k and 100k points on a named midrange phone and desktop in profile mode. Record p95 build and raster times, allocations, and memory after repeated zoom. Target each pipeline stage below 16.7 ms at 60 Hz. No measured performance claims yet.
- Publish a playground and copyable examples with the package. Include a migration page for FlSpot, SideTitles, LineTouchData and showingTooltipIndicators. Test examples as Dart and compare screen reader output on VoiceOver and TalkBack.
