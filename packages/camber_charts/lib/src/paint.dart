part of '../camber_charts.dart';

class _Plot extends CustomPainter {
  new(this.draw);
  final void Function(Canvas, Size) draw;
  @override
  void paint(Canvas canvas, Size size) => draw(canvas, size);
  @override
  bool shouldRepaint(_Plot oldDelegate) => true;
}

void _draw(
  Canvas canvas,
  Size size,
  _Frame frame, {
  required CChartStyle style,
  required double radius,
  required Color grid,
  required Color guide,
  required TextDirection direction,
  required int? active,
  required double emphasis,
  required bool moving,
}) {
  final plot = frame.insets.deflateRect(Offset.zero & size);
  final horizontal = frame.horizontal;
  final stroke = style.lineWidth!;
  final start = horizontal ? plot.top : plot.left;
  final end = horizontal ? plot.bottom : plot.right;
  double along(double x) => start + (end - start) * x;
  double y(double v) =>
      horizontal ? plot.left + plot.width * v : plot.bottom - plot.height * v;
  Offset point(double x, double v) => horizontal ? Offset(v, x) : Offset(x, v);
  Color faded(Color color, double alpha) =>
      color.withValues(alpha: color.a * alpha);
  final pen = Paint();
  for (final tick in frame.ticks) {
    canvas.drawLine(
      point(start, y(tick.at)),
      point(end, y(tick.at)),
      pen..color = faded(grid, tick.alpha),
    );
  }
  for (final rule in frame.rules) {
    if (rule.to case final to?) {
      canvas.drawRect(
        Rect.fromPoints(point(start, y(rule.at)), point(end, y(to))),
        Paint()..color = rule.color.withValues(alpha: .12 * rule.alpha),
      );
    }
  }
  // While moving, rows slide in and out over the ends of the x axis.
  void clipped(double edge, VoidCallback paint) {
    if (!moving) return paint();
    canvas
      ..save()
      ..clipRect(
        Rect.fromPoints(
          point(start - edge, (horizontal ? plot.left : plot.top) - 24),
          point(end + edge, (horizontal ? plot.right : plot.bottom) + 24),
        ),
      );
    paint();
    canvas.restore();
  }

  final layers = frame.layers;
  final bars = [
    for (final (i, l) in layers.indexed)
      if (l.series is CBarSeries) i,
  ];
  for (final j in [
    ...bars,
    for (final (i, l) in layers.indexed)
      if (l.series is! CBarSeries) i,
  ]) {
    final layer = layers[j];
    final s = layer.series;
    final color = faded(layer.color, layer.alpha);
    if (s is CBarSeries) {
      final width = (end - start) * layer.width;
      for (final slot in frame.rows) {
        final row = slot.marks;
        final m = row[j];
        if (m == null || m.start == m.end) continue;
        final x = along(slot.x + layer.offset);
        final rect = Rect.fromPoints(
          point(x - width * .47, y(m.start)),
          point(x + width * .47, y(m.end)),
        );
        final up = m.end > m.start;
        final outer =
            !frame.stacked ||
            !bars.any(
              (k) =>
                  k > j &&
                  row[k] != null &&
                  (row[k]!.end - row[k]!.start) * (m.end - m.start) > 0,
            );
        final r = Radius.circular(
          outer ? math.min(radius, rect.shortestSide / 2) : 0,
        );
        clipped(
          0,
          () => canvas.drawRRect(
            RRect.fromRectAndCorners(
              rect,
              topLeft: (horizontal ? !up : up) ? r : Radius.zero,
              topRight: up ? r : Radius.zero,
              bottomLeft: !up ? r : Radius.zero,
              bottomRight: (horizontal ? up : !up) ? r : Radius.zero,
            ),
            Paint()
              ..shader = (s.gradient ?? style.barGradient)?.createShader(
                rect,
                textDirection: direction,
              )
              ..color = active == null || active == slot.index
                  ? color
                  : color.withValues(alpha: color.a * (1 - .5 * emphasis)),
          ),
        );
      }
      continue;
    }
    final points = <Offset>[];
    void flush() {
      if (points.isEmpty) return;
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      if (points.length == 1) {
        canvas.drawCircle(points.first, stroke, pen..color = color);
      }
      for (var i = 1; i < points.length; i++) {
        final a = points[i - 1];
        final b = points[i];
        switch (s.curve) {
          case .linear:
            path.lineTo(b.dx, b.dy);
          case .step:
            path
              ..lineTo(horizontal ? a.dx : b.dx, horizontal ? b.dy : a.dy)
              ..lineTo(b.dx, b.dy);
          case .monotone:
            final mid = Offset.lerp(a, b, .5)!;
            path.cubicTo(
              horizontal ? a.dx : mid.dx,
              horizontal ? mid.dy : a.dy,
              horizontal ? b.dx : mid.dx,
              horizontal ? mid.dy : b.dy,
              b.dx,
              b.dy,
            );
        }
      }
      if (s is CAreaSeries) {
        final fill = Path.from(path);
        for (final p in [points.last, points.first]) {
          final q = point(horizontal ? p.dy : p.dx, y(frame.zero));
          fill.lineTo(q.dx, q.dy);
        }
        final shader =
            (s.gradient ?? style.areaGradient)?.createShader(
              plot,
              textDirection: direction,
            ) ??
            ui.Gradient.linear(
              horizontal ? plot.topRight : plot.topLeft,
              horizontal ? plot.topLeft : plot.bottomLeft,
              [
                layer.color.withValues(alpha: .28),
                layer.color.withValues(alpha: .025),
              ],
            );
        clipped(
          0,
          () => canvas.drawPath(
            fill..close(),
            Paint()
              ..shader = shader
              ..color = Color.fromRGBO(0, 0, 0, layer.alpha),
          ),
        );
      }
      final line = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..color = color;
      clipped(stroke / 2, () => _stroke(canvas, path, line, s.dash));
      final marker = s.marker ?? style.marker!;
      final r = style.markerRadius!;
      if (marker != CChartMarker.none) {
        for (final pt in points) {
          final at = horizontal ? pt.dy : pt.dx;
          if (moving && (at < start - .5 || at > end + .5)) continue;
          final dot = Paint()..color = color;
          switch (marker) {
            case .none:
              break;
            case .circle:
              canvas.drawCircle(pt, r, dot);
            case .square:
              canvas.drawRect(Rect.fromCircle(center: pt, radius: r), dot);
            case .diamond:
              canvas.drawPath(
                Path()
                  ..moveTo(pt.dx, pt.dy - r)
                  ..lineTo(pt.dx + r, pt.dy)
                  ..lineTo(pt.dx, pt.dy + r)
                  ..lineTo(pt.dx - r, pt.dy)
                  ..close(),
                dot,
              );
          }
        }
      }
      points.clear();
    }

    for (final row in frame.rows) {
      final m = row.marks[j];
      if (m == null) {
        flush();
      } else {
        points.add(point(along(row.x), y(m.end)));
      }
    }
    flush();
  }
  for (final (key: _, :rule, :color, :at, :to, :alpha) in frame.rules) {
    for (final v in [at, ?to]) {
      final a = point(start, y(v));
      final b = point(end, y(v));
      _stroke(
        canvas,
        Path()
          ..moveTo(a.dx, a.dy)
          ..lineTo(b.dx, b.dy),
        Paint()
          ..color = faded(color, alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = rule.width,
        rule.dash,
      );
    }
  }
  if (active == null) return;
  for (final row in frame.rows) {
    if (row.index != active) continue;
    final x = along(row.x);
    canvas.drawLine(
      point(x, horizontal ? plot.left : plot.top),
      point(x, horizontal ? plot.right : plot.bottom),
      pen..color = guide,
    );
    for (final (j, m) in row.marks.indexed) {
      if (m != null && !bars.contains(j)) {
        canvas.drawCircle(
          point(x, y(m.end)),
          4 * emphasis,
          pen..color = faded(layers[j].color, layers[j].alpha),
        );
      }
    }
  }
}

void _stroke(Canvas canvas, Path path, Paint line, List<double> dash) {
  if (dash.isEmpty || dash.any((d) => !d.isFinite || d < .1)) {
    canvas.drawPath(path, line);
  } else {
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      var k = 0;
      while (d < metric.length) {
        final next = d + dash[k % dash.length];
        if (k.isEven) canvas.drawPath(metric.extractPath(d, next), line);
        k++;
        d = next;
      }
    }
  }
}
