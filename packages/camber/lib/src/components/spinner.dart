import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:flutter/widgets.dart';

/// A rotating loading indicator in the ambient icon color.
class CSpinner extends StatefulWidget {
  /// Creates a spinner.
  const new({this.size = CSize.md, this.color, this.semanticLabel, super.key});

  /// 16, 24 or 32 across.
  final CSize size;

  /// Overrides the ambient icon color.
  final CColor? color;

  /// Read by screen readers.
  final String? semanticLabel;

  @override
  State<CSpinner> createState() => _CSpinnerState();
}

class _CSpinnerState extends State<CSpinner>
    with SingleTickerProviderStateMixin {
  // A progress indicator is information, not decoration, so it keeps turning
  // with reduced motion.
  late final _turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
    animationBehavior: AnimationBehavior.preserve,
  )..repeat();

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.semanticLabel ?? CLabels.of(context).loading,
    child: RotationTransition(
      turns: _turns,
      child: CustomPaint(
        size: Size.square(switch (widget.size) {
          CSize.sm => 16,
          CSize.md => 24,
          CSize.lg => 32,
        }),
        painter: _SpinnerPainter(
          widget.color?.of(context) ??
              IconTheme.of(context).color ??
              const Color(0xFF000000),
        ),
      ),
    ),
  );
}

class _SpinnerPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width / 9;
    final rect = (Offset.zero & size).deflate(width);
    canvas.drawArc(
      rect,
      .35,
      math.pi * 2 - .7,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round
        ..shader = SweepGradient(
          colors: [color.withValues(alpha: 0), color],
          stops: const [.05, .9],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter oldDelegate) => oldDelegate.color != color;
}
