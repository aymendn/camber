import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const _channel = MethodChannel('camber_desktop/window');

/// Appearance of the native macOS title bar.
@immutable
class CTitleBar {
  /// Extends Flutter content behind the native window buttons.
  const new integrated({
    this.trafficLightOffset = const Offset(16, 17),
    this.visible = true,
  });

  /// Top-left inset of the close button, in logical pixels.
  final Offset trafficLightOffset;

  /// Whether to show all three native buttons.
  final bool visible;
}

/// Controls the host window. Mount once per window. Inert outside macOS.
class CWindow extends StatefulWidget {
  /// Wraps the application content.
  const new({required this.child, this.titleBar, super.key});

  /// Pass null to restore the original window chrome.
  final CTitleBar? titleBar;

  /// Application content, responsible for leaving space for the buttons.
  final Widget child;

  /// Whether this platform supports native title bar customization.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.macOS;

  @override
  State<CWindow> createState() => _WindowState();
}

class _WindowState extends State<CWindow> {
  bool _active = false;

  @override
  void initState() {
    super.initState();
    _apply();
  }

  @override
  void didUpdateWidget(CWindow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.titleBar?.trafficLightOffset !=
            widget.titleBar?.trafficLightOffset ||
        oldWidget.titleBar?.visible != widget.titleBar?.visible) {
      _apply();
    }
  }

  void _apply() {
    if (!CWindow.supported) return;
    final bar = widget.titleBar;
    if (bar == null) {
      _restore();
      return;
    }
    _active = true;
    unawaited(
      _channel.invokeMethod<void>('integrate', {
        'x': bar.trafficLightOffset.dx,
        'y': bar.trafficLightOffset.dy,
        'visible': bar.visible,
      }),
    );
  }

  void _restore() {
    if (_active) unawaited(_channel.invokeMethod<void>('restore'));
    _active = false;
  }

  @override
  void dispose() {
    _restore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// A draggable area for empty toolbar space. Keep buttons outside this region.
class CWindowDragRegion extends StatelessWidget {
  /// Wraps a non-interactive part of the toolbar.
  const new({required this.child, super.key});

  /// Contents of the drag region.
  final Widget child;

  @override
  Widget build(BuildContext context) => CWindow.supported
      ? Listener(
          behavior: HitTestBehavior.opaque,
          onPointerDown: (event) {
            if (event.buttons == 1) {
              unawaited(_channel.invokeMethod<void>('drag'));
            }
          },
          child: child,
        )
      : child;
}
