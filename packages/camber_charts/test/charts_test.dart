import 'package:camber/camber.dart';
import 'package:camber_charts/camber_charts.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(WidgetTester tester, Widget chart) async {
    await tester.pumpWidget(
      CApp(
        home: Center(child: SizedBox(width: 280, child: chart)),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('sorts dates and retains original records during inspection', (
    tester,
  ) async {
    final early = DateTime.utc(2026);
    final late = DateTime.utc(2026, 1, 3);
    num? selected;
    await show(
      tester,
      CLineChart(
        data: [(late, 12), (early, 4)],
        x: (r) => r.$1,
        y: (r) => r.$2,
        onSelected: (hit) => selected = hit?.row.$2,
        tooltipBuilder: (_, hit) => Text('Picked ${hit.values["value"]}'),
      ),
    );
    await tester.tapAt(const Offset(300, 300));
    await tester.pumpAndSettle();
    expect(selected, 4);
    expect(tester.getTopLeft(find.text('Picked 4')).dx, greaterThan(300));
    expect(find.text('Picked 4'), findsOneWidget);
    await tester.tapAt(const Offset(535, 300));
    await tester.pumpAndSettle();
    expect(selected, 12);
    expect(tester.getTopRight(find.text('Picked 12')).dx, lessThan(535));
    await tester.tapAt(const Offset(535, 300));
    await tester.pumpAndSettle();
    expect(selected, isNull);
  });

  testWidgets('keyboard navigates a shared series and clears selection', (
    tester,
  ) async {
    Map<String, num?>? values;
    await show(
      tester,
      CChart<int, int>(
        data: const [1, 2, 3],
        x: (i) => i,
        series: [
          CBarSeries(id: 'a', label: 'Sales', y: (i) => i),
          CLineSeries(
            id: 'b',
            label: 'Goal',
            y: (i) => i * 2,
            dash: const [4, 2],
          ),
        ],
        onSelected: (h) => values = h?.values,
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pumpAndSettle();
    expect(values, {'a': 3, 'b': 6});
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    expect(values, isNull);
  });

  testWidgets('missing readings, constant domains and sparkline sizing', (
    tester,
  ) async {
    await show(tester, const CSparkline(values: [null, double.nan]));
    expect(find.text('No data'), findsOneWidget);
    await show(tester, const CSparkline(values: [1, null, 1, 1]));
    expect(find.text('No data'), findsNothing);
    expect(tester.getSize(find.byType(CSparkline)).height, 32);
    await show(
      tester,
      CAreaChart(data: const [1], x: (n) => n, y: (n) => 0, curve: .monotone),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark scoped styles, horizontal and stacked bars', (
    tester,
  ) async {
    for (final mode in CBarMode.values) {
      await show(
        tester,
        CTheme(
          mode: .dark,
          data: const .new(
            accent: .teal,
            styles: [CChartStyle(lineWidth: 4, label: .orange)],
          ),
          child: CChart<int, String>(
            data: const [1, 2, 3],
            x: (v) => 'Day $v',
            horizontal: true,
            barMode: mode,
            series: [
              CBarSeries(id: 'a', label: 'Sales', y: (v) => v),
              CBarSeries(
                id: 'b',
                label: 'Other',
                y: (v) => mode == CBarMode.percent ? v : -v,
              ),
            ],
          ),
        ),
      );
      expect(
        tester.widget<Text>(find.text('Day 1')).style?.color,
        CColor.orange.of(tester.element(find.text('Day 1'))),
      );
    }
  });
  testWidgets('ring ignores center, pie selects slices and zero is empty', (
    tester,
  ) async {
    int? selected;
    await show(
      tester,
      CDonutChart(
        data: const [1, 3],
        label: (i) => 'Item $i',
        value: (i) => i,
        legend: .none,
        onSelected: (v) => selected = v,
        child: const Text('Total'),
      ),
    );
    await tester.tap(find.text('Total'));
    expect(selected, isNull);
    await tester.tapAt(const Offset(449, 251));
    await tester.pumpAndSettle();
    expect(selected, 1);
    await show(
      tester,
      CDonutChart.pie(
        data: const [1, 3],
        label: (i) => 'Item $i',
        value: (i) => i,
        legend: .none,
        onSelected: (v) => selected = v,
      ),
    );
    await tester.tapAt(const Offset(395, 310));
    expect(selected, 3);
    await show(
      tester,
      CDonutChart(data: const [0], label: (i) => 'Empty', value: (i) => i),
    );
    expect(find.text('No data'), findsOneWidget);
  });
  testWidgets('legend filters stacked totals and callback values', (
    tester,
  ) async {
    Map<String, num?>? hit;
    await show(
      tester,
      CChart<int, int>(
        data: const [1, 2],
        x: (i) => i,
        barMode: .stacked,
        series: [
          CBarSeries(id: 'a', label: 'Sales', y: (i) => i * 100),
          CBarSeries(id: 'b', label: 'Orders', y: (i) => i),
        ],
        onSelected: (h) => hit = h?.values,
      ),
    );
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(490, 280));
    await tester.pumpAndSettle();
    expect(hit, {'b': 2});
    await tester.tap(find.text('Sales'));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(325, 280));
    await tester.pumpAndSettle();
    expect(hit, {'a': 100, 'b': 1});
  });

  testWidgets('ring filtering retains original records and custom tips', (
    tester,
  ) async {
    int? hit;
    await show(
      tester,
      CDonutChart(
        data: const [10, 20],
        label: (i) => i == 10 ? 'A' : 'B',
        value: (i) => i,
        onSelected: (n) => hit = n,
        tooltipBuilder: (_, n) => Text('Slice $n'),
      ),
    );
    await tester.tap(find.text('A 10'));
    await tester.pumpAndSettle();
    final center = tester.getCenter(find.byType(CDonutChart<int>));
    await tester.tapAt(center + const Offset(54, -55));
    await tester.pumpAndSettle();
    expect(hit, 20);
    expect(find.text('Slice 20'), findsOneWidget);
  });

  testWidgets('German dates and decimals respect scoped chart style', (
    tester,
  ) async {
    await show(
      tester,
      CTheme(
        data: const .new(
          styles: [
            CChartStyle(
              locale: 'de_DE',
              tooltip: .new(background: .teal),
            ),
          ],
        ),
        child: CAreaChart(
          data: [DateTime.utc(2026, 3, 5), DateTime.utc(2026, 3, 6)],
          x: (d) => d,
          y: (d) => 1234.5,
          marker: .diamond,
          dash: const [4, 2],
          gradient: const LinearGradient(
            colors: [Color(0xff000000), Color(0xff333333)],
          ),
          annotations: const [
            CChartRule(y: 1200, to: 1300, label: 'Goal', dash: [2, 2]),
          ],
          style: const .new(tooltip: .new(radius: .sm)),
        ),
      ),
    );
    await tester.tapAt(const Offset(340, 300));
    await tester.pumpAndSettle();
    expect(find.textContaining('März', findRichText: true), findsWidgets);
    expect(find.textContaining('1.234,5', findRichText: true), findsOneWidget);
    final tip = tester
        .widgetList<CSurface>(find.byType(CSurface))
        .firstWhere((s) => s.style.background == CColor.teal);
    expect(tip.style.radius, CRadius.sm);
    expect(find.text('Goal'), findsOneWidget);
  });

  testWidgets('data and chart swaps crossfade unless motion is disabled', (
    tester,
  ) async {
    Widget build(int n, {bool bar = false, bool reduced = false}) => CApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: Center(
          child: CChartSwitcher(
            child: bar
                ? CBarChart(data: [n], x: (i) => 1, y: (i) => i)
                : CLineChart(data: [n], x: (i) => 1, y: (i) => i),
          ),
        ),
      ),
    );
    await tester.pumpWidget(build(2));
    await tester.pumpAndSettle();
    await tester.pumpWidget(build(7));
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      tester
          .widgetList<FadeTransition>(find.byType(FadeTransition))
          .where((w) => w.opacity.value > 0 && w.opacity.value < 1),
      isNotEmpty,
    );
    await tester.pumpAndSettle();
    await tester.pumpWidget(build(9, bar: true));
    await tester.pump(const Duration(milliseconds: 80));
    expect(find.byType(CLineChart<int, int>), findsOneWidget);
    expect(find.byType(CBarChart<int, int>), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byType(CLineChart<int, int>), findsNothing);
    await tester.pumpWidget(build(3, reduced: true));
    expect(find.byType(CBarChart<int, int>), findsNothing);
  });

  testWidgets('a chart keeps its hidden series while fading out', (
    tester,
  ) async {
    Widget chart(int key) => CChartSwitcher(
      child: CChart<int, int>(
        key: ValueKey(key),
        data: const [1],
        x: (i) => i,
        series: [
          CBarSeries(id: 'a', label: 'Sales $key', y: (i) => i),
          CBarSeries(id: 'b', label: 'Orders $key', y: (i) => i),
        ],
      ),
    );
    await show(tester, chart(1));
    await tester.tap(find.text('Sales 1'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(
      CApp(
        home: Center(child: SizedBox(width: 280, child: chart(2))),
      ),
    );
    await tester.pump(const Duration(milliseconds: 80));
    expect(
      tester.widget<Text>(find.text('Sales 1')).style?.decoration,
      TextDecoration.lineThrough,
    );
    expect(tester.widget<Text>(find.text('Sales 2')).style, isNull);
  });

  testWidgets('the last visible series cannot be hidden', (tester) async {
    await show(
      tester,
      CDonutChart(data: const [10, 20], label: (i) => 'Same', value: (i) => i),
    );
    for (final name in ['Same 10', 'Same 20']) {
      await tester.tap(find.text(name));
      await tester.pumpAndSettle();
    }
    expect(find.text('No data'), findsNothing);
    expect(tester.widget<Text>(find.text('Same 20')).style, isNull);
  });

  testWidgets('removing the selected point clears the selection', (
    tester,
  ) async {
    final hits = <int?>[];
    Widget chart(List<int> data) => CLineChart(
      data: data,
      x: (i) => i,
      y: (i) => i,
      onSelected: (h) => hits.add(h?.row),
    );
    await show(tester, chart([1, 2, 3]));
    await tester.tapAt(const Offset(535, 300));
    await tester.pumpAndSettle();
    await show(tester, chart([1, 2]));
    expect(hits, [3, null]);
  });

  group('motion', () {
    // What the plot paints right now.
    List<Object?> drawn(WidgetTester tester, Symbol method) {
      final canvas = TestRecordingCanvas();
      final plot = find.byWidgetPredicate(
        (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Plot',
      );
      tester
          .widget<CustomPaint>(plot)
          .painter!
          .paint(canvas, tester.getSize(plot));
      return [
        for (final call in canvas.invocations)
          if (call.invocation.memberName == method)
            call.invocation.positionalArguments[method == #drawArc ? 2 : 0],
      ];
    }

    List<Rect> bars(WidgetTester tester) => [
      for (final r in drawn(tester, #drawRRect)) (r! as RRect).outerRect,
    ];
    Widget app(Widget chart) => CApp(
      home: Center(child: SizedBox(width: 280, child: chart)),
    );
    // A fixed scale, so that only the bars move.
    const scale = [CChartRule(y: 100, label: 'Max')];
    Widget barChart(List<(String, int)> data, {bool horizontal = false}) =>
        CBarChart(
          data: data,
          x: (r) => r.$1,
          y: (r) => r.$2,
          annotations: scale,
          horizontal: horizontal,
        );

    testWidgets('bars grow to new values and follow their key', (tester) async {
      await show(tester, barChart([('a', 20), ('b', 80)]));
      final before = bars(tester);
      await tester.pumpWidget(app(barChart([('a', 60), ('b', 80)])));
      expect(bars(tester).first.height, closeTo(before.first.height, .01));
      await tester.pump(const Duration(milliseconds: 100));
      final middle = bars(tester);
      await tester.pumpAndSettle();
      final after = bars(tester);
      expect(after.first.height, closeTo(before.first.height * 3, .01));
      expect(middle.first.height, greaterThan(before.first.height));
      expect(middle.first.height, lessThan(after.first.height));
      expect(middle.last.height, closeTo(before.last.height, .01));

      // Sorting slides the bars past each other.
      await tester.pumpWidget(app(barChart([('b', 80), ('a', 60)])));
      final swapped = bars(tester);
      expect(swapped.first.left, closeTo(after.last.left, .01));
      await tester.pumpAndSettle();
      expect(bars(tester).first.left, closeTo(after.first.left, .01));
    });

    testWidgets('bars enter and leave through the zero line', (tester) async {
      await show(tester, barChart([('a', 50)]));
      await tester.pumpWidget(app(barChart([('a', 50), ('b', 50)])));
      await tester.pump(const Duration(milliseconds: 60));
      var now = bars(tester);
      expect(now.last.height, lessThan(now.first.height));
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(barChart([('a', 50)])));
      await tester.pump(const Duration(milliseconds: 60));
      now = bars(tester);
      expect(now, hasLength(2));
      expect(now.last.height, lessThan(now.first.height));
      await tester.pumpAndSettle();
      expect(bars(tester), hasLength(1));
      // Turning the chart regrows it.
      await tester.pumpWidget(app(barChart([('a', 50)], horizontal: true)));
      expect(bars(tester), isEmpty);
      await tester.pumpAndSettle();
      expect(bars(tester), hasLength(1));
    });

    testWidgets('an interrupted movement continues from where it is', (
      tester,
    ) async {
      await show(tester, barChart([('a', 10)]));
      await tester.pumpWidget(app(barChart([('a', 90)])));
      await tester.pump(const Duration(milliseconds: 100));
      final height = bars(tester).single.height;
      await tester.pumpWidget(app(barChart([('a', 20)])));
      expect(bars(tester).single.height, closeTo(height, .01));
      await tester.pumpAndSettle();
      expect(bars(tester).single.height, lessThan(height));
    });

    testWidgets('streamed points slide along the line', (tester) async {
      Widget line(int first) => CLineChart(
        data: [for (var i = first; i < first + 5; i++) i],
        x: (i) => i,
        y: (i) => i.isEven ? 0 : 100,
        marker: .circle,
      );
      List<double> dots() {
        final canvas = TestRecordingCanvas();
        final plot = find.byWidgetPredicate(
          (w) => w is CustomPaint && '${w.painter.runtimeType}' == '_Plot',
        );
        tester
            .widget<CustomPaint>(plot)
            .painter!
            .paint(canvas, tester.getSize(plot));
        return [
          for (final call in canvas.invocations)
            if (call.invocation.memberName == #drawCircle)
              (call.invocation.positionalArguments.first as Offset).dx,
        ];
      }

      await show(tester, line(0));
      final before = dots();
      await tester.pumpWidget(app(line(1)));
      // The old points have not moved, and the new one waits outside.
      final start = dots();
      expect(start, hasLength(5));
      for (var i = 0; i < 5; i++) {
        expect(start[i], closeTo(before[i], .01));
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(dots().last, lessThan(before.last));
      await tester.pumpAndSettle();
      expect(dots(), hasLength(5));
      expect(dots().last, closeTo(before.last, .01));
    });

    testWidgets('slices close up when one is hidden', (tester) async {
      await show(
        tester,
        CDonutChart(
          data: const [10, 30],
          label: (i) => 'Item $i',
          value: (i) => i,
        ),
      );
      final before = drawn(tester, #drawArc).cast<double>();
      await tester.tap(find.text('Item 10 10'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final middle = drawn(tester, #drawArc).cast<double>();
      expect(middle, hasLength(2));
      expect(middle.first, lessThan(before.first));
      expect(middle.last, greaterThan(before.last));
      await tester.pumpAndSettle();
      expect(drawn(tester, #drawArc), hasLength(1));
    });

    testWidgets('a resize and reduced motion apply at once', (tester) async {
      await show(tester, barChart([('a', 50)]));
      final before = bars(tester).single.width;
      await tester.pumpWidget(
        CApp(
          home: Center(
            child: SizedBox(width: 400, child: barChart([('a', 50)])),
          ),
        ),
      );
      final wide = bars(tester).single.width;
      expect(wide, greaterThan(before));
      await tester.pumpAndSettle();
      expect(bars(tester).single.width, wide);

      Widget still(int n) => CApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: SizedBox(width: 280, child: barChart([('a', n)])),
          ),
        ),
      );
      await tester.pumpWidget(still(25));
      await tester.pumpAndSettle();
      final height = bars(tester).single.height;
      await tester.pumpWidget(still(50));
      expect(bars(tester).single.height, closeTo(height * 2, .01));
    });
  });
}
