import 'package:flutter/widgets.dart';

/// A few line icons for the demos. Real apps bring their own icon font.
enum DemoIcon {
  menu('M4 6 H20 M4 12 H20 M4 18 H20'),
  plus('M12 5 L12 19 M5 12 L19 12'),
  arrow('M5 12 L19 12 M13 6 L19 12 L13 18'),
  back('M19 12 L5 12 M11 6 L5 12 L11 18'),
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
  ),
  shield(
    'M12 3 L19 6 L19 11 C19 16 16 19 12 21 C8 19 5 16 5 11 L5 6 Z '
    'M9 12 L11 14 L15 10',
  ),
  share('M12 3 L12 15 M8 7 L12 3 L16 7 M5 12 L5 20 L19 20 L19 12'),
  save('M3 3 H16 L21 8 V21 H3 V3 Z M8 3 V9 H15 V3 M8 21 V14 H16 V21'),
  copy('M9 9 L20 9 L20 20 L9 20 Z M5 15 L4 15 L4 4 L15 4 L15 5'),
  edit('M4 20 L4 16 L16 4 L20 8 L8 20 Z'),
  bolt('M13 3 L5 14 L11 14 L10 21 L19 10 L13 10 Z'),
  star(
    'M12 3 L14.7 9 L21 9.7 L16.3 14 L17.6 20.5 L12 17.2 L6.4 20.5 L7.7 14 '
    'L3 9.7 L9.3 9 Z',
  ),
  leaf('M6 17 C3 8 10 4 20 4 C20 14 15 20 6 17 M4 21 C6 15 9 12 14 9'),
  car(
    'M4 16 L4 12 L6 7 L18 7 L20 12 L20 16 Z M4 12 L20 12 '
    'M7 16 L7 18 M17 16 L17 18',
  ),
  check('M5 12.5 L10 17 L19 7.5'),
  bell('M6 17 L6 11 C6 3 18 3 18 11 L18 17 Z M4 17 L20 17 M10 20.5 L14 20.5'),
  more('O5.5 12 .8 O12 12 .8 O18.5 12 .8'),
  play('M8 5 L19 12 L8 19 Z'),
  pause('M8 5 L8 19 M16 5 L16 19'),
  github('''
M12 0.8C5.81 0.8 0.8 5.81 0.8 12C0.8 16.96 4.01 21.14 8.46 22.63
C9.02 22.72 9.23 22.39 9.23 22.09C9.23 21.83 9.21 20.95 9.21 20.01
C6.4 20.53 5.67 19.32 5.45 18.69C5.32 18.37 4.78 17.38 4.3 17.11
C3.91 16.9 3.35 16.38 4.29 16.37C5.17 16.35 5.8 17.18 6.01 17.52
C7.02 19.21 8.63 18.73 9.27 18.44C9.37 17.71 9.66 17.22 9.98 16.94
C7.49 16.66 4.89 15.7 4.89 11.41C4.89 10.19 5.32 9.19 6.04 8.4
C5.92 8.12 5.53 6.97 6.15 5.43C6.15 5.43 7.09 5.14 9.23 6.58
C10.12 6.33 11.08 6.2 12.03 6.2C12.98 6.2 13.93 6.33 14.83 6.58
C16.97 5.13 17.91 5.43 17.91 5.43C18.52 6.97 18.13 8.12 18.02 8.4
C18.73 9.19 19.17 10.18 19.17 11.41
C19.17 15.71 16.55 16.66 14.06 16.94
C14.46 17.29 14.81 17.96 14.81 19.01C14.81 20.51 14.8 21.72 14.8 22.09
C14.8 22.39 15.01 22.74 15.57 22.63
C17.79 21.87 19.72 20.44 21.09 18.54C22.46 16.63 23.2 14.35 23.2 12
C23.2 5.81 18.19 0.8 12 0.8Z''', filled: true);

  new(this.data, {this.filled = false});

  final String data;
  final bool filled;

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
          (icon == DemoIcon.arrow || icon == DemoIcon.back) &&
          Directionality.of(context) == TextDirection.rtl,
      child: CustomPaint(
        size: Size.square(theme.size ?? 20),
        painter: LineIconPainter(
          icon.data,
          theme.color ?? const Color(0xFF000000),
          filled: icon.filled,
        ),
      ),
    );
  }
}

/// Paints a 24-unit path in the same style as the gallery icons.
class LineIconPainter extends CustomPainter {
  const new(this.path, this.color, {this.filled = false});

  final String path;
  final bool filled;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..scale(size.width / 24)
      ..drawPath(
        parsePath(path),
        Paint()
          ..color = color
          ..style = filled ? PaintingStyle.fill : PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
  }

  @override
  bool shouldRepaint(LineIconPainter oldDelegate) =>
      oldDelegate.path != path ||
      oldDelegate.filled != filled ||
      oldDelegate.color != color;
}

final _number = RegExp('[-.0-9]+');
final _command = RegExp('([MLHVQCOZ])([^MLHVQCOZ]*)');

/// Reads the part of the SVG path syntax used here: absolute commands only,
/// plus `O x y radius` for a circle.
Path parsePath(String data) {
  final path = Path();
  var x = 0.0;
  var y = 0.0;
  for (final match in _command.allMatches(data)) {
    final n = [
      for (final part in _number.allMatches(match[2]!)) double.parse(part[0]!),
    ];
    switch (match[1]) {
      case 'M':
        path.moveTo(n[0], n[1]);
      case 'L':
        path.lineTo(n[0], n[1]);
      case 'H':
        path.lineTo(n[0], y);
      case 'V':
        path.lineTo(x, n[0]);
      case 'Q':
        path.quadraticBezierTo(n[0], n[1], n[2], n[3]);
      case 'C':
        path.cubicTo(n[0], n[1], n[2], n[3], n[4], n[5]);
      case 'O':
        path.addOval(Rect.fromCircle(center: Offset(n[0], n[1]), radius: n[2]));
      case _:
        path.close();
    }
    switch (match[1]) {
      case 'H':
        x = n[0];
      case 'V':
        y = n[0];
      case 'M' || 'L' || 'Q' || 'C':
        x = n[n.length - 2];
        y = n.last;
    }
  }
  return path;
}
