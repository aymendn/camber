part of '../camber_charts.dart';

num? _domain(Object x) => switch (x) {
  DateTime() => x.microsecondsSinceEpoch,
  num() => x,
  _ => null,
};
typedef _Mark = ({double start, double end});
typedef _Row<T, X> = ({T row, X x, List<num?> values, int index});

Widget _cartesian<T, X extends Object>(
  BuildContext context,
  CChart<T, X> c,
  Set<String> hidden,
  ValueChanged<String> toggle,
) {
  final t = CTheme.of(context);
  final style = t.style(_defaults, c.style);
  final palette = _palette(t, style);
  final ids = c.series.map((s) => s.id).toList();
  final series = c.series.where((s) => !hidden.contains(s.id)).toList();
  if (ids.toSet().length != ids.length) {
    throw ArgumentError('Each series needs a unique ID.');
  }
  if (c.annotations.any(
    (rule) => !rule.y.isFinite || rule.to?.isFinite == false,
  )) {
    throw ArgumentError('Reference lines need finite values.');
  }
  final allColors = [
    for (final (i, s) in c.series.indexed)
      s.color?.of(context) ?? palette[i % palette.length],
  ];
  final colors = [
    for (final (i, id) in ids.indexed)
      if (!hidden.contains(id)) allColors[i],
  ];
  Widget withLegend(Widget plot) => c.legend == CChartLegend.none || ids.isEmpty
      ? plot
      : Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(child: plot),
            const SizedBox(height: 8),
            _key(
              t,
              style,
              ids,
              [for (final s in c.series) s.label],
              allColors,
              hidden,
              toggle,
            ),
          ],
        );
  final rows = <_Row<T, X>>[];
  for (final (index, row) in c.data.indexed) {
    final x = c.x(row);
    if (_domain(x)?.isFinite == false) continue;
    rows.add((
      row: row,
      x: x,
      index: index,
      values: [for (final s in series) s.y(row)],
    ));
  }
  final bars = [
    for (final (i, s) in series.indexed)
      if (s is CBarSeries<T>) i,
  ];
  final continuous =
      c.xAxis?.categorical != true &&
      bars.isEmpty &&
      rows.every((r) => _domain(r.x) != null);
  if (continuous) {
    rows.sort((a, b) {
      final d = _domain(a.x)!.compareTo(_domain(b.x)!);
      return d == 0 ? a.index.compareTo(b.index) : d;
    });
  }
  final includeZero = series.any((s) => s is! CLineSeries<T>);
  var low = includeZero ? 0.0 : double.infinity;
  var high = includeZero ? 0.0 : double.negativeInfinity;
  var hasData = false;
  final marks = <List<_Mark?>>[];
  for (final r in rows) {
    var pos = 0.0;
    var neg = 0.0;
    final total = c.barMode == CBarMode.percent
        ? bars.fold<double>(
            0,
            (v, j) =>
                v +
                (r.values[j]?.isFinite == true ? r.values[j]!.toDouble() : 0),
          )
        : 0;
    final line = <_Mark?>[];
    for (final (j, n) in r.values.indexed) {
      if (n == null || !n.isFinite) {
        line.add(null);
        continue;
      }
      hasData = true;
      var v = n.toDouble();
      var base = 0.0;
      if (bars.contains(j) && c.barMode != CBarMode.grouped) {
        if (c.barMode == CBarMode.percent) {
          if (v < 0) {
            throw ArgumentError('Percentage bars require nonnegative values.');
          }
          v = total == 0 ? 0 : v / total * 100;
        }
        if (v >= 0) {
          base = pos;
          pos += v;
        } else {
          base = neg;
          neg += v;
        }
      }
      final end = base + v;
      low = math.min(low, end);
      high = math.max(high, end);
      line.add((start: base, end: end));
    }
    marks.add(line);
  }
  if (!hasData) {
    return withLegend(
      SizedBox(
        height: c.height,
        child: const Center(child: Text('No data')),
      ),
    );
  }
  for (final a in c.annotations) {
    if (a.to case final num to) {
      low = math.min(low, to.toDouble());
      high = math.max(high, to.toDouble());
    }
    low = math.min(low, a.y.toDouble());
    high = math.max(high, a.y.toDouble());
  }
  if (low == high) {
    final pad = math.max(1, low.abs() * .1);
    low -= pad;
    high += pad;
  }
  final formats = _Formats(context, style);
  final xLabel = c.xAxis?.format ?? formats.domain(rows.map((r) => r.x));
  final yLabel = c.yAxis.format ?? formats.number;
  final revision = Object.hash(
    c.horizontal,
    c.barMode,
    Object.hashAll(series.map((s) => (s.id, s.runtimeType))),
    Object.hashAll(rows.map((r) => Object.hash(r.x, Object.hashAll(r.values)))),
    Object.hashAll(c.annotations.map((a) => (a.y, a.to, a.label))),
  );
  final text = t.text.sm
      .merge(style.axisText)
      .copyWith(
        color: t.highContrast ? t.colors.foreground : style.label!.of(context),
      );
  final direction = Directionality.of(context);
  final scale = MediaQuery.textScalerOf(context);
  Size measure(String value) {
    final p = TextPainter(
      text: TextSpan(text: value, style: text),
      textScaler: scale,
      textDirection: direction,
      maxLines: 1,
    )..layout();
    final size = p.size;
    p.dispose();
    return size;
  }

  final h = measure('0').height;
  final horizontal = c.horizontal;
  final showX = c.xAxis?.visible ?? true;
  final showY = c.yAxis.visible;
  final chart = SizedBox(
    height: c.height,
    child: LayoutBuilder(
      builder: (context, box) {
        final width = box.hasBoundedWidth ? box.maxWidth : 320.0;
        final height = box.maxHeight;
        final extent = horizontal ? width : height;
        final count = (extent / (horizontal ? 85 : h + 16)).floor().clamp(1, 6);
        final raw = (high - low) / count;
        if (!raw.isFinite || raw <= 0) return const SizedBox.shrink();
        final factor = math
            .pow(10, (math.log(raw) / math.ln10).floor())
            .toDouble();
        if (factor == 0) return const SizedBox.shrink();
        final step =
            [
              1,
              2,
              2.5,
              5,
              10,
            ].firstWhere((n) => n * factor >= raw, orElse: () => 10) *
            factor;
        final min = (low / step).floor() * step;
        final max = (high / step).ceil() * step;
        if (max <= min) return const SizedBox.shrink();
        final ticks = [
          for (var i = 0; i <= ((max - min) / step).round(); i++)
            min + i * step,
        ];
        final labels = ticks.map(yLabel).toList();
        final gutter = horizontal
            ? (showX ? math.min<double>(90, width * .28) : 0.0)
            : showY
            ? labels.map((l) => measure(l).width + 9).reduce(math.max)
            : 0.0;
        final left = gutter > width * .42 ? 4.0 : gutter + 4;
        final bottom = (horizontal ? showY : showX) && height > h * 3
            ? h + 9
            : 4.0;
        final top = showY ? h / 2 + 2 : 4.0;
        final plot = Rect.fromLTRB(left, top, width - 5, height - bottom);
        if (plot.width <= 0 || plot.height <= 0) return const SizedBox.shrink();
        final length = horizontal ? plot.height : plot.width;
        final first = _domain(rows.first.x);
        final span = continuous ? _domain(rows.last.x)! - first! : 0;
        final xs = [
          for (final (i, r) in rows.indexed)
            (horizontal ? plot.top : plot.left) +
                length *
                    (span == 0
                        ? (i + (bars.isEmpty && rows.length > 1 ? 0 : .5)) /
                              (bars.isEmpty && rows.length > 1
                                  ? rows.length - 1
                                  : rows.length)
                        : (_domain(r.x)! - first!) / span),
        ];
        double y(num n) => horizontal
            ? plot.left + plot.width * (n - min) / (max - min)
            : plot.bottom - plot.height * (n - min) / (max - min);
        final children = <Widget>[];
        if (showY) {
          var last = -double.infinity;
          for (final (i, v) in ticks.indexed) {
            final label = labels[i];
            final w = measure(label).width;
            if (horizontal) {
              final start = (y(v) - w / 2).clamp(0.0, math.max(0.0, width - w));
              if (start < last || w > width || bottom < h) continue;
              last = start + w + 6;
              children.add(
                Positioned(
                  left: start.toDouble(),
                  bottom: 0,
                  child: Text(label, style: text),
                ),
              );
            } else if (left > w + 4) {
              children.add(
                Positioned(
                  left: left - w - 8,
                  top: y(v) - h / 2,
                  child: Text(label, style: text),
                ),
              );
            }
          }
        }
        if (showX) {
          var last = -double.infinity;
          final stride = math.max(1, (rows.length / (length / 12)).floor());
          for (var i = 0; i < rows.length; i += stride) {
            final label = xLabel(rows[i].x);
            if (horizontal) {
              if (xs[i] - h / 2 < last) continue;
              last = xs[i] + h / 2 + 3;
              children.add(
                Positioned(
                  left: 0,
                  width: left - 4,
                  top: xs[i] - h / 2,
                  child: Text(
                    label,
                    style: text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              );
            } else {
              final w = measure(label).width;
              final start = (xs[i] - w / 2).clamp(
                0.0,
                math.max(0.0, width - w),
              );
              if (start < last || w > width || bottom < h) continue;
              last = start + w + 12;
              children.add(
                Positioned(
                  left: start.toDouble(),
                  bottom: 0,
                  child: Text(label, style: text),
                ),
              );
            }
          }
        }
        for (final a in c.annotations) {
          children.add(
            Positioned(
              top: horizontal ? 0 : math.max(0, y(a.y) - h),
              right: horizontal ? width - y(a.y) : 5,
              child: SizedBox(
                width: horizontal ? null : plot.width,
                child: Text(
                  a.label,
                  textAlign: TextAlign.end,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: text.copyWith(
                    color: (a.color ?? style.rule!).of(context),
                  ),
                ),
              ),
            ),
          );
        }
        CChartHit<T, X> hit(int i) => (
          row: rows[i].row,
          x: rows[i].x,
          values: {
            for (final (j, s) in series.indexed) s.id: rows[i].values[j],
          },
        );
        String formatted(num? v) => v != null && v.isFinite ? yLabel(v) : '—';
        String reading(int i, int j) {
          final name = series[j].label;
          final amount = formatted(rows[i].values[j]);
          return name.isEmpty ? amount : '$name  $amount';
        }

        String describe(int i) => [
          xLabel(rows[i].x),
          for (var j = 0; j < series.length; j++) reading(i, j),
        ].join('\n');
        double at(num n) => (n - min) / (max - min);
        // Only different labels crossfade. The same ones stay put.
        final wording = Object.hash(
          horizontal,
          showX,
          showY,
          Object.hashAll(labels),
          showX ? Object.hashAll(rows.map((r) => xLabel(r.x))) : null,
          Object.hashAll(c.annotations.map((a) => (a.label, at(a.y)))),
        );
        final axes = ExcludeSemantics(child: Stack(children: children));
        final guide = style.guide!.of(context);
        final grid = style.grid!.of(context);
        final group = c.barMode == CBarMode.grouped ? bars.length : 1;
        final slot = .74 / rows.length / math.max(1, group);
        final seen = <Object, int>{};
        final frame = _Frame(
          horizontal: horizontal,
          stacked: c.barMode != CBarMode.grouped,
          insets: EdgeInsets.fromLTRB(
            plot.left,
            plot.top,
            width - plot.right,
            height - plot.bottom,
          ),
          zero: at(0),
          rows: [
            for (final (i, r) in rows.indexed)
              (
                // Repeated x values match in order.
                key: (r.x, seen.update(r.x, (n) => n + 1, ifAbsent: () => 0)),
                domain: continuous ? _domain(r.x) : null,
                index: i,
                x: (xs[i] - (horizontal ? plot.top : plot.left)) / length,
                marks: [
                  for (final m in marks[i])
                    if (m == null)
                      null
                    else
                      (start: at(m.start), end: at(m.end)),
                ],
              ),
          ],
          layers: [
            for (final (j, s) in series.indexed)
              (
                key: (s.id, s.runtimeType),
                series: s,
                color: colors[j],
                offset: group == 1 || s is! CBarSeries<T>
                    ? 0
                    : slot * (bars.indexOf(j) - (group - 1) / 2),
                width: slot,
                alpha: 1,
              ),
          ],
          ticks: [
            if (showY)
              for (final v in ticks)
                (key: v.toStringAsPrecision(10), at: at(v), alpha: 1),
          ],
          rules: [
            for (final (i, a) in c.annotations.indexed)
              (
                key: (i, a.label),
                rule: a,
                color: (a.color ?? style.rule!).of(context),
                at: at(a.y),
                to: a.to == null ? null : at(a.to!),
                alpha: 1,
              ),
          ],
        );
        return SizedBox(
          width: width,
          child: _Inspect(
            bounds: height < 60 ? Offset.zero & Size(width, height) : plot,
            style: style,
            anchor: (i) {
              final value = marks[i].nonNulls.firstOrNull?.end;
              if (horizontal) {
                return Offset(value == null ? plot.center.dx : y(value), xs[i]);
              }
              return Offset(xs[i], value == null ? plot.center.dy : y(value));
            },
            keys: [for (final r in rows) r.x],
            label: c.semanticLabel ?? 'Chart',
            describe: describe,
            hit: (p) {
              final v = horizontal ? p.dy : p.dx;
              var lo = 0;
              var hi = xs.length - 1;
              while (lo < hi) {
                final mid = (lo + hi) ~/ 2;
                if (xs[mid] < v) {
                  lo = mid + 1;
                } else {
                  hi = mid;
                }
              }
              return lo > 0 && v - xs[lo - 1] < xs[lo] - v ? lo - 1 : lo;
            },
            change: (i) => c.onSelected?.call(i == null ? null : hit(i)),
            tip: (i) =>
                c.tooltipBuilder?.call(context, hit(i)) ??
                (height < 60
                    ? Text(formatted(rows[i].values.first))
                    : Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: xLabel(rows[i].x),
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            for (var j = 0; j < series.length; j++)
                              TextSpan(
                                text: '\n${reading(i, j)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                      )),
            paint: (active, emphasis) => Stack(
              fit: StackFit.expand,
              children: [
                _Morph<_Frame>(
                  target: frame,
                  revision: revision,
                  tween: _tweenFrames,
                  builder: (frame, {required moving}) => CustomPaint(
                    painter: _Plot(
                      (canvas, size) => _draw(
                        canvas,
                        size,
                        frame,
                        style: style,
                        radius: t.corner(style.barRadius!),
                        grid: grid,
                        guide: guide,
                        direction: direction,
                        active: active,
                        emphasis: emphasis,
                        moving: moving,
                      ),
                    ),
                  ),
                ),
                CChartSwitcher(
                  child: KeyedSubtree(key: ValueKey(wording), child: axes),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  return withLegend(chart);
}
