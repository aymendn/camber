import 'dart:async';

import 'package:camber/src/components/popover.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CHoverCard].
@immutable
class CHoverCardStyle extends CStyle<CHoverCardStyle> {
  /// Creates a partial style.
  const new({this.panel, this.maxWidth, this.maxHeight, this.gap});

  /// The preview itself.
  final CPartStyle? panel;

  /// The preview is never wider.
  final double? maxWidth;

  /// Higher previews scroll.
  final double? maxHeight;

  /// The space between the preview and its trigger.
  final double? gap;

  @override
  CHoverCardStyle merge(CHoverCardStyle closer) => CHoverCardStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    maxWidth: closer.maxWidth ?? maxWidth,
    maxHeight: closer.maxHeight ?? maxHeight,
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [panel, maxWidth, maxHeight, gap];
}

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
    this.gap,
    this.enabled = true,
    this.controller,
    this.onOpenChanged,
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

  /// The space between the child and the card. Wins over the style.
  final double? gap;

  /// Whether the card can open.
  final bool enabled;

  /// Opens and closes the card from your code.
  final CPopupController? controller;

  /// Called when the card opens or starts to close.
  final ValueChanged<bool>? onOpenChanged;

  /// Changes the look of this preview only.
  final CHoverCardStyle? style;

  @override
  State<CHoverCard> createState() => _HoverCardState();
}

/// Why a card is open.
enum _Reason { overChild, overCard, focusInChild, focusInCard }

class _HoverCardState extends State<CHoverCard> {
  CPopupController? _own;
  CPopupController get _popup =>
      widget.controller ?? (_own ??= CPopupController());
  Timer? _timer;

  /// What is over or has the focus: the child, the card, or both on the way
  /// from one to the other.
  final Set<_Reason> _reasons = {};

  void _update() {
    _timer?.cancel();
    final show = _reasons.isNotEmpty;
    if (show == _popup.isOpen || show && !widget.enabled) return;
    _timer = Timer(show ? widget.openDelay : widget.closeDelay, () {
      if (mounted) show ? _popup.open() : _popup.close();
    });
  }

  void _set(_Reason reason, {required bool on}) {
    if (on ? _reasons.add(reason) : _reasons.remove(reason)) _update();
  }

  @override
  void didUpdateWidget(CHoverCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.enabled || !oldWidget.enabled) return;
    _timer?.cancel();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && !widget.enabled) _popup.close();
    });
  }

  Widget _region(Widget child, {required bool card}) => MouseRegion(
    onEnter: (_) => _set(card ? .overCard : .overChild, on: true),
    onExit: (_) => _set(card ? .overCard : .overChild, on: false),
    child: Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onFocusChange: (value) =>
          _set(card ? .focusInCard : .focusInChild, on: value),
      child: child,
    ),
  );
  @override
  void dispose() {
    _timer?.cancel();
    _own?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CHoverCardStyle(
        panel: .new(
          background: .overlay,
          foreground: .foreground,
          shadow: .overlay,
          radius: .lg,
          padding: const .symmetric(horizontal: 16, vertical: 14),
          text: theme.text.base,
        ),
        maxWidth: 320,
        maxHeight: 480,
        gap: 8,
      ),
      widget.style,
    );
    return CPopover(
      controller: _popup,
      takesFocus: false,
      consumeOutsideTaps: false,
      onOpen: () => widget.onOpenChanged?.call(true),
      onClose: () {
        // It is gone before a pointer or the focus could leave it.
        _reasons
          ..remove(_Reason.overCard)
          ..remove(_Reason.focusInCard);
        widget.onOpenChanged?.call(false);
      },
      gap: widget.gap ?? style.gap!,
      style: CPopoverStyle(
        panel: style.panel,
        maxWidth: style.maxWidth,
        maxHeight: style.maxHeight,
      ),
      side: widget.side,
      align: widget.align,
      builder: (context, popup) => _region(
        card: false,
        GestureDetector(
          onLongPress: widget.enabled ? popup.open : null,
          child: widget.child,
        ),
      ),
      content: (context) => _region(card: true, widget.content(context)),
    );
  }
}
