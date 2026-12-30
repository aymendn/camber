import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// A hairline between content.
class CSeparator extends StatelessWidget {
  /// Creates a separator along [axis].
  const new({this.axis = Axis.horizontal, this.color, super.key});

  /// The direction of the line.
  final Axis axis;

  /// Overrides the theme's separator color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final line = ColoredBox(
      color: color ?? CTheme.of(context).colors.separator,
    );
    return axis == Axis.horizontal
        ? SizedBox(height: 1, width: double.infinity, child: line)
        : SizedBox(width: 1, height: double.infinity, child: line);
  }
}
