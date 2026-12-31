// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/field_message.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/title_row.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// Lays out a control with an optional label, and gives it a comfortable touch
/// area of at least 44 pixels.
class ControlRow extends StatelessWidget {
  const new({
    required this.control,
    this.leading,
    this.label,
    this.description,
    this.child,
    this.labelStyle,
    this.controlLast = false,
    super.key,
  });

  final Widget control;

  /// An icon or avatar before the label.
  final Widget? leading;
  final String? label;
  final String? description;

  /// Replaces the label.
  final Widget? child;
  final TextStyle? labelStyle;

  /// Whether the control sits at the end of the row, away from its label.
  final bool controlLast;

  @override
  Widget build(BuildContext context) {
    final leading = this.leading;
    final label = this.label;
    final description = this.description;
    if (label == null &&
        description == null &&
        child == null &&
        leading == null) {
      return ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
        child: Center(widthFactor: 1, heightFactor: 1, child: control),
      );
    }
    final theme = CTheme.of(context);
    final text =
        child ??
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null)
              Text(label, style: labelStyle ?? theme.text.base.medium),
            if (description != null)
              Text(
                description,
                style: theme.text.sm.copyWith(color: theme.colors.muted),
              ),
          ],
        );
    final content = leading == null
        ? text
        : Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 10,
            children: [
              IconTheme.merge(
                data: const IconThemeData(size: 20),
                child: leading,
              ),
              Flexible(child: text),
            ],
          );
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: controlLast
            ? TitleRow(title: content, end: control)
            : Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: description == null
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  control,
                  Flexible(child: content),
                ],
              ),
      ),
    );
  }
}

/// The box of a checkbox or radio button on its way from [normal] to [wrong],
/// for as long as [t] moves from 0 to 1.
CPartStyle blendBoxes(
  CPartStyle normal,
  CPartStyle wrong,
  double t,
  CThemeValues theme,
) {
  if (t <= 0) return normal;
  if (t >= 1) return wrong;
  CLook look(double selected) {
    final state = CPressState(selected: selected);
    return CLook.lerp(
      CLook.resolve(normal, theme, state),
      CLook.resolve(wrong, theme, state),
      t,
    );
  }

  CBorder line(BorderSide side) => side == BorderSide.none
      ? CBorder.none
      : CBorder(.from(side.color), width: side.width);
  final off = look(0);
  final on = look(1);
  return CPartStyle.merge(
    normal,
    CPartStyle(
      background: .from(off.background),
      border: line(off.border),
      selected: CStateStyle(
        background: .from(on.background),
        foreground: .from(on.foreground),
        border: line(on.border),
      ),
    ),
  )!;
}

/// What is wrong with a control, below it.
class ErrorBelow extends StatelessWidget {
  const new({
    required this.error,
    required this.child,
    this.stretch = false,
    super.key,
  });

  final String? error;
  final Widget child;

  /// Whether the child takes the whole width.
  final bool stretch;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: stretch
        ? CrossAxisAlignment.stretch
        : CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      child,
      SpringHeight(child: FieldMessage(text: error, isError: true)),
    ],
  );
}
