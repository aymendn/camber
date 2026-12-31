// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Lays out a control with an optional label, and gives it a comfortable touch
/// area of at least 44 pixels.
class ControlRow extends StatelessWidget {
  const new({
    required this.control,
    this.label,
    this.description,
    this.child,
    this.labelStyle,
    this.controlLast = false,
    super.key,
  });

  final Widget control;
  final String? label;
  final String? description;

  /// Replaces the label.
  final Widget? child;
  final TextStyle? labelStyle;

  /// Whether the control sits at the end of the row, away from its label.
  final bool controlLast;

  @override
  Widget build(BuildContext context) {
    final label = this.label;
    final description = this.description;
    if (label == null && description == null && child == null) {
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
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          mainAxisSize: controlLast ? MainAxisSize.max : MainAxisSize.min,
          crossAxisAlignment: description == null || controlLast
              ? CrossAxisAlignment.center
              : CrossAxisAlignment.start,
          spacing: 12,
          children: controlLast
              ? [Expanded(child: text), control]
              : [control, Flexible(child: text)],
        ),
      ),
    );
  }
}

/// What is wrong with a control, below it.
class ErrorBelow extends StatelessWidget {
  const new({required this.error, required this.child, super.key});

  final String? error;
  final Widget child;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      child,
      if (error case final error?)
        Semantics(
          liveRegion: true,
          child: Text(
            error,
            style: context.text.sm.copyWith(
              color: context.colors.tone(CColor.danger).softForeground,
            ),
          ),
        ),
    ],
  );
}
