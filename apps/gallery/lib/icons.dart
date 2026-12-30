import 'package:flutter/widgets.dart';

/// A few line icons for the demos. Real apps bring their own icon font.
enum DemoIcon {
  plus('M12 5 L12 19 M5 12 L19 12'),
  arrow('M5 12 L19 12 M13 6 L19 12 L13 18'),
  search('O11 11 6.5 M16 16 L20 20'),
  trash('M4 7 L20 7 M9 7 L9 4 L15 4 L15 7 M6 7 L7 20 L17 20 L18 7'),
  mail('M3 6 L21 6 L21 18 L3 18 Z M3 7 L12 13 L21 7'),
  sun(
    'O12 12 4 M12 2 L12 4 M12 20 L12 22 M2 12 L4 12 M20 12 L22 12 '
    'M5 5 L6.4 6.4 M17.6 17.6 L19 19 M19 5 L17.6 6.4 M6.4 17.6 L5 19',
  ),
  moon('M20 14 C16 22 4 20 4 11 C4 7 7 4 10 4 C8 10 13 16 20 14'),
  palette('O12 12 9 O8.5 10 .8 O12 7.5 .8 O15.5 10 .8 O9 14.5 .8'),
  heart(
    'M12 20 C2 14 2 9 4 7 C7 3 11 5 12 8 C13 5 17 3 20 7 C22 9 22 14 12 20',
  );

  new(this.data);

  final String data;

  /// The icon as a widget, in the ambient color and size.
  Widget get widget => _DemoIconView(this);
}

class _DemoIconView extends StatelessWidget {
  const new(this.icon);

  final DemoIcon icon;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return Transform.flip(
      flipX:
          icon == DemoIcon.arrow &&
          Directionality.of(context) == TextDirection.rtl,
      child: CustomPaint(
        size: Size.square(theme.size ?? 20),
        painter: _DemoIconPainter(icon, theme.color ?? const Color(0xFF000000)),
      ),
    );
  }
}

class _DemoIconPainter extends CustomPainter {
  const new(this.icon, this.color);

  final DemoIcon icon;
  final Color color;

  static final _command = RegExp('([MLOCZ])([^MLOCZ]*)');

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final path = Path();
    for (final match in _command.allMatches(icon.data)) {
      final n = [
        for (final part in match[2]!.trim().split(' '))
          if (part.isNotEmpty) double.parse(part),
      ];
      switch (match[1]) {
        case 'M':
          path.moveTo(n[0], n[1]);
        case 'L':
          path.lineTo(n[0], n[1]);
        case 'O':
          path.addOval(
            Rect.fromCircle(center: Offset(n[0], n[1]), radius: n[2]),
          );
        case 'C':
          path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
        case _:
          path.close();
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_DemoIconPainter oldDelegate) =>
      oldDelegate.icon != icon || oldDelegate.color != color;
}
