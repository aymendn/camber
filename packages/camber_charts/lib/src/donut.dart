part of '../camber_charts.dart';

/// A proportional ring with optional center content.
class CDonutChart<T> extends StatelessWidget {
  /// Draw a ring.
  const new({
    required this.data,
    required this.label,
    required this.value,
    this.child,
    this.height = 180,
    this.style,
    this.legend = .bottom,
    this.onSelected,
    this.semanticLabel,
    this.tooltipBuilder,
    super.key,
  }) : _pie = false;

  /// Fill the center.
  const new pie({
    required this.data,
    required this.label,
    required this.value,
    this.height = 180,
    this.style,
    this.legend = .bottom,
    this.onSelected,
    this.semanticLabel,
    this.tooltipBuilder,
    super.key,
  }) : _pie = true,
       child = null;
  final bool _pie;

  /// Categories in clockwise order.
  final List<T> data;

  /// Category name.
  final String Function(T) label;

  /// Nonnegative weight.
  final num Function(T) value;

  /// Content inside the ring.
  final Widget? child;

  /// Diameter, excluding the key.
  final double height;

  /// Local style overrides.
  final CChartStyle? style;

  /// Placement of the key.
  final CChartLegend legend;

  /// Original category on inspection.
  final ValueChanged<T?>? onSelected;

  /// Replace the inspector content for a category.
  final Widget Function(BuildContext, T)? tooltipBuilder;

  /// Description for screen readers.
  final String? semanticLabel;
  @override
  Widget build(BuildContext context) {
    final labels = data.map(label).toList();
    // Categories may share a name.
    final seen = <String, int>{};
    final ids = [
      for (final name in labels)
        '$name\n${seen.update(name, (n) => n + 1, ifAbsent: () => 0)}',
    ];
    return _Visibility(
      ids: ids,
      enabled: legend != .none,
      builder: (hidden, toggle) => _ring(context, ids, labels, hidden, toggle),
    );
  }

  Widget _ring(
    BuildContext context,
    List<String> ids,
    List<String> names,
    Set<String> hidden,
    ValueChanged<String> toggle,
  ) {
    final t = CTheme.of(context);
    final look = t.style(_defaults, style);
    final formats = _Formats(context, look);
    final palette = _palette(t, look);
    final allColors = [
      for (var i = 0; i < ids.length; i++) palette[i % palette.length],
    ];
    final values = data.map(value).toList();
    if (values.any((n) => n < 0 || !n.isFinite)) {
      throw ArgumentError('Expected finite, nonnegative weights.');
    }
    Widget withLegend(Widget ring) => legend == CChartLegend.none || ids.isEmpty
        ? ring
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(child: ring),
              const SizedBox(height: 10),
              _key(
                t,
                look,
                ids,
                [
                  for (final (i, l) in names.indexed)
                    '$l ${formats.number(values[i])}',
                ],
                allColors,
                hidden,
                toggle,
              ),
            ],
          );
    final shown = [
      for (final (i, id) in ids.indexed)
        if (!hidden.contains(id) && values[i] > 0) i,
    ];
    final total = shown.fold<double>(0, (v, i) => v + values[i]);
    if (total == 0) {
      return withLegend(
        SizedBox(
          height: height,
          child: const Center(child: Text('No data')),
        ),
      );
    }
    final labels = [for (final i in shown) names[i]];
    final colors = [for (final i in shown) allColors[i]];
    const turn = math.pi * 2;
    final angles = [0.0];
    for (final index in shown) {
      final n = values[index];
      angles.add(angles.last + n / total * turn);
    }
    String describe(int i) =>
        '${labels[i]} · ${formats.number(values[shown[i]])} '
        '(${formats.percent.format(values[shown[i]] / total)})';
    final ring = SizedBox.square(
      dimension: height,
      child: LayoutBuilder(
        builder: (context, box) {
          final center = box.biggest.center(Offset.zero);
          final radius = box.biggest.shortestSide * .47;
          final inner = _pie ? 0.0 : radius * look.donutHole!.clamp(0.0, .98);
          return _Inspect(
            style: look,
            bounds: Offset.zero & box.biggest,
            anchor: (i) =>
                center +
                Offset.fromDirection(
                  (angles[i] + angles[i + 1]) / 2 - math.pi / 2,
                  (radius + inner) / 2,
                ),
            keys: [for (final i in shown) ids[i]],
            label: semanticLabel ?? 'Chart',
            describe: describe,
            change: (i) => onSelected?.call(i == null ? null : data[shown[i]]),
            tip: (i) =>
                tooltipBuilder?.call(context, data[shown[i]]) ??
                Text(describe(i)),
            hit: (p) {
              final d = p - center;
              if (d.distance > radius || d.distance < inner) return null;
              final angle = (d.direction + math.pi / 2) % turn;
              final index = angles.indexWhere((v) => v > angle);
              return index < 1 ? null : index - 1;
            },
            paint: (active, emphasis) => Stack(
              fit: StackFit.expand,
              children: [
                _Morph<List<_Slice>>(
                  target: [
                    for (final (i, color) in colors.indexed)
                      (
                        key: ids[shown[i]],
                        color: color,
                        sweep: angles[i + 1] - angles[i],
                        index: i,
                      ),
                  ],
                  revision: Object.hash(
                    Object.hashAll([for (final i in shown) ids[i]]),
                    Object.hashAll(angles),
                  ),
                  tween: _tweenSlices,
                  builder: (slices, {required moving}) => CustomPaint(
                    painter: _Plot((canvas, size) {
                      var from = -math.pi / 2;
                      for (final (key: _, :color, :sweep, :index) in slices) {
                        if (sweep <= 0 || radius == 0) continue;
                        // No gap in a full ring.
                        final gap = [
                          look.sliceGap! / radius,
                          sweep * .12,
                          math.max<double>(0, turn - sweep),
                        ].reduce(math.min);
                        final r = index != null && active == index
                            ? radius * (1 + .045 * emphasis)
                            : radius;
                        final paint = Paint()..color = color;
                        if (!_pie) {
                          paint
                            ..style = PaintingStyle.stroke
                            ..strokeWidth = r - inner;
                        }
                        canvas.drawArc(
                          Rect.fromCircle(
                            center: center,
                            radius: _pie ? r : (r + inner) / 2,
                          ),
                          from + gap / 2,
                          sweep - gap,
                          _pie,
                          paint,
                        );
                        from += sweep;
                      }
                    }),
                  ),
                ),
                if (child != null)
                  Center(
                    child: SizedBox.square(
                      dimension: inner * 1.4,
                      child: Center(child: child),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
    return withLegend(ring);
  }
}
