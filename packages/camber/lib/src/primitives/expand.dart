// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:flutter/widgets.dart';

/// Unfolds its child downwards, and folds it up again.
///
/// The child stays alive while folded, but can't be reached.
class Expand extends StatelessWidget {
  const new({required this.open, required this.child, super.key});

  final bool open;
  final Widget child;

  @override
  Widget build(BuildContext context) => CSpringBuilder(
    target: open ? 1 : 0,
    spring: CSpring.move,
    builder: (context, value, child) {
      final amount = value.clamp(0.0, 1.0);
      return ClipRect(
        child: Align(
          alignment: Alignment.topCenter,
          heightFactor: amount,
          child: TickerMode(
            enabled: open || amount > 0,
            child: Opacity(
              opacity: Curves.easeIn.transform(amount),
              child: child,
            ),
          ),
        ),
      );
    },
    child: IgnorePointer(
      ignoring: !open,
      child: ExcludeSemantics(
        excluding: !open,
        child: ExcludeFocus(excluding: !open, child: child),
      ),
    ),
  );
}
