import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTooltip].
@immutable
class CTooltipStyle extends CStyle<CTooltipStyle> {
  /// Creates a partial style.
  const new({this.panel, this.maxWidth});

  /// The box around the text.
  final CPartStyle? panel;

  /// The width at which text wraps.
  final double? maxWidth;

  @override
  CTooltipStyle merge(CTooltipStyle closer) => CTooltipStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    maxWidth: closer.maxWidth ?? maxWidth,
  );

  @override
  List<Object?> get props => [panel, maxWidth];
}

/// Explains what something does, on hover, keyboard focus or long press.
///
/// ```dart
/// CTooltip(
///   'Archive',
///   excludeFromSemantics: true, // The button says the same.
///   child: CButton.icon(archiveIcon, label: 'Archive', onPressed: archive),
/// );
/// ```
class CTooltip extends StatefulWidget {
  /// Creates a tooltip.
  const new(
    this.message, {
    required this.child,
    this.shortcut,
    this.enabled = true,
    this.side = CSide.top,
    this.delay = const Duration(milliseconds: 500),
    this.excludeFromSemantics = false,
    this.style,
    super.key,
  }) : span = null;

  /// Creates a tooltip with styled text.
  const new rich(
    InlineSpan this.span, {
    required this.child,
    this.shortcut,
    this.enabled = true,
    this.side = CSide.top,
    this.delay = const Duration(milliseconds: 500),
    this.excludeFromSemantics = false,
    this.style,
    super.key,
  }) : message = '';

  /// The explanation. A few words are enough.
  final String message;

  /// The styled text of [CTooltip.rich].
  final InlineSpan? span;

  /// The keys that do the same, like `⌘K`. Shown after the text.
  final String? shortcut;

  /// Whether the tooltip can appear.
  final bool enabled;

  /// What it is about.
  final Widget child;

  /// Which side to show it on, if there is room.
  final CSide side;

  /// How long the pointer has to rest on [child]. Moving on to another tooltip
  /// shows that one right away.
  final Duration delay;

  /// Whether to hide [message] from screen readers, for when it only repeats
  /// the label of [child].
  final bool excludeFromSemantics;

  /// Changes the look of this tooltip only.
  final CTooltipStyle? style;

  @override
  State<CTooltip> createState() => _CTooltipState();
}

class _CTooltipState extends State<CTooltip> {
  final GlobalKey<RawTooltipState> _tooltip = GlobalKey();

  /// Keeps the state of the child when the tooltip is turned on or off.
  final GlobalKey _child = GlobalKey();

  /// The tooltip that the focus has opened.
  static _CTooltipState? _byFocus;

  void _focusChanged(bool focused) {
    if (!focused) {
      if (_byFocus != this) return;
      _byFocus = null;
      RawTooltip.dismissAllToolTips();
    } else if (FocusManager.instance.highlightMode ==
        FocusHighlightMode.traditional) {
      // The focus may get here before it leaves the last one.
      RawTooltip.dismissAllToolTips();
      _byFocus = this;
      _tooltip.currentState?.ensureTooltipVisible();
    }
  }

  @override
  void dispose() {
    if (_byFocus == this) _byFocus = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = KeyedSubtree(key: _child, child: widget.child);
    final span = widget.span ?? TextSpan(text: widget.message);
    final message = span.toPlainText(includePlaceholders: false).trim();
    if (!widget.enabled || message.isEmpty) return child;
    final shortcut = widget.shortcut;
    final theme = CTheme.of(context);
    final style = theme.style(
      CTooltipStyle(
        panel: .new(
          background: .overlay,
          foreground: .foreground,
          // Shows the edge where the shadow doesn't.
          border: const .new(.border),
          shadow: .overlay,
          radius: const .scaled(.5),
          padding: const .symmetric(horizontal: 10, vertical: 6),
          text: theme.text.xs.medium,
        ),
        maxWidth: 280,
      ),
      widget.style,
    );
    final direction = Directionality.of(context);
    final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final still =
        stillOf(context) || CSpring.press.resolve(motionOf(context)).ms == 0;

    final tooltip = RawTooltip(
      key: _tooltip,
      semanticsTooltip: widget.excludeFromSemantics ? null : message,
      hoverDelay: widget.delay,
      ignorePointer: true,
      animationStyle: still
          ? AnimationStyle.noAnimation
          : const AnimationStyle(
              duration: Duration(milliseconds: 150),
              reverseDuration: Duration(milliseconds: 100),
              curve: Curves.easeOutCubic,
            ),
      positionDelegate: (info) => placePopup(
        anchor: Rect.fromCenter(
          center: info.target,
          width: info.targetSize.width,
          height: info.targetSize.height,
        ),
        panel: info.tooltipSize,
        area: (padding + const EdgeInsets.all(8)).deflateRect(
          Offset.zero & info.overlaySize,
        ),
        side: widget.side,
        align: CAlign.center,
        gap: 6,
        direction: direction,
      ).offset,
      tooltipBuilder: (context, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: .92, end: 1).animate(animation),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: style.maxWidth!),
            child: _Escape(
              child: CSurface(
                style: style.panel!,
                child: Text.rich(
                  TextSpan(
                    children: [
                      span,
                      if (shortcut != null)
                        TextSpan(
                          text: '  $shortcut',
                          style: TextStyle(color: theme.colors.muted),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
      child: Focus(
        canRequestFocus: false,
        skipTraversal: true,
        onFocusChange: _focusChanged,
        child: child,
      ),
    );
    // One thing to screen readers, instead of the message and then the child.
    return widget.excludeFromSemantics
        ? tooltip
        : MergeSemantics(child: tooltip);
  }
}

/// Closes the tooltip with Escape, wherever the focus is.
class _Escape extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Escape> createState() => _EscapeState();
}

class _EscapeState extends State<_Escape> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_key);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_key);
    super.dispose();
  }

  bool _key(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape) {
      RawTooltip.dismissAllToolTips();
    }
    return false;
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
