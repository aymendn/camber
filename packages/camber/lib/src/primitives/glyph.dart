// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/icons.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The few icons components need themselves. Apps bring their own icon set.
enum Glyph {
  check,
  minus,
  plus,
  close,
  info,
  alert,
  chevron,
  search,
  eye,
  eyeOff,
  calendar,
  clock,
  more,
  image;

  /// What the theme has instead.
  IconData? replacement(CIcons icons) => switch (this) {
    check => icons.check,
    minus => icons.minus,
    plus => icons.plus,
    close => icons.close,
    info => icons.info,
    alert => icons.alert,
    chevron => icons.chevron,
    search => icons.search,
    eye => icons.eye,
    eyeOff => icons.eyeOff,
    calendar => icons.calendar,
    clock => icons.clock,
    more => icons.more,
    image => icons.image,
  };
}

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
    final icon = glyph.replacement(CTheme.of(context).icons);
    if (icon != null) {
      final shown = progress.clamp(0.0, 1.0);
      return Opacity(
        opacity: shown,
        child: Icon(icon, size: size ?? theme.size ?? 20, color: color),
      );
    }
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

/// An arrow in reading direction, or against it with [back].
class SideArrow extends StatelessWidget {
  const new({this.back = false, this.size, this.color, super.key});

  final bool back;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) => RotatedBox(
    quarterTurns: back == (Directionality.of(context) == TextDirection.rtl)
        ? 3
        : 1,
    child: GlyphIcon(Glyph.chevron, size: size, color: color),
  );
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
      case Glyph.plus:
        canvas
          ..drawLine(const Offset(12, 6), const Offset(12, 18), stroke)
          ..drawLine(const Offset(6, 12), const Offset(18, 12), stroke);
      case Glyph.more:
        for (final x in const [5.5, 12.0, 18.5]) {
          canvas.drawCircle(Offset(x, 12), 1.8, fill);
        }
      case Glyph.clock:
        canvas
          ..drawCircle(const Offset(12, 12), 9, stroke..strokeWidth = 2)
          ..drawPath(
            Path()
              ..moveTo(12, 7)
              ..lineTo(12, 12)
              ..lineTo(15.5, 14),
            stroke,
          );
      case Glyph.calendar:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(3.5, 5, 20.5, 20.5, const Radius.circular(4)),
            stroke..strokeWidth = 2,
          )
          ..drawLine(const Offset(3.5, 10), const Offset(20.5, 10), stroke)
          ..drawLine(const Offset(8, 3), const Offset(8, 6), stroke)
          ..drawLine(const Offset(16, 3), const Offset(16, 6), stroke);
      case Glyph.eye || Glyph.eyeOff:
        canvas
          ..drawPath(
            Path()
              ..moveTo(2.5, 12)
              ..quadraticBezierTo(12, 0, 21.5, 12)
              ..quadraticBezierTo(12, 24, 2.5, 12),
            stroke..strokeWidth = 2,
          )
          ..drawCircle(const Offset(12, 12), 2.8, stroke);
        if (glyph == Glyph.eyeOff) {
          canvas.drawLine(const Offset(4, 20), const Offset(20, 4), stroke);
        }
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
      case Glyph.image:
        canvas
          ..drawRRect(
            RRect.fromLTRBR(3.5, 4.5, 20.5, 19.5, const Radius.circular(3.5)),
            stroke..strokeWidth = 2,
          )
          ..drawCircle(const Offset(8.5, 9.5), 1.5, fill)
          ..drawPath(
            Path()
              ..moveTo(4.5, 17.5)
              ..lineTo(9.5, 12.5)
              ..lineTo(13, 15.5)
              ..lineTo(16, 12.5)
              ..lineTo(19.5, 16.5),
            stroke..strokeWidth = 1.8,
          );
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.progress != progress;
}
