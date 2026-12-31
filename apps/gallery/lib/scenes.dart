import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Landscapes that stand in for photos.
enum Scene {
  sunset(
    [Color(0xFF3B4C9B), Color(0xFFE58A7B), Color(0xFFF9C784)],
    [Color(0xFF8A5A83), Color(0xFF6A4A78), Color(0xFF43335C)],
    Color(0xFFFFE9C4),
  ),
  ocean(
    [Color(0xFF5BB8E8), Color(0xFFA9DDF3), Color(0xFFEAF7FB)],
    [Color(0xFF3E8FB8), Color(0xFF2A6F9A), Color(0xFF1A4E74)],
    Color(0xFFFFFFFF),
  ),
  forest(
    [Color(0xFFBFD9C6), Color(0xFFDDEBD8), Color(0xFFF6F3DC)],
    [Color(0xFF7FA98A), Color(0xFF4C7F62), Color(0xFF255140)],
    Color(0xFFFFF6CF),
  );

  new(this.sky, this.hills, this.sun);

  final List<Color> sky;
  final List<Color> hills;
  final Color sun;

  void _paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.linear(
            rect.topCenter,
            rect.bottomCenter,
            sky,
            [0, .55, 1],
          ),
      )
      ..drawCircle(
        Offset(size.width * (.3 + index * .2), size.height * .38),
        size.height * .1,
        Paint()..color = sun,
      );
    for (final (i, color) in hills.indexed) {
      final base = size.height * (.6 + i * .13);
      final path = Path()..moveTo(0, size.height);
      for (var x = 0.0; x <= size.width; x += 8) {
        final turn = x / size.width * math.pi * 2;
        final wave =
            math.sin(turn * (1 + i * .4) + i * 2 + index) +
            math.sin(turn * 2.7 + i + index * 3) * .4;
        path.lineTo(x, base - wave * size.height * .06);
      }
      canvas.drawPath(
        path
          ..lineTo(size.width, size.height)
          ..close(),
        Paint()..color = color,
      );
    }
  }
}

/// Draws a [scene] where a real app would load a photo.
@immutable
class SceneImage extends ImageProvider<SceneImage> {
  const new(this.scene);

  final Scene scene;

  static const _size = Size(1200, 800);

  @override
  Future<SceneImage> obtainKey(ImageConfiguration configuration) =>
      SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(SceneImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(_draw());

  Future<ImageInfo> _draw() async {
    final recorder = ui.PictureRecorder();
    scene._paint(Canvas(recorder), _size);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      _size.width.round(),
      _size.height.round(),
    );
    picture.dispose();
    return ImageInfo(image: image);
  }

  @override
  bool operator ==(Object other) => other is SceneImage && other.scene == scene;

  @override
  int get hashCode => scene.hashCode;
}
