// Internal, not exported.

import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Whether the platform is driven by touch, and needs selection handles.
bool get isTouchPlatform => switch (defaultTargetPlatform) {
  TargetPlatform.android ||
  TargetPlatform.iOS ||
  TargetPlatform.fuchsia => true,
  _ => false,
};

/// Round selection handles in the accent color.
class CamberSelectionControls extends TextSelectionControls
    with TextSelectionHandleControls {
  static const double _dot = 12;

  @override
  Size getHandleSize(double textLineHeight) =>
      Size(_dot, textLineHeight + _dot);

  @override
  Offset getHandleAnchor(TextSelectionHandleType type, double textLineHeight) =>
      switch (type) {
        // The left handle has its dot on top, the others below.
        TextSelectionHandleType.left => const Offset(_dot / 2, _dot),
        _ => const Offset(_dot / 2, 0),
      };

  @override
  Widget buildHandle(
    BuildContext context,
    TextSelectionHandleType type,
    double textLineHeight, [
    VoidCallback? onTap,
  ]) => GestureDetector(
    onTap: onTap,
    behavior: HitTestBehavior.translucent,
    child: CustomPaint(
      size: getHandleSize(textLineHeight),
      painter: _HandlePainter(CTheme.of(context).colors.accent, type),
    ),
  );
}

class _HandlePainter extends CustomPainter {
  const new(this.color, this.type);

  final Color color;
  final TextSelectionHandleType type;

  @override
  void paint(Canvas canvas, Size size) {
    const dot = CamberSelectionControls._dot;
    final paint = Paint()..color = color;
    final top = type == TextSelectionHandleType.left;
    canvas.drawCircle(
      Offset(dot / 2, top ? dot / 2 : size.height - dot / 2),
      dot / 2,
      paint,
    );
    if (type == TextSelectionHandleType.collapsed) return;
    canvas.drawRect(
      Rect.fromLTWH(dot / 2 - 1, top ? dot - 1 : 0, 2, size.height - dot + 1),
      paint,
    );
  }

  @override
  bool shouldRepaint(_HandlePainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.type != type;
}

/// The cut, copy and paste menu. Uses the system's own one where possible.
Widget buildContextMenu(BuildContext context, EditableTextState state) {
  if (SystemContextMenu.isSupportedByField(state)) {
    return SystemContextMenu.editableText(editableTextState: state);
  }
  final items = state.contextMenuButtonItems;
  if (items.isEmpty) return const SizedBox.shrink();
  final anchors = state.contextMenuAnchors;
  final touch = isTouchPlatform;
  final top = MediaQuery.paddingOf(context).top + 8;
  final menu = _ContextMenu(items: items, vertical: !touch);
  final offset = Offset(8, top);

  return Padding(
    padding: EdgeInsets.fromLTRB(8, top, 8, 8),
    child: CustomSingleChildLayout(
      delegate: touch
          ? TextSelectionToolbarLayoutDelegate(
              anchorAbove: anchors.primaryAnchor - offset - const Offset(0, 8),
              anchorBelow:
                  (anchors.secondaryAnchor ?? anchors.primaryAnchor) -
                  offset +
                  const Offset(0, 20),
            )
          : DesktopTextSelectionToolbarLayoutDelegate(
              anchor: anchors.primaryAnchor - offset,
            ),
      child: menu,
    ),
  );
}

class _ContextMenu extends StatelessWidget {
  const new({required this.items, required this.vertical});

  final List<ContextMenuButtonItem> items;
  final bool vertical;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final radius = theme.radii.lg;
    final text = theme.typography.sm.medium.copyWith(color: colors.foreground);
    final buttons = [
      for (final item in items)
        CPressable(
          onPressed: item.onPressed,
          pressedScale: 1,
          builder: (context, state) => DecoratedBox(
            decoration: boxShape(
              radius: (radius - 4).clamp(0, double.infinity),
              color: CStateColors.resolve(
                colors.neutral.withValues(alpha: 0),
                state.states,
                highlight: (_) => colors.neutral,
              ).at(hover: state.hover, press: state.press),
            ),
            child: Padding(
              padding: vertical
                  ? const EdgeInsets.symmetric(horizontal: 12, vertical: 6)
                  : const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Text(_label(context, item), style: text, maxLines: 1),
            ),
          ),
        ),
    ];
    return DecoratedBox(
      decoration: boxShape(
        radius: radius,
        color: colors.overlay,
        shadows: theme.shadows.overlay,
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: vertical
            ? IntrinsicWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: buttons,
                ),
              )
            : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(mainAxisSize: MainAxisSize.min, children: buttons),
              ),
      ),
    );
  }

  String _label(BuildContext context, ContextMenuButtonItem item) {
    final label = item.label;
    if (label != null) return label;
    final strings = WidgetsLocalizations.of(context);
    return switch (item.type) {
      ContextMenuButtonType.cut => strings.cutButtonLabel,
      ContextMenuButtonType.copy => strings.copyButtonLabel,
      ContextMenuButtonType.paste => strings.pasteButtonLabel,
      ContextMenuButtonType.selectAll => strings.selectAllButtonLabel,
      ContextMenuButtonType.lookUp => strings.lookUpButtonLabel,
      ContextMenuButtonType.searchWeb => strings.searchWebButtonLabel,
      ContextMenuButtonType.share => strings.shareButtonLabel,
      _ => item.type.name,
    };
  }
}
