// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The keyboard focus ring around a control.
class FocusRing extends StatelessWidget {
  const new({
    required this.visible,
    required this.radius,
    required this.child,
    this.gap = 2,
    this.color,
    super.key,
  });

  /// From 0 to 1.
  final double visible;
  final double radius;
  final double gap;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(
    foregroundPainter: visible <= 0
        ? null
        : _FocusRingPainter(
            color: color ?? CTheme.of(context).colors.focus,
            visible: visible.clamp(0, 1),
            radius: radius,
            gap: gap,
          ),
    child: child,
  );
}

class _FocusRingPainter extends CustomPainter {
  const new({
    required this.color,
    required this.visible,
    required this.radius,
    required this.gap,
  });

  final Color color;
  final double visible;
  final double radius;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    const width = 2.0;
    final grow = gap + width / 2;
    final rect = (Offset.zero & size).inflate(grow);
    final shape = CShape(radius + grow);
    canvas.drawPath(
      shape.getOuterPath(rect),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color.withValues(alpha: color.a * visible),
    );
  }

  @override
  bool shouldRepaint(_FocusRingPainter oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.visible != visible ||
      oldDelegate.radius != radius ||
      oldDelegate.gap != gap;
}
