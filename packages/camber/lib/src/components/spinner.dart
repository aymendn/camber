import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The shape of a [CSpinner].
enum CSpinnerVariant {
  /// An arc that fades out towards its tail.
  arc,

  /// A short arc on a quiet track.
  ring,

  /// Three dots that take turns.
  dots,

  /// Three bars that take turns.
  bars,

  /// A disc that grows and fades.
  pulse,

  /// Two arcs that turn in opposite directions.
  dualRing,
}

/// The look of a [CSpinner].
///
/// ```dart
/// const CThemeData(styles: [CSpinnerStyle(variant: .dots, color: .accent)])
/// ```
@immutable
class CSpinnerStyle extends CStyle<CSpinnerStyle> {
  /// Creates a partial style.
  const new({
    this.variant,
    this.color,
    this.track,
    this.size,
    this.strokeWidth,
    this.duration,
    this.gap,
    this.text,
    this.sizes,
  });

  /// The shape.
  final CSpinnerVariant? variant;

  /// The moving part. The color of the icons around it by default.
  final CColor? color;

  /// The circle behind a [CSpinnerVariant.ring]. A faded [color] by default.
  final CColor? track;

  /// The width and height.
  final double? size;

  /// The width of the lines. A part of [size] by default.
  final double? strokeWidth;

  /// How long one round takes.
  final Duration? duration;

  /// The space before the label.
  final double? gap;

  /// The font of the label.
  final TextStyle? text;

  /// More changes for one size.
  final Map<CSize, CSpinnerStyle>? sizes;

  @override
  CSpinnerStyle select(List<Enum> when) {
    var result = this;
    for (final size in when.whereType<CSize>()) {
      if (sizes?[size] case final style?) result = result.merge(style);
    }
    return result;
  }

  @override
  CSpinnerStyle merge(CSpinnerStyle closer) => CSpinnerStyle(
    variant: closer.variant ?? variant,
    color: closer.color ?? color,
    track: closer.track ?? track,
    size: closer.size ?? size,
    strokeWidth: closer.strokeWidth ?? strokeWidth,
    duration: closer.duration ?? duration,
    gap: closer.gap ?? gap,
    text: text?.merge(closer.text) ?? closer.text,
    sizes: mergeStyles(sizes, closer.sizes),
  );

  @override
  List<Object?> get props => [
    variant,
    color,
    track,
    size,
    strokeWidth,
    duration,
    gap,
    text,
    sizes,
  ];
}

