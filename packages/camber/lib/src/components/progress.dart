import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CProgress] bar or circle.
@immutable
class CProgressStyle extends CStyle<CProgressStyle> {
  /// Creates a partial style.
  const new({this.track, this.fill, this.thickness, this.diameter, this.sizes});

  /// The empty part.
  final CPartStyle? track;

  /// The completed part.
  final CPartStyle? fill;

  /// The bar height or ring width.
  final double? thickness;

  /// The outer diameter of a circle.
  final double? diameter;

  /// More changes for one size.
  final Map<CSize, CProgressStyle>? sizes;

  @override
  CProgressStyle select(List<Enum> when) {
    var result = this;
    for (final size in when.whereType<CSize>()) {
      if (sizes?[size] case final style?) result = result.merge(style);
    }
    return result;
  }

  @override
  CProgressStyle merge(CProgressStyle closer) => CProgressStyle(
    track: CPartStyle.merge(track, closer.track),
    fill: CPartStyle.merge(fill, closer.fill),
    thickness: closer.thickness ?? thickness,
    diameter: closer.diameter ?? diameter,
    sizes: mergeStyles(sizes, closer.sizes),
  );

  @override
  List<Object?> get props => [track, fill, thickness, diameter, sizes];
}

/// Shows how much of a task is done. Pass null while the total is unknown.
/// Use CSpinner for a short wait with no progress to report.
///
/// ```dart
/// CProgress(value: .4, label: 'Uploading', valueText: '4 of 10')
/// ```
class CProgress extends StatefulWidget {
  /// Creates a horizontal bar.
  const new({
    required this.value,
    this.label,
    this.valueText,
    this.color,
    this.size = CSize.md,
    this.style,
    this.semanticLabel,
    super.key,
  }) : _circle = false,
       child = null,
       assert(
         value == null || value >= 0 && value <= 1,
         'Expected a fraction from 0 to 1.',
       );

  /// Creates a ring with an optional centered [child].
  const new circle({
    required this.value,
    this.child,
    this.color,
    this.size = CSize.md,
    this.style,
    this.semanticLabel,
    super.key,
  }) : _circle = true,
       label = null,
       valueText = null,
       assert(
         value == null || value >= 0 && value <= 1,
         'Expected a fraction from 0 to 1.',
       );

  /// The fraction complete, or null while unknown.
  final double? value;

  /// Shown above the start of the bar.
  final String? label;

  /// Shown above the end and announced alongside the label.
  final String? valueText;

  /// An icon or short text inside the ring.
  final Widget? child;

  /// The color of the fill. The accent by default. [CColor.neutral] uses the
  /// text color, because the track is gray already.
  final CColor? color;

  /// Sets the thickness and circle diameter.
  final CSize size;

  /// Changes the look of this indicator.
  final CProgressStyle? style;

  /// Read in place of [label] by screen readers.
  final String? semanticLabel;

  final bool _circle;

  @override
  State<CProgress> createState() => _ProgressState();
}

