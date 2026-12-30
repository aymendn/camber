import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTooltip].
@immutable
class CTooltipStyle extends CStyle<CTooltipStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.radius,
    this.padding,
    this.maxWidth,
    this.textStyle,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The text.
  final Color? foreground;

  /// The corner radius.
  final double? radius;

  /// The space around the text.
  final EdgeInsetsGeometry? padding;

  /// The width at which text wraps.
  final double? maxWidth;

  /// The text. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CTooltipStyle merge(CTooltipStyle? other) => other == null
      ? this
      : CTooltipStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          maxWidth: other.maxWidth ?? maxWidth,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    radius,
    padding,
    maxWidth,
    textStyle,
    ...?shadows,
  ];
}

/// Explains what something does, on hover, keyboard focus or long press.
///
/// ```dart
/// CTooltip(
///   message: 'Archive',
///   excludeFromSemantics: true, // The button says the same.
///   child: CButton.icon(
///     semanticLabel: 'Archive',
///     icon: const Icon(...),
///     onPressed: archive,
///   ),
/// );
/// ```
class CTooltip extends StatefulWidget {
  /// Creates a tooltip.
  const new({
    required this.message,
    required this.child,
    this.side = CPopupSide.top,
    this.delay = const Duration(milliseconds: 500),
    this.excludeFromSemantics = false,
    this.style,
    super.key,
  });

  /// The explanation. A few words are enough.
  final String message;

  /// What it is about.
  final Widget child;

  /// Which side to show it on, if there is room.
  final CPopupSide side;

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

  void _focusChanged(bool focused) {
    if (focused &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional) {
      _tooltip.currentState?.ensureTooltipVisible();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.resolveStyle(
      CTooltipStyle(
        background: theme.colors.overlay,
        foreground: theme.colors.foreground,
        radius: theme.radii.lg,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        maxWidth: 280,
        textStyle: theme.typography.xs.medium,
        shadows: theme.shadows.overlay,
      ),
      style: widget.style,
    );
    final direction = Directionality.of(context);
    final padding = MediaQuery.maybePaddingOf(context) ?? EdgeInsets.zero;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    final tooltip = RawTooltip(
      key: _tooltip,
      semanticsTooltip: widget.excludeFromSemantics ? null : widget.message,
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
        align: CPopupAlign.center,
        gap: 6,
        direction: direction,
      ).offset,
      tooltipBuilder: (context, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          scale: Tween<double>(begin: .92, end: 1).animate(animation),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: style.maxWidth!),
            child: DecoratedBox(
              decoration: boxShape(
                radius: style.radius!,
                color: style.background,
                shadows: style.shadows,
              ),
              child: Padding(
                padding: style.padding!,
                child: Text(
                  widget.message,
                  style: style.textStyle!.copyWith(color: style.foreground),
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
        child: widget.child,
      ),
    );
    // One thing to screen readers, instead of the message and then the child.
    return widget.excludeFromSemantics
        ? tooltip
        : MergeSemantics(child: tooltip);
  }
}