/// Shows that something is going on, for a short wait.
///
/// ```dart
/// const CSpinner(variant: .dots, label: 'Looking for flights…')
/// ```
///
/// It keeps turning with reduced motion, because it is information and not
/// decoration. Only `CMotion.none` stops it.
class CSpinner extends StatefulWidget {
  /// Creates a spinner.
  const new({
    this.size = CSize.md,
    this.variant,
    this.color,
    this.label,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// 16, 24 or 32 across.
  final CSize size;

  /// The shape. The theme decides by default, or else it is an arc.
  final CSpinnerVariant? variant;

  /// Overrides the ambient icon color.
  final CColor? color;

  /// Shown next to it.
  final String? label;

  /// Read by screen readers. Defaults to [label] or `CLabels.loading`.
  final String? semanticLabel;

  /// Changes the look of this spinner only.
  final CSpinnerStyle? style;

  @override
  State<CSpinner> createState() => _CSpinnerState();
}

class _CSpinnerState extends State<CSpinner>
    with SingleTickerProviderStateMixin {
  late final _turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
    animationBehavior: AnimationBehavior.preserve,
  );
  late CSpinnerStyle _style;

  void _sync() {
    final theme = CTheme.of(context);
    _style = theme.style(
      CSpinnerStyle(
        variant: CSpinnerVariant.arc,
        color: .from(IconTheme.of(context).color ?? theme.colors.foreground),
        size: switch (widget.size) {
          CSize.sm => 16,
          CSize.md => 24,
          CSize.lg => 32,
        },
        gap: 8,
        text: theme.text.sm.medium,
      ),
      widget.style,
      [widget.size],
      CSpinnerStyle(variant: widget.variant, color: widget.color),
    );
    final duration =
        _style.duration ??
        Duration(
          milliseconds: switch (_style.variant!) {
            CSpinnerVariant.arc || CSpinnerVariant.ring => 850,
            CSpinnerVariant.dots || CSpinnerVariant.bars => 1100,
            CSpinnerVariant.pulse || CSpinnerVariant.dualRing => 1300,
          },
        );
    if (frozenOf(context) || duration <= Duration.zero) {
      // Somewhere in the middle, where every shape is easy to recognize.
      _turns.value = .3;
    } else if (!_turns.isAnimating || _turns.duration != duration) {
      _turns
        ..duration = duration
        ..repeat();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CSpinner oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    CColor? set(CColor? color) => color == CColor.auto ? null : color;
    final color =
        set(_style.color)?.of(context) ??
        IconTheme.of(context).color ??
        CTheme.of(context).colors.foreground;
    final size = _style.size!;
    final spinner = CustomPaint(
      size: Size.square(size),
      painter: _SpinnerPainter(
        _turns,
        variant: _style.variant!,
        color: color,
        track:
            set(_style.track)?.of(context) ??
            color.withValues(alpha: color.a * .2),
        strokeWidth: _style.strokeWidth ?? size / 9,
      ),
    );
    final label = widget.label;
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: widget.semanticLabel ?? label ?? CLabels.of(context).loading,
      child: label == null
          ? spinner
          : Row(
              mainAxisSize: MainAxisSize.min,
              spacing: _style.gap!,
              children: [
                spinner,
                Flexible(child: Text(label, style: _style.text)),
              ],
            ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  new(
    this.turns, {
    required this.variant,
    required this.color,
    required this.track,
    required this.strokeWidth,
  }) : super(repaint: turns);

  final Animation<double> turns;
  final CSpinnerVariant variant;
  final Color color;
  final Color track;
  final double strokeWidth;

  static const double _turn = math.pi * 2;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = turns.value;
    final side = size.shortestSide;
    final width = math.min(strokeWidth, side / 2);
    final center = size.center(Offset.zero);
    final rect = Rect.fromCircle(center: center, radius: (side - width) / 2);
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round;
    switch (variant) {
      case CSpinnerVariant.arc:
        canvas
          ..translate(center.dx, center.dy)
          ..rotate(_turn * t)
          ..translate(-center.dx, -center.dy)
          ..drawArc(
            rect,
            .35,
            _turn - .7,
            false,
            line
              ..shader = SweepGradient(
                colors: [color.withValues(alpha: 0), color],
                stops: const [.05, .9],
              ).createShader(rect),
          );
      case CSpinnerVariant.ring:
        canvas
          ..drawOval(rect, line..color = track)
          ..drawArc(rect, _turn * t, _turn * .28, false, line..color = color);
      case CSpinnerVariant.dualRing:
        final inner = rect.deflate(math.min(width * 2, rect.width / 2));
        canvas
          ..drawArc(rect, _turn * t, _turn * .35, false, line..color = color)
          ..drawArc(
            inner,
            -_turn * t * 2,
            _turn * .35,
            false,
            line..color = color.withValues(alpha: color.a * .55),
          );
      case CSpinnerVariant.dots:
        final radius = side / 9;
        for (var i = 0; i < 3; i++) {
          final wave = _wave(t - i * .16);
          canvas.drawCircle(
            center + Offset((i - 1) * side / 3, -wave * side / 7),
            radius,
            Paint()
              ..color = color.withValues(alpha: color.a * (.35 + .65 * wave)),
          );
        }
      case CSpinnerVariant.bars:
        final thick = side / 6;
        for (var i = 0; i < 3; i++) {
          final wave = _wave(t - i * .16);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(
                center: center + Offset((i - 1) * side / 3, 0),
                width: thick,
                height: side * (.4 + .5 * wave),
              ),
              Radius.circular(thick / 2),
            ),
            Paint()
              ..color = color.withValues(alpha: color.a * (.35 + .65 * wave)),
          );
        }
      case CSpinnerVariant.pulse:
        // Two discs, so that there is always one to see.
        for (final phase in [t, (t + .5) % 1]) {
          canvas.drawCircle(
            center,
            side / 2 * Curves.easeOut.transform(phase),
            Paint()
              ..color = color.withValues(alpha: color.a * .7 * (1 - phase)),
          );
        }
    }
  }

  /// Rises and falls once in the first 60% of a round, then rests.
  double _wave(double t) {
    final phase = t % 1;
    return phase > .6 ? 0 : math.sin(phase / .6 * math.pi);
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) =>
      oldDelegate.turns != turns ||
      oldDelegate.variant != variant ||
      oldDelegate.color != color ||
      oldDelegate.track != track ||
      oldDelegate.strokeWidth != strokeWidth;
}
