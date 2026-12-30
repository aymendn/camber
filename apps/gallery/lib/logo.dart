import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

/// The Camber logo, in the colors for the current theme.
class Logo extends StatelessWidget {
  const new({this.height = 20, super.key});

  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Camber',
    image: true,
    child: CustomPaint(
      size: Size(height * _LogoPainter.box.aspectRatio, height),
      painter: _LogoPainter(
        dark: CTheme.of(context).brightness == Brightness.dark,
      ),
    ),
  );
}

/// Draws the same paths as `brand/camber-logo-on-*.svg`.
class _LogoPainter extends CustomPainter {
  const new({required this.dark});

  final bool dark;

  static const box = Size(507.5, 81.5);

  static final Path _shape = parsePath('''
M15.42 51.13C42.92 34.96 77.08 34.96 104.58 51.13
Q109.21 54.04 106.13 58.60L94.39 76.01Q91.31 80.57 86.65 77.75
C70.04 68.75 49.96 68.75 33.35 77.75Q28.69 80.57 25.61 76.01
L13.87 58.60Q10.79 54.04 15.42 51.13Z''');
  static final Path _middle = parsePath('''
M16.88 63.06C42.94 45.49 77.06 45.49 103.12 63.06L90.42 81.90
C72.04 69.50 47.96 69.50 29.58 81.90Z''');
  static final Path _bottom = parsePath('''
M22.78 71.82C45.27 56.65 74.73 56.65 97.22 71.82L90.42 81.90
C72.04 69.50 47.96 69.50 29.58 81.90Z''');

  /// Each layer without the one on top of it, or its color would show through
  /// at the edges. A slight overlap hides the seams.
  static final List<Path> _layers = [
    _cut(_shape, _middle),
    _cut(_and(_shape, _middle), _bottom),
    _and(_shape, _bottom),
  ];

  static Path _and(Path a, Path b) =>
      Path.combine(PathOperation.intersect, a, b);
  static Path _cut(Path path, Path next) => Path.combine(
    PathOperation.difference,
    path,
    next.shift(const Offset(0, 1)),
  );

