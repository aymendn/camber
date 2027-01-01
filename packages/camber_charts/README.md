# camber_charts

Flutter charts that use the nearest Camber theme. Add both packages to your
app. Inside this workspace use `camber: ^0.0.1` and `camber_charts: ^0.0.1`.
For an external checkout use local path dependencies until publication.

```dart
import 'package:camber/camber.dart';
import 'package:camber_charts/camber_charts.dart';

final revenue = CAreaChart(
  data: const [(1, 120), (2, 175), (3, 150), (4, 218)],
  x: (day) => day.$1,
  y: (day) => day.$2,
  semanticLabel: 'Daily revenue',
  yAxis: .new(format: (n) => '\$$n'),
);

const theme = CThemeData(
  accent: .violet,
  styles: [CChartStyle(palette: [.accent, .teal], barRadius: .sm)],
);
```

Use `CLineChart`, `CAreaChart` or `CBarChart` for one measure.
For comparisons, give `CChart` a shared list of records and series with
unique IDs. Use `CSparkline` in compact spaces and `CDonutChart` or
`CDonutChart.pie` for proportions.

- Numeric and time axes sort by value. Bar groups and categories keep input
  order. Give each observation a unique x for stable inspection on update.
- A null or nonfinite y breaks a path. Donut weights must be finite and
  nonnegative. Percentage bars expect nonnegative weights and report the
  original values to callbacks.
- Hover to inspect, tap to pin, tap again to dismiss. Use the arrow keys,
  Home, End and Escape with keyboard focus. Long press before dragging
  vertically inside a scroll view.
- Supply axis formatters for the units of your data. Give each
  chart a semantic label. The default inspector uses the axis formatters.
- Use `CThemeData.styles` for chart defaults and `style` for local overrides.
  A series color overrides its palette entry.
- Tap a legend item to hide or restore its series. Scales and stacked totals
  follow the visible series. At least one stays visible.
- Dates and numbers use the widget locale. Set `CChartStyle(locale: 'de_DE')`
  or an axis formatter to override it.
- New data moves into place: points and bars follow their x value, series
  their ID and slices their label. Wrap a chart in `CChartSwitcher` to
  crossfade between chart types. Reduced motion turns both off.

See [Charts](../../apps/site/content/docs/charts.md) and the gallery's
Charts page. Run `flutter test` from this package.
