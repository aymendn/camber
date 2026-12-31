import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CPopover].
@immutable
class CPopoverStyle extends CStyle<CPopoverStyle> {
  /// Creates a partial style.
  const new({this.panel, this.maxWidth, this.maxHeight});

  /// The box around the content.
  final CPartStyle? panel;

  /// The largest width.
  final double? maxWidth;

  /// The largest height. The content scrolls when it doesn't fit.
  final double? maxHeight;

  @override
  CPopoverStyle merge(CPopoverStyle closer) => CPopoverStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    maxWidth: closer.maxWidth ?? maxWidth,
    maxHeight: closer.maxHeight ?? maxHeight,
  );

  @override
  List<Object?> get props => [panel, maxWidth, maxHeight];
}

/// Any content in a small panel that opens next to a button.
///
/// ```dart
/// CPopover(
///   content: (context) => const Text('Only you can see this.'),
///   builder: (context, popover) =>
///       CButton('Why?', onPressed: popover.toggle),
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
    this.side = CSide.bottom,
    this.align = CAlign.center,
    this.gap = 8,
    this.takesFocus = true,
    this.consumeOutsideTaps = true,
    this.childScrolls = false,
    this.onOpen,
    this.onClose,
    this.style,
    super.key,
  });

  /// Builds what opens the popover, usually a button that calls
  /// [CPopupController.toggle].
  final CPopupBuilder builder;

  /// Builds what is inside.
  final WidgetBuilder content;

  /// Opens and closes the popover from elsewhere.
  final CPopupController? controller;

  /// Which side to open on, if there is room.
  final CSide side;

  /// How the popover lines up with the button.
  final CAlign align;

  /// The space between the button and the popover.
  final double gap;

  /// Move keyboard focus into the panel when opened.
  final bool takesFocus;

  /// Whether a tap elsewhere only closes the panel. Otherwise it also reaches
  /// what is there.
  final bool consumeOutsideTaps;

  /// Whether the content scrolls by itself, like a list. It then has no padding
  /// around it.
  final bool childScrolls;

  /// Called when it opens.
  final VoidCallback? onOpen;

  /// Called when it starts to close.
  final VoidCallback? onClose;

  /// Changes the look of this popover only.
  final CPopoverStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CPopoverStyle(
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
      ),
      this.style,
    );
    final panel = style.panel!;
    return CPopup(
      controller: controller,
      side: side,
      align: align,
      gap: gap,
      takesFocus: takesFocus,
      consumeOutsideTaps: consumeOutsideTaps,
      onOpen: onOpen,
      onClose: onClose,
      maxWidth: style.maxWidth!,
      maxHeight: style.maxHeight!,
      builder: builder,
      content: (context) => CSurface(
        style: withoutPadding(panel),
        clip: true,
        child: IconTheme.merge(
          data: const IconThemeData(size: 20),
          child: childScrolls
              ? Builder(builder: content)
              : SingleChildScrollView(
                  primary: false,
                  padding: panel.padding,
                  child: Builder(builder: content),
                ),
        ),
      ),
    );
  }
}
