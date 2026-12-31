import 'dart:async';

import 'package:camber/src/components/popover.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:flutter/widgets.dart';

/// A preview kept open while the pointer crosses into its content.
class CHoverCard extends StatefulWidget {
  /// Opens on hover, keyboard focus or long press.
  const new({
    required this.child,
    required this.content,
    this.openDelay = const Duration(milliseconds: 350),
    this.closeDelay = const Duration(milliseconds: 200),
    this.side = CSide.bottom,
    this.align = CAlign.center,
    this.style,
    super.key,
  });

  /// The preview trigger.
  final Widget child;

  /// Builds the preview.
  final WidgetBuilder content;

  /// Wait before showing the preview.
  final Duration openDelay;

  /// Grace period to cross the gap.
  final Duration closeDelay;

  /// Preferred side of the trigger.
  final CSide side;

  /// Alignment along the trigger.
  final CAlign align;

  /// Appearance of the popover.
  final CPopoverStyle? style;

  @override
  State<CHoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<CHoverCard> {
  final _popup = CPopupController();
  Timer? _timer;
  bool _hover = false;
  bool _focus = false;
  void _update() {
    _timer?.cancel();
    final show = _hover || _focus;
    _timer = Timer(
      show ? widget.openDelay : widget.closeDelay,
      () => show ? _popup.open() : _popup.close(),
    );
  }

  Widget _region(Widget child) => MouseRegion(
    onEnter: (_) {
      _hover = true;
      _update();
    },
    onExit: (_) {
      _hover = false;
      _update();
    },
    child: child,
  );
  @override
  void dispose() {
    _timer?.cancel();
    _popup.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CPopover(
    controller: _popup,
    takesFocus: false,
    style: widget.style,
    side: widget.side,
    align: widget.align,
    builder: (context, popup) => _region(
      Focus(
        onFocusChange: (value) {
          _focus = value;
          _update();
        },
        child: GestureDetector(onLongPress: popup.open, child: widget.child),
      ),
    ),
    content: (context) => _region(widget.content(context)),
  );
}