  static final Path _word = parsePath('''
M201.6 66.2Q196.9 71.6 190 74.75Q183.1 77.9 174.1 77.9
Q165.9 77.9 158.95 75.2Q152 72.5 146.9 67.55Q141.8 62.6 138.9 55.7
Q136 48.8 136 40.5Q136 32 138.95 25.1Q141.9 18.2 147.1 13.35
Q152.3 8.5 159.3 5.9Q166.3 3.3 174.4 3.3Q181.9 3.3 189.15 5.95
Q196.4 8.6 200.9 13.7L189.3 25.3Q186.9 22 183 20.4Q179.1 18.8 175 18.8
Q170.5 18.8 166.75 20.45Q163 22.1 160.3 25Q157.6 27.9 156.1 31.85
Q154.6 35.8 154.6 40.5Q154.6 45.3 156.1 49.3Q157.6 53.3 160.25 56.15
Q162.9 59 166.6 60.6Q170.3 62.2 174.7 62.2Q179.8 62.2 183.6 60.2
Q187.4 58.2 189.7 55L201.6 66.2ZM235.2 54.3H233.1
Q230.4 54.3 227.65 54.55Q224.9 54.8 222.75 55.5Q220.6 56.2 219.2 57.55
Q217.8 58.9 217.8 61.1Q217.8 62.5 218.45 63.5Q219.1 64.5 220.1 65.1
Q221.1 65.7 222.4 65.95Q223.7 66.2 224.9 66.2Q229.9 66.2 232.55 63.45
Q235.2 60.7 235.2 56ZM205.1 33Q209.5 28.8 215.35 26.7
Q221.2 24.6 227.3 24.6Q233.6 24.6 237.95 26.15Q242.3 27.7 245 30.95
Q247.7 34.2 248.95 39.15Q250.2 44.1 250.2 50.9V76H235.2V70.7H234.9
Q233 73.8 229.15 75.5Q225.3 77.2 220.8 77.2Q217.8 77.2 214.6 76.4
Q211.4 75.6 208.75 73.8Q206.1 72 204.4 69Q202.7 66 202.7 61.6
Q202.7 56.2 205.65 52.9Q208.6 49.6 213.25 47.8Q217.9 46 223.6 45.4
Q229.3 44.8 234.7 44.8V44Q234.7 40.3 232.1 38.55Q229.5 36.8 225.7 36.8
Q222.2 36.8 218.95 38.3Q215.7 39.8 213.4 41.9ZM323.8 76V48.8
Q323.8 46.7 323.5 44.75Q323.2 42.8 322.4 41.4Q321.6 40 320.25 39.15
Q318.9 38.3 316.7 38.3Q314.6 38.3 313.05 39.2Q311.5 40.1 310.45 41.6
Q309.4 43.1 308.9 45.05Q308.4 47 308.4 49.1V76H292V47.6
Q292 43.3 290.3 40.8Q288.6 38.3 284.9 38.3Q281 38.3 278.85 41.4
Q276.7 44.5 276.7 49V76H260.2V26.2H276.1V33.1H276.3
Q277.2 31.5 278.55 30Q279.9 28.5 281.8 27.35Q283.7 26.2 286.05 25.5
Q288.4 24.8 291.2 24.8Q296.6 24.8 300.35 27Q304.1 29.2 306.2 33.3
Q308.7 29.4 312.6 27.1Q316.5 24.8 322.1 24.8Q327.2 24.8 330.65 26.65
Q334.1 28.5 336.2 31.45Q338.3 34.4 339.25 38.05Q340.2 41.7 340.2 45.2
V76ZM405.9 50.9Q405.9 56.1 404.3 60.9Q402.7 65.7 399.65 69.35
Q396.6 73 392.2 75.2Q387.8 77.4 382.2 77.4Q377.2 77.4 372.75 75.35
Q368.3 73.3 365.9 69.5H365.7V76H350.6V0.4H367V31.5H367.2
Q369.3 29 373.1 26.9Q376.9 24.8 382.4 24.8Q387.8 24.8 392.15 26.9
Q396.5 29 399.55 32.6Q402.6 36.2 404.25 40.95Q405.9 45.7 405.9 50.9Z
M390.1 50.9Q390.1 48.5 389.35 46.2Q388.6 43.9 387.1 42.15
Q385.6 40.4 383.4 39.3Q381.2 38.2 378.3 38.2Q375.5 38.2 373.3 39.3
Q371.1 40.4 369.55 42.2Q368 44 367.15 46.3Q366.3 48.6 366.3 51
Q366.3 53.4 367.15 55.7Q368 58 369.55 59.8Q371.1 61.6 373.3 62.7
Q375.5 63.8 378.3 63.8Q381.2 63.8 383.4 62.7Q385.6 61.6 387.1 59.8
Q388.6 58 389.35 55.65Q390.1 53.3 390.1 50.9ZM448.4 45.4
Q448.4 41.5 445.95 38.7Q443.5 35.9 438.6 35.9Q436.2 35.9 434.2 36.65
Q432.2 37.4 430.7 38.7Q429.2 40 428.3 41.75Q427.4 43.5 427.3 45.4Z
M463.5 51.7Q463.5 52.7 463.5 53.7Q463.5 54.7 463.4 55.6H427.3
Q427.5 57.7 428.55 59.4Q429.6 61.1 431.25 62.35Q432.9 63.6 434.95 64.3
Q437 65 439.2 65Q443.1 65 445.8 63.55Q448.5 62.1 450.2 59.8L461.6 67
Q458.1 72.1 452.35 74.85Q446.6 77.6 439 77.6Q433.4 77.6 428.4 75.85
Q423.4 74.1 419.65 70.75Q415.9 67.4 413.75 62.5Q411.6 57.6 411.6 51.3
Q411.6 45.2 413.7 40.25Q415.8 35.3 419.4 31.85Q423 28.4 427.9 26.5
Q432.8 24.6 438.5 24.6Q444 24.6 448.6 26.45Q453.2 28.3 456.5 31.8
Q459.8 35.3 461.65 40.3Q463.5 45.3 463.5 51.7ZM503.8 39.6
Q502.7 39.3 501.65 39.2Q500.6 39.1 499.6 39.1Q496.3 39.1 494.05 40.3
Q491.8 41.5 490.45 43.2Q489.1 44.9 488.5 46.9Q487.9 48.9 487.9 50.4V76
H471.5V26.2H487.3V33.4H487.5Q489.4 29.6 492.9 27.2Q496.4 24.8 501 24.8
Q502 24.8 502.95 24.9Q503.9 25 504.5 25.2Z''');

  @override
  void paint(Canvas canvas, Size size) {
    final colors = dark
        ? const [Color(0xFFFFFFFF), Color(0xFFA6A6AC), Color(0xFF58585E)]
        : const [Color(0xFF0A0A0B), Color(0xFF56565C), Color(0xFFA6A6AC)];
    canvas
      ..scale(size.height / box.height)
      ..translate(1, 1.6)
      ..drawPath(
        _word,
        Paint()
          ..color = dark ? const Color(0xFFFAFAFA) : const Color(0xFF0A0A0B),
      )
      ..translate(-14.95, -30.51)
      ..scale(1.1824);
    for (final (index, layer) in _layers.indexed) {
      canvas.drawPath(layer, Paint()..color = colors[index]);
    }
  }

  @override
  bool shouldRepaint(_LogoPainter oldDelegate) => oldDelegate.dark != dark;
}
