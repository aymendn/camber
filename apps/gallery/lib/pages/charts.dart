import 'package:camber/camber.dart';
import 'package:camber_charts/camber_charts.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/playground.dart';
import 'package:flutter/widgets.dart';

const chartsPage = GalleryPage(
  id: 'charts',
  title: 'Charts',
  keywords: 'line bar area pie donut sparkline graph data',
  summary: 'Explore trends, compare series and inspect individual values.',
  playground: _playground,
  builder: _examples,
);

const _values = [12, 18, 16, 24, 21, 28, 19, 26, 31, 28, 35, 38];
const _previous = [22, 14, 25, 31, 26, 34, 24, 22, 16, 19, 22, 30];
const _channels = {'Online': 456, 'Retail': 224, 'Other': 120};

Playground _playground(BuildContext context) {
  const kind = PlaygroundChoice('Chart', 'Area', {
    'Line': 'Line',
    'Area': 'Area',
    'Bar': 'Bar',
  });
  const week = PlaygroundToggle('Previous period', false);
  const target = PlaygroundToggle('Target range', false);
  const markers = PlaygroundToggle('Point markers', false);
  const grid = PlaygroundToggle('Value axis', true);
  const color = PlaygroundColor();
  return Playground(
    controls: const [kind, week, target, markers, grid, color],
    builder: (context, v) {
      final axis = CChartAxis<num>(visible: v(grid));
      final data = List.generate(_values.length, (i) => i + 1);
      final readings = v(week) ? _previous : _values;
      int amount(int day) => readings[day - 1];
      final marker = v(markers) ? CChartMarker.circle : CChartMarker.none;
      final rules = v(target)
          ? const [
              CChartRule(y: 25, to: 30, label: 'Target', dash: [4, 3]),
            ]
          : const <CChartRule>[];
      return CChartSwitcher(
        child: switch (v(kind)) {
          'Bar' => CBarChart(
            data: data,
            x: (d) => d,
            y: amount,
            color: v(color),
            annotations: rules,
            yAxis: axis,
          ),
          'Line' => CLineChart(
            marker: marker,
            data: data,
            x: (d) => d,
            y: amount,
            color: v(color),
            annotations: rules,
            yAxis: axis,
          ),
          _ => CAreaChart(
            marker: marker,
            data: data,
            x: (d) => d,
            y: amount,
            color: v(color),
            annotations: rules,
            yAxis: axis,
          ),
        },
      );
    },
    code: (v) =>
        '''
import 'package:camber_charts/camber_charts.dart';

final chart = C${v(kind)}Chart<int, int>(
  data: List.generate(12, (i) => i + 1),
  x: (day) => day,
  y: (day) => const ${v(week) ? _previous : _values}[day - 1],
${v(markers) && v(kind) != 'Bar' ? '  marker: .circle,\n' : ''}${v(target) ? _targetCode : ''}
  yAxis: .new(visible: ${v(grid)}),
${v(color) == null ? '' : '  ${v.arguments([color]).single},\n'});''',
  );
}

const _targetCode =
    '  annotations: const [CChartRule(y: 25, to: 30, '
    "label: 'Target', dash: [4, 3])],\n";

Widget _examples(BuildContext context) => demos([
  Demo(
    title: 'Orders and target',
    note: 'Tap a legend item to hide or restore a series.',
    child: CChart<int, int>(
      data: List.generate(12, (i) => i + 1),
      x: (day) => day,
      semanticLabel: 'Daily orders',
      series: [
        CBarSeries(id: 'orders', label: 'Orders', y: (day) => _values[day - 1]),
        CLineSeries(
          id: 'goal',
          label: 'Target',
          color: .teal,
          y: (day) => day + 16,
          marker: .diamond,
          dash: const [5, 4],
        ),
      ],
    ),
  ),
  Demo(
    title: 'Sales channels',
    child: CDonutChart(
      data: _channels.entries.toList(),
      label: (e) => e.key,
      value: (e) => e.value,
      child: Text('800', style: CTheme.of(context).text.sm),
    ),
  ),
  const Demo(
    title: 'Weekly trend',
    child: CSparkline(values: _values, semanticLabel: 'Orders'),
  ),
]);
