import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CPopover].
@immutable
class CPopoverStyle extends CStyle<CPopoverStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.radius,
    this.padding,
    this.maxWidth,
    this.maxHeight,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// Text and icons.
  final Color? foreground;

  /// The corner radius.
  final double? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The largest width.
  final double? maxWidth;

  /// The largest height. The content scrolls when it doesn't fit.
  final double? maxHeight;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CPopoverStyle merge(CPopoverStyle? other) => other == null
      ? this
      : CPopoverStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          maxWidth: other.maxWidth ?? maxWidth,
          maxHeight: other.maxHeight ?? maxHeight,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    radius,
    padding,
    maxWidth,
    maxHeight,
    ...?shadows,
  ];
}

/// Any content in a small panel that opens next to a button.
///
/// ```dart
/// CPopover(
///   content: (context) => const Text('Only you can see this.'),
///   builder: (context, popover) =>
///       CButton(onPressed: popover.toggle, child: const Text('Why?')),
/// );
/// ```
///
/// Close it from inside with `CPopupController.of(context).close()`.
class CPopover extends StatelessWidget {
  /// Creates a popover.
  const new({
    required this.builder,
    required this.content,
    this.controller,
    this.side = CPopupSide.bottom,
    this.align = CPopupAlign.center,
    this.gap = 8,
    this.style,
    super.key,
  });

  /// Builds what opens the popover, usually a button that calls
  /// [CPopupController.toggle].
  final Widget Function(BuildContext context, CPopupController popover) builder;

  /// Builds what is inside.
  final WidgetBuilder content;

  /// Opens and closes the popover from elsewhere.
  final CPopupController? controller;

  /// Which side to open on, if there is room.
  final CPopupSide side;

  /// How the popover lines up with the button.
  final CPopupAlign align;

  /// The space between the button and the popover.
  final double gap;

  /// Changes the look of this popover only.
  final CPopoverStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.resolveStyle(
      CPopoverStyle(
        background: theme.colors.overlay,
        foreground: theme.colors.foreground,
        radius: theme.radii.xl,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        maxWidth: 320,
        maxHeight: 480,
        shadows: theme.shadows.overlay,
      ),
      style: this.style,
    );
    final radius = style.radius! < 0 ? 0.0 : style.radius!;
    return Popup(
      controller: controller,
      side: side,
      align: align,
      gap: gap,
      maxWidth: style.maxWidth!,
      maxHeight: style.maxHeight!,
      builder: builder,
      panel: (context) => DecoratedBox(
        decoration: boxShape(
          radius: radius,
          color: style.background,
          shadows: style.shadows,
        ),
        child: ClipRSuperellipse(
          borderRadius: BorderRadius.circular(radius),
          child: DefaultTextStyle(
            style: theme.typography.base.copyWith(color: style.foreground),
            child: IconTheme.merge(
              data: IconThemeData(color: style.foreground, size: 20),
              child: SingleChildScrollView(
                padding: style.padding,
                child: Builder(builder: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
