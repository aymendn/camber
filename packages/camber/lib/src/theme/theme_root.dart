import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_controller.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How the whole app moves from one theme to the next.
enum CThemeTransition {
  /// The new theme appears at once.
  none(Duration.zero),

  /// The old theme fades out.
  fade(Duration(milliseconds: 280)),

  /// The new theme grows out of the last touch.
  reveal(Duration(milliseconds: 520));

  new(this.duration);

  /// How long it takes.
  final Duration duration;
}

/// Connects a [CThemeController] to the app. Place it above the navigator:
///
/// ```dart
/// WidgetsApp(
///   builder: (context, child) =>
///       CThemeRoot(controller: controller, child: child!),
/// );
/// ```
///
/// A theme change rebuilds the app once. The transition is a picture of the old
/// theme, drawn on top and removed on the GPU, so it stays smooth no matter how
/// much is on screen.
class CThemeRoot extends StatefulWidget {
  /// Creates the root theme.
  const new({
    required this.controller,
    required this.child,
    this.transition = CThemeTransition.fade,
    super.key,
  });

  /// Decides which theme to show.
  final CThemeController controller;

  /// How theme changes are animated. Skipped when the device asks for reduced
  /// motion.
  final CThemeTransition transition;

  /// The app.
  final Widget child;

  @override
  State<CThemeRoot> createState() => _CThemeRootState();
}

class _CThemeRootState extends State<CThemeRoot>
    with SingleTickerProviderStateMixin {
  final GlobalKey<State<StatefulWidget>> _boundary = GlobalKey();
  late final _progress = AnimationController(vsync: this)
    ..addStatusListener((status) {
      if (status.isCompleted) _clearSnapshot();
    });

  CThemeData? _data;
  ui.Image? _snapshot;
  Offset? _lastTouch;
  bool _animateNext = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_controllerChanged);
  }

  @override
  void didUpdateWidget(CThemeRoot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_controllerChanged);
      widget.controller.addListener(_controllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_controllerChanged);
    _progress.dispose();
    _snapshot?.dispose();
    super.dispose();
  }

  void _controllerChanged() =>
      setState(() => _animateNext = widget.controller.animate);

  void _clearSnapshot() => setState(() {
    _snapshot?.dispose();
    _snapshot = null;
  });

  /// Runs while building, so the boundary still shows the previous theme.
  void _startTransition() {
    if (!_animateNext ||
        widget.transition == CThemeTransition.none ||
        MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    final boundary = _boundary.currentContext?.findRenderObject();
    if (boundary is! _RenderSnapshotBoundary) return;
    final snapshot = boundary.capture(
      // More than 2x costs memory and isn't visible while moving.
      pixelRatio: math.min(2, MediaQuery.devicePixelRatioOf(context)),
    );
    if (snapshot == null) return;
    _snapshot?.dispose();
    _snapshot = snapshot;
    _progress.duration = widget.transition.duration;
    _progress.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.controller.theme.resolve(
      context,
      widget.controller.mode,
    );
    if (_data != null && _data != data) _startTransition();
    _data = data;
    // Changes that come from the device, not the controller, always animate.
    _animateNext = true;

    final dark = data.brightness == Brightness.dark;
    final snapshot = _snapshot;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Listener(
        behavior: HitTestBehavior.translucent,
        onPointerDown: (event) => _lastTouch = event.localPosition,
        // Wraps the transition as well: interrupting one starts from exactly
        // what is on screen.
        child: _SnapshotBoundary(
          key: _boundary,
          child: Stack(
            alignment: Alignment.topLeft,
            fit: StackFit.passthrough,
            children: [
              CTheme(data: data, child: widget.child),
              if (snapshot != null)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _TransitionPainter(
                        snapshot,
                        _progress,
                        reveal: widget.transition == CThemeTransition.reveal,
                        origin: _lastTouch,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SnapshotBoundary extends SingleChildRenderObjectWidget {
  const new({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSnapshotBoundary();
}

class _RenderSnapshotBoundary extends RenderRepaintBoundary {
  /// The last painted frame, or null before the first one.
  ///
  /// Unlike [toImageSync] this may be called when a repaint is pending, because
  /// the previous frame is exactly what a transition needs.
  ui.Image? capture({required double pixelRatio}) {
    final layer = this.layer;
    if (layer is! OffsetLayer || !hasSize || size.isEmpty) return null;
    return layer.toImageSync(Offset.zero & size, pixelRatio: pixelRatio);
  }
}

class _TransitionPainter extends CustomPainter {
  new(this.snapshot, this.progress, {required this.reveal, this.origin})
    : super(repaint: progress);

  final ui.Image snapshot;
  final Animation<double> progress;
  final bool reveal;
  final Offset? origin;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..filterQuality = FilterQuality.medium;
    if (reveal) {
      final center = origin ?? size.center(Offset.zero);
      final reach = Offset(
        math.max(center.dx, size.width - center.dx),
        math.max(center.dy, size.height - center.dy),
      ).distance;
      final t = Curves.easeInOutCubic.transform(progress.value);
      canvas.clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(Offset.zero & size)
          ..addOval(Rect.fromCircle(center: center, radius: reach * t)),
      );
    } else {
      final t = Curves.easeInOut.transform(progress.value);
      paint.color = Color.fromRGBO(0, 0, 0, 1 - t);
    }
    canvas.drawImageRect(
      snapshot,
      Offset.zero & Size(snapshot.width.toDouble(), snapshot.height.toDouble()),
      Offset.zero & size,
      paint,
    );
  }

  @override
  bool shouldRepaint(_TransitionPainter oldDelegate) =>
      oldDelegate.snapshot != snapshot;
}
