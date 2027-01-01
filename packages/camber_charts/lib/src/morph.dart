part of '../camber_charts.dart';

/// Springs from the frame on screen to [target] when [revision] changes.
/// Other updates, such as a resize, apply at once.
class _Morph<F> extends StatefulWidget {
  const new({
    required this.target,
    required this.revision,
    required this.tween,
    required this.builder,
  });
  final F target;
  final int revision;

  /// Plans the way between two frames once, then samples it at 0 to 1.
  final F Function(double) Function(F from, F to) tween;
  final Widget Function(F frame, {required bool moving}) builder;
  @override
  State<_Morph<F>> createState() => _MorphState<F>();
}

class _MorphState<F> extends State<_Morph<F>>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController.unbounded(vsync: this);
  F? _from;
  F Function(double)? _plan;

  @override
  void didUpdateWidget(_Morph<F> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision) {
      // An interrupted movement continues from where it is.
      final now = _plan?.call(_controller.value) ?? oldWidget.target;
      _controller.stop();
      final spring = CSpring.move.resolve(CTheme.of(context).motion);
      if (spring.ms == 0 || MediaQuery.disableAnimationsOf(context)) {
        _from = null;
        _plan = null;
        return;
      }
      _from = now;
      _controller.value = 0;
      unawaited(
        _controller.animateWith(spring.simulate(0, 1)).then((_) {
          if (!mounted) return;
          setState(() {
            _from = null;
            _plan = null;
          });
        }),
      );
    }
    if (_from case final from?) _plan = widget.tween(from, widget.target);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, _) => widget.builder(
      _plan?.call(_controller.value) ?? widget.target,
      moving: _plan != null,
    ),
  );
}

typedef _Pair = ({int? a, int? b});

/// Matches two lists by key, in the order of the second. Keys that left follow
/// the key they used to follow. With [byIndex], lists without a common key,
/// such as two different weeks, match by position.
List<_Pair> _pairs(List<Object> a, List<Object> b, {bool byIndex = false}) {
  final before = {for (final (i, key) in a.indexed) key: i};
  if (byIndex && !b.any(before.containsKey)) {
    return [
      for (var i = 0; i < math.max(a.length, b.length); i++)
        (a: i < a.length ? i : null, b: i < b.length ? i : null),
    ];
  }
  final after = b.toSet();
  final left = <Object?, List<int>>{};
  Object? last;
  for (final (i, key) in a.indexed) {
    if (after.contains(key)) {
      last = key;
    } else {
      (left[last] ??= []).add(i);
    }
  }
  return [
    for (final i in left[null] ?? const <int>[]) (a: i, b: null),
    for (final (i, key) in b.indexed) ...[
      (a: before[key], b: i),
      for (final j in left[key] ?? const <int>[]) (a: j, b: null),
    ],
  ];
}

double _mix(double a, double b, double t) => a + (b - a) * t;
_Mark _mixMark(_Mark a, _Mark b, double t) =>
    (start: _mix(a.start, b.start, t), end: _mix(a.end, b.end, t));

/// A plot in fractions of its size, so that it can move between any two sets
/// of data, scales and axes.
class _Frame {
  const new({
    required this.horizontal,
    required this.stacked,
    required this.insets,
    required this.zero,
    required this.rows,
    required this.layers,
    required this.ticks,
    required this.rules,
  });
  final bool horizontal;
  final bool stacked;
  final EdgeInsets insets;
  final double zero;
  final List<_Slot> rows;
  final List<_Layer> layers;
  final List<_Tick> ticks;
  final List<_RuleAt> rules;
}

/// One x position, with a mark for each layer. Rows that are leaving have no
/// index.
typedef _Slot = ({
  Object key,
  num? domain,
  int? index,
  double x,
  List<_Mark?> marks,
});

/// One series. Bars have an offset from the x position and a width.
typedef _Layer = ({
  Object key,
  CChartSeries<Object?> series,
  Color color,
  double offset,
  double width,
  double alpha,
});
typedef _Tick = ({Object key, double at, double alpha});
typedef _RuleAt = ({
  Object key,
  CChartRule rule,
  Color color,
  double at,
  double? to,
  double alpha,
});

