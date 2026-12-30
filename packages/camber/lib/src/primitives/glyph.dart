// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:flutter/widgets.dart';

/// The few icons components need themselves. Apps bring their own icon set.
enum Glyph { check, minus, close, info, alert, chevron, search }

/// Draws a [Glyph] in the ambient icon color.
class GlyphIcon extends StatelessWidget {
  const new(this.glyph, {this.size, this.color, this.progress = 1, super.key});

  final Glyph glyph;
  final double? size;
  final Color? color;

  /// How much of the stroke is drawn, from 0 to 1.
  final double progress;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(size ?? theme.size ?? 20),
      painter: _GlyphPainter(
        glyph,
        color ?? theme.color ?? const Color(0xFF000000),
        progress.clamp(0, 1),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const new(this.glyph, this.color, this.progress);

  final Glyph glyph;
  final Color color;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0) return;
    canvas.scale(size.width / 24);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (glyph) {
      case Glyph.check:
        final path = Path()
          ..moveTo(5.5, 12.5)
          ..lineTo(10, 17)
          ..lineTo(18.5, 7.5);
        final metric = path.computeMetrics().first;
        canvas.drawPath(
          metric.extractPath(0, metric.length * progress),
          stroke..strokeWidth = 3,
        );
      case Glyph.minus:
        canvas.drawLine(
          Offset(12 - 6 * progress, 12),
          Offset(12 + 6 * progress, 12),
          stroke..strokeWidth = 3,
        );
      case Glyph.close:
        canvas
          ..drawLine(const Offset(7, 7), const Offset(17, 17), stroke)
          ..drawLine(const Offset(17, 7), const Offset(7, 17), stroke);
      case Glyph.chevron:
        canvas.drawPath(
          Path()
            ..moveTo(7, 10)
            ..lineTo(12, 15)
            ..lineTo(17, 10),
          stroke..strokeWidth = 2.2,
        );
      case Glyph.search:
        canvas
          ..drawCircle(const Offset(11, 11), 6.5, stroke..strokeWidth = 2)
          ..drawLine(const Offset(16, 16), const Offset(20, 20), stroke);
      case Glyph.info || Glyph.alert:
        final up = glyph == Glyph.info ? 1.0 : -1.0;
        canvas
          ..drawCircle(const Offset(12, 12), 9.5, stroke..strokeWidth = 2)
          ..drawLine(
            Offset(12, 12 - .5 * up),
            Offset(12, 12 + 4.5 * up),
            stroke,
          )
          ..drawCircle(Offset(12, 12 - 4 * up), 1.3, fill);
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.progress != progress;
}