class _ProgressState extends State<CProgress>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController.unbounded(
    vsync: this,
    value: widget.value ?? 0,
  );
  bool _still = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _still = stillOf(context);
    if (_still) {
      _motion.value = widget.value ?? .5;
    } else if (widget.value == null && !_motion.isAnimating) {
      _loop();
    }
  }

  void _loop() {
    _motion.repeat(min: 0, max: 1, period: const Duration(milliseconds: 1500));
  }

  @override
  void didUpdateWidget(CProgress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value == widget.value) return;
    final value = widget.value;
    if (value == null) {
      _motion.value = _still ? .5 : 0;
      if (!_still) _loop();
    } else {
      if (oldWidget.value == null) _motion.value = 0;
      _motion.springTo(context, value, spring: CSpring.move);
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final (thickness, diameter) = switch (widget.size) {
      CSize.sm => (4.0, 32.0),
      CSize.md => (6.0, 52.0),
      CSize.lg => (8.0, 80.0),
    };
    final color = widget.color == CColor.neutral
        ? CColor.foreground
        : widget.color;
    final style = theme.style(
      CProgressStyle(
        track: .new(background: .from(colors.surfaceTertiary), radius: .full),
        fill: const .new(background: .accent),
        thickness: thickness,
        diameter: diameter,
      ),
      widget.style,
      [widget.size],
      color == null ? null : CProgressStyle(fill: .new(background: color)),
    );
    final value = widget.value;
    final circle = widget._circle;
    final indicator = RepaintBoundary(
      child: CustomPaint(
        painter: _ProgressPainter(
          _motion,
          track: style.track!.background!.or(.neutral).of(context),
          fill: style.fill!.background!.or(.accent).of(context),
          thickness: style.thickness!,
          corner: theme.corner(style.track!.radius!),
          circle: circle,
          unknown: value == null,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        size: circle ? Size.square(style.diameter!) : Size.infinite,
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      role: value == null
          ? SemanticsRole.loadingSpinner
          : SemanticsRole.progressBar,
      minValue: value == null ? null : '0',
      maxValue: value == null ? null : '100',
      label: [
        widget.semanticLabel ?? widget.label,
        widget.valueText,
      ].nonNulls.join(', '),
      value: value == null ? null : '${(value * 100).round()}%',
      child: circle
          ? Stack(
              alignment: Alignment.center,
              children: [
                indicator,
                if (widget.child case final child?)
                  Positioned.fill(
                    child: Padding(
                      padding: EdgeInsets.all(style.thickness! + 2),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: DefaultTextStyle(
                          style: theme.text.sm.semibold.copyWith(
                            color: colors.foreground,
                          ),
                          child: child,
                        ),
                      ),
                    ),
                  ),
              ],
            )
          : LimitedBox(
              // In a row or a horizontal list, there is no width to fill.
              maxWidth: 200,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 8,
                children: [
                  if (widget.label != null || widget.valueText != null)
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: 8,
                      children: [
                        Text(
                          widget.label ?? '',
                          style: theme.text.sm.medium.copyWith(
                            color: colors.foreground,
                          ),
                        ),
                        if (widget.valueText case final text?)
                          Text(
                            text,
                            style: theme.text.sm.copyWith(
                              color: colors.muted,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                      ],
                    ),
                  SizedBox(height: style.thickness, child: indicator),
                ],
              ),
            ),
    );
  }
}

class _ProgressPainter extends CustomPainter {
  new(
    this.motion, {
    required this.track,
    required this.fill,
    required this.thickness,
    required this.corner,
    required this.circle,
    required this.unknown,
    required this.rtl,
  }) : super(repaint: motion);

  final Animation<double> motion;
  final Color track;
  final Color fill;
  final double thickness;
  final double corner;
  final bool circle;
  final bool unknown;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final t = motion.value.clamp(0.0, 1.0);
    final paint = Paint()..color = track;
    if (circle) {
      const turn = 2 * math.pi;
      final width = math.min(thickness, size.shortestSide / 2);
      final rect = Rect.fromCircle(
        center: size.center(Offset.zero),
        radius: (size.shortestSide - width) / 2,
      );
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round;
      canvas.drawOval(rect, paint);
      if (!unknown && t == 0) return;
      final length = unknown ? .35 - .18 * math.cos(turn * t) : t;
      canvas.drawArc(
        rect,
        turn * ((unknown ? t : 0) - .25),
        turn * length,
        false,
        paint..color = fill,
      );
    } else {
      final rect = Offset.zero & size;
      final radius = Radius.circular(math.min(corner, size.height / 2));
      final bar = RRect.fromRectAndRadius(rect, radius);
      canvas.drawRRect(bar, paint);
      if (!unknown && t == 0) return;
      final start = unknown ? 1.4 * t - .4 : 0.0;
      final end = unknown ? start + .4 : t;
      canvas
        ..save()
        ..clipRRect(bar)
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTRB(
              (rtl ? 1 - end : start) * size.width,
              0,
              (rtl ? 1 - start : end) * size.width,
              size.height,
            ),
            radius,
          ),
          paint..color = fill,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ProgressPainter oldDelegate) =>
      oldDelegate.track != track ||
      oldDelegate.fill != fill ||
      oldDelegate.thickness != thickness ||
      oldDelegate.corner != corner ||
      oldDelegate.circle != circle ||
      oldDelegate.unknown != unknown ||
      oldDelegate.rtl != rtl ||
      oldDelegate.motion != motion;
}