/// The same frame with every mark on the zero line.
_Frame _flatten(_Frame f) {
  final flat = (start: f.zero, end: f.zero);
  return _Frame(
    horizontal: f.horizontal,
    stacked: f.stacked,
    insets: f.insets,
    zero: f.zero,
    rows: [
      for (final r in f.rows)
        (
          key: r.key,
          domain: r.domain,
          index: r.index,
          x: r.x,
          marks: [
            for (final m in r.marks)
              if (m == null) null else flat,
          ],
        ),
    ],
    layers: f.layers,
    ticks: f.ticks,
    rules: f.rules,
  );
}

_Frame Function(double) _tweenFrames(_Frame from, _Frame b) {
  // Nothing lines up after a turn, so everything grows from zero.
  final a = from.horizontal == b.horizontal ? from : _flatten(b);
  final layers = _pairs(
    [for (final l in a.layers) l.key],
    [for (final l in b.layers) l.key],
  );
  final isBar = [
    for (final p in layers)
      (p.b == null ? a.layers[p.a!] : b.layers[p.b!]).series is CBarSeries,
  ];
  final keys = {for (final r in a.rows) r.key};
  final pairs = _pairs(
    [for (final r in a.rows) r.key],
    [for (final r in b.rows) r.key],
    byIndex: true,
  );
  num? domain(_Pair p) =>
      p.b == null ? a.rows[p.a!].domain : b.rows[p.b!].domain;
  if (b.rows.any((r) => keys.contains(r.key)) &&
      pairs.every((p) => domain(p) != null)) {
    // Rows that left go back between their neighbors on a continuous axis.
    final order = {for (final (i, p) in pairs.indexed) p: i};
    pairs.sort((p, q) {
      final d = domain(p)!.compareTo(domain(q)!);
      return d == 0 ? order[p]!.compareTo(order[q]!) : d;
    });
  }

  // The closest rows that exist on both sides.
  final previous = List<_Pair?>.filled(pairs.length, null);
  final next = List<_Pair?>.filled(pairs.length, null);
  _Pair? near;
  for (var i = 0; i < pairs.length; i++) {
    previous[i] = near;
    if (pairs[i].a != null && pairs[i].b != null) near = pairs[i];
  }
  near = null;
  for (var i = pairs.length - 1; i >= 0; i--) {
    next[i] = near;
    if (pairs[i].a != null && pairs[i].b != null) near = pairs[i];
  }

  _Mark? markOf(_Frame f, int? row, int? layer) =>
      row == null || layer == null ? null : f.rows[row].marks[layer];

  // Where a bar has no height: on the bar below it, or on the zero line.
  _Mark flat(_Frame f, int? row, int layer, _Mark like, {required bool from}) {
    if (f.stacked) {
      for (var k = layer - 1; k >= 0; k--) {
        if (!isBar[k]) continue;
        final m = markOf(f, row, from ? layers[k].a : layers[k].b);
        if (m != null && (m.end - m.start) * (like.end - like.start) > 0) {
          return (start: m.end, end: m.end);
        }
      }
    }
    return (start: f.zero, end: f.zero);
  }

  final rows = [
    for (final (i, p) in pairs.indexed)
      () {
        final entering = p.a == null;
        final own = entering ? b : a;
        final other = entering ? a : b;
        final row = entering ? b.rows[p.b!] : a.rows[p.a!];
        int ownIndex(_Pair q) => entering ? q.b! : q.a!;
        int otherIndex(_Pair q) => entering ? q.a! : q.b!;
        final before = previous[i];
        final behind = next[i];
        // A row without a counterpart sits on the line between its neighbors,
        // or beyond the edge at its usual distance.
        var away = row.x;
        double? between;
        if (before != null && behind != null) {
          final x0 = own.rows[ownIndex(before)].x;
          final x1 = own.rows[ownIndex(behind)].x;
          between = x0 == x1 ? 0.0 : (row.x - x0) / (x1 - x0);
          away = _mix(
            other.rows[otherIndex(before)].x,
            other.rows[otherIndex(behind)].x,
            between,
          );
        } else if (before ?? behind case final q?) {
          away = other.rows[otherIndex(q)].x + row.x - own.rows[ownIndex(q)].x;
        }
        final shared = p.a != null && p.b != null;
        final marks = [
          for (final (j, l) in layers.indexed)
            () {
              final start = markOf(a, p.a, l.a);
              final end = markOf(b, p.b, l.b);
              final any = end ?? start;
              if (any == null) return null;
              if (isBar[j]) {
                return (
                  start ?? flat(a, p.a, j, any, from: true),
                  end ?? flat(b, p.b, j, any, from: false),
                );
              }
              // Whole lines fade, and a new gap opens at once.
              if (l.a == null || l.b == null) return (any, any);
              if (shared) return end == null ? null : (start ?? end, end);
              var there = any;
              if (between != null) {
                final side = entering ? l.a : l.b;
                final m = markOf(other, otherIndex(before!), side);
                final n = markOf(other, otherIndex(behind!), side);
                if (m != null && n != null) there = _mixMark(m, n, between);
              }
              return entering ? (there, any) : (any, there);
            }(),
        ];
        return (
          key: p.b == null ? a.rows[p.a!].key : b.rows[p.b!].key,
          domain: domain(p),
          index: p.b == null ? null : b.rows[p.b!].index,
          from: entering ? away : row.x,
          to: p.b == null ? away : b.rows[p.b!].x,
          marks: marks,
        );
      }(),
  ];
  final ticks = _pairs(
    [for (final v in a.ticks) v.key],
    [for (final v in b.ticks) v.key],
  );
  final rules = _pairs(
    [for (final v in a.rules) v.key],
    [for (final v in b.rules) v.key],
  );

  return (t) {
    final fade = t.clamp(0.0, 1.0);
    double alpha(double? from, double? to) => _mix(from ?? 0, to ?? 0, fade);
    return _Frame(
      horizontal: b.horizontal,
      stacked: b.stacked,
      insets: EdgeInsets.lerp(a.insets, b.insets, fade)!,
      zero: _mix(a.zero, b.zero, t),
      rows: [
        for (final r in rows)
          (
            key: r.key,
            domain: r.domain,
            index: r.index,
            x: _mix(r.from, r.to, t),
            marks: [
              for (final m in r.marks)
                if (m == null) null else _mixMark(m.$1, m.$2, t),
            ],
          ),
      ],
      layers: [
        for (final p in layers)
          () {
            final from = p.a == null ? null : a.layers[p.a!];
            final to = p.b == null ? null : b.layers[p.b!];
            final l = (to ?? from)!;
            return (
              key: l.key,
              series: l.series,
              color: Color.lerp(from?.color ?? l.color, l.color, fade)!,
              offset: _mix(from?.offset ?? l.offset, l.offset, t),
              width: _mix(from?.width ?? l.width, l.width, t),
              // Bars grow and shrink instead.
              alpha: l.series is CBarSeries
                  ? 1.0
                  : alpha(from?.alpha, to?.alpha),
            );
          }(),
      ],
      ticks: [
        for (final p in ticks)
          () {
            final from = p.a == null ? null : a.ticks[p.a!];
            final to = p.b == null ? null : b.ticks[p.b!];
            final v = (to ?? from)!;
            return (
              key: v.key,
              at: _mix(from?.at ?? v.at, v.at, t),
              alpha: alpha(from?.alpha, to?.alpha),
            );
          }(),
      ],
      rules: [
        for (final p in rules)
          () {
            final from = p.a == null ? null : a.rules[p.a!];
            final to = p.b == null ? null : b.rules[p.b!];
            final v = (to ?? from)!;
            return (
              key: v.key,
              rule: v.rule,
              color: v.color,
              at: _mix(from?.at ?? v.at, v.at, t),
              to: v.to == null ? null : _mix(from?.to ?? v.to!, v.to!, t),
              alpha: alpha(from?.alpha, to?.alpha),
            );
          }(),
      ],
    );
  };
}

/// One arc. Slices that are leaving have no index.
typedef _Slice = ({Object key, Color color, double sweep, int? index});

List<_Slice> Function(double) _tweenSlices(List<_Slice> a, List<_Slice> b) {
  final pairs = _pairs(
    [for (final s in a) s.key],
    [for (final s in b) s.key],
    byIndex: true,
  );
  return (t) {
    // An overshoot would push the ring past a full turn.
    final at = t.clamp(0.0, 1.0);
    return [
      for (final p in pairs)
        () {
          final from = p.a == null ? null : a[p.a!];
          final to = p.b == null ? null : b[p.b!];
          final s = (to ?? from)!;
          return (
            key: s.key,
            color: Color.lerp(from?.color ?? s.color, s.color, at)!,
            sweep: _mix(from?.sweep ?? 0, to?.sweep ?? 0, at),
            index: to?.index,
          );
        }(),
    ];
  };
}
