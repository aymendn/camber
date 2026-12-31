// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:flutter/widgets.dart';

/// Where a [FieldAction] goes that lies on top of a field, in front of the
/// 18 pixels wide icon at its end.
EdgeInsets beforeEndIcon(BuildContext context, EdgeInsetsGeometry padding) {
  final direction = Directionality.of(context);
  final sides = padding.resolve(direction);
  final rtl = direction == TextDirection.rtl;
  final end = (rtl ? sides.left : sides.right) + 18 + 10 - 4;
  return EdgeInsetsDirectional.only(end: end).resolve(direction);
}

/// A small button inside of a field, such as the one that clears it.
///
/// It is easy to hit, but takes no more room than its icon.
class FieldAction extends StatelessWidget {
  const new({
    required this.glyph,
    required this.label,
    required this.onPressed,
    super.key,
  });

  final Glyph glyph;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => CPressable(
    onPressed: onPressed,
    semanticLabel: label,
    builder: (context, state) => SizedBox(
      width: 28,
      height: 40,
      child: Center(
        child: CSurface(
          state: state,
          style: const .new(
            foreground: CColor.muted,
            radius: .full,
            size: Size.square(28),
          ),
          child: GlyphIcon(glyph, size: 18),
        ),
      ),
    ),
  );
}
