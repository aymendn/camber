import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CSeparator].
@immutable
class CSeparatorStyle extends CStyle<CSeparatorStyle> {
  /// Creates a partial style.
  const new({this.color, this.thickness, this.indent, this.text});

  /// The line.
  final CColor? color;

  /// How thick the line is.
  final double? thickness;

  /// The space at both ends.
  final double? indent;

  /// The font of the label.
  final TextStyle? text;

  @override
  CSeparatorStyle merge(CSeparatorStyle closer) => CSeparatorStyle(
    color: closer.color ?? color,
    thickness: closer.thickness ?? thickness,
    indent: closer.indent ?? indent,
    text: text?.merge(closer.text) ?? closer.text,
  );

  @override
  List<Object?> get props => [color, thickness, indent, text];
}

/// A hairline between content.
///
/// ```dart
/// const CSeparator()
/// const CSeparator(label: 'or')
/// ```
class CSeparator extends StatelessWidget {
  /// Creates a separator along [axis].
  const new({this.axis = Axis.horizontal, this.label, this.style, super.key})
    : assert(
        label == null || axis == Axis.horizontal,
        'Only a horizontal line can have a label.',
      );

  /// The direction of the line.
  final Axis axis;

  /// Shown in the middle of the line.
  final String? label;

  /// Changes the look of this separator only.
  final CSeparatorStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CSeparatorStyle(
        color: CColor.separator,
        thickness: 1,
        indent: 0,
        text: theme.text.sm,
      ),
      this.style,
    );
    final line = ColoredBox(color: style.color!.of(context));
    final indent = style.indent!;
    if (axis == Axis.vertical) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: indent),
        child: SizedBox(
          width: style.thickness,
          height: double.infinity,
          child: line,
        ),
      );
    }
    final label = this.label;
    final side = SizedBox(
      height: style.thickness,
      width: double.infinity,
      child: line,
    );
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: indent),
      child: label == null
          ? side
          : Row(
              spacing: 12,
              children: [
                Expanded(child: side),
                Text(
                  label,
                  style: style.text!.copyWith(color: theme.colors.muted),
                ),
                Expanded(child: side),
              ],
            ),
    );
  }
}
