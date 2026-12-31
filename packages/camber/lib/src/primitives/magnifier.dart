// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Enlarges the text under the finger while the cursor or a handle is dragged.
final textMagnifier = TextMagnifierConfiguration(
  shouldDisplayHandlesInMagnifier: false,
  magnifierBuilder: (context, controller, info) => isTouchPlatform
      ? TextMagnifier(controller: controller, info: info)
      : null,
);

class TextMagnifier extends StatefulWidget {
  const new({required this.controller, required this.info, super.key});

  final MagnifierController controller;
  final ValueNotifier<MagnifierInfo> info;

  static const size = Size(108, 48);

  @override
  State<TextMagnifier> createState() => _TextMagnifierState();
}

class _TextMagnifierState extends State<TextMagnifier>
    with SingleTickerProviderStateMixin {
  late final _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 180),
    reverseDuration: const Duration(milliseconds: 120),
  );

  /// Moves between lines, instead of jumping.
  Offset? _shown;

  @override
  void initState() {
    super.initState();
    widget.controller.animationController = _progress;
    _progress.forward();
  }

  @override
  void dispose() {
    widget.controller.animationController = null;
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: widget.info,
    builder: (context, info, _) {
      const size = TextMagnifier.size;
      const gap = 22.0;
      final screen = MediaQuery.sizeOf(context);
      final line = info.currentLineBoundaries;
      // Stays within the text of the line, and on its center.
      final focus = Offset(
        line.width > 0
            ? info.globalGesturePosition.dx.clamp(line.left, line.right)
            : info.caretRect.center.dx,
        info.caretRect.center.dy,
      );
      final left = (focus.dx - size.width / 2).clamp(
        8.0,
        screen.width - size.width - 8,
      );
      final top = focus.dy - size.height - gap;
      _shown ??= Offset(left, top);

      return Stack(
        children: [
          CSpringBuilder(
            target: top,
            builder: (context, top, child) =>
                Positioned(left: left, top: top, child: child!),
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _progress,
                builder: (context, _) {
                  final t = Curves.easeOutCubic.transform(_progress.value);
                  return Transform(
                    alignment: Alignment.bottomCenter,
                    transform: Matrix4.translationValues(0, gap * (1 - t), 0)
                      ..scaleByDouble(.6 + .4 * t, .6 + .4 * t, 1, 1),
                    child: _lens(
                      context,
                      t,
                      Offset(
                        focus.dx - left - size.width / 2,
                        focus.dy - top - size.height / 2,
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      );
    },
  );

  Widget _lens(BuildContext context, double opacity, Offset focus) {
    final theme = CTheme.of(context);
    return RawMagnifier(
      size: TextMagnifier.size,
      magnificationScale: 1.25,
      focalPointOffset: focus,
      clipBehavior: Clip.hardEdge,
      decoration: MagnifierDecoration(
        opacity: opacity,
        shape: const CShape(24),
        shadows: theme.shadows.overlay,
      ),
    );
  }
}
