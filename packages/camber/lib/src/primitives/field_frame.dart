// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

CTextFieldStyle resolveFieldStyle(
  BuildContext context,
  CTextFieldVariant variant,
  CTextFieldStyle? style,
) {
  final theme = CTheme.of(context);
  final colors = theme.colors;
  final primary = variant == CTextFieldVariant.primary;
  return theme.resolveStyle(
    CTextFieldStyle(
      background: primary ? colors.field : colors.fill,
      foreground: colors.foreground,
      placeholder: colors.muted,
      border: BorderSide.none,
      radius: theme.radii.field,
      height: 48,
      padding: 14,
      textStyle: theme.typography.base,
      shadows: primary ? theme.shadows.field : const [],
    ),
    when: [variant],
    style: style,
  );
}

/// The label, description and error around anything that can be filled in.
class FieldFrame extends StatelessWidget {
  const new({
    required this.child,
    required this.enabled,
    this.label,
    this.description,
    this.error,
    this.counter,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final String? label;
  final String? description;
  final String? error;

  /// Shown below, at the end.
  final Widget? counter;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;
    final danger = colors.tone(CColor.danger);
    final label = this.label;
    final error = this.error;
    final below = error ?? description;
    final counter = this.counter;

    return Opacity(
      opacity: enabled ? 1 : theme.disabledOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (label != null)
            // The field itself carries the label for screen readers.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  style: type.base.medium.copyWith(
                    color: error == null
                        ? colors.foreground
                        : danger.softForeground,
                  ),
                ),
              ),
            ),
          child,
          if (below != null || counter != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  Expanded(
                    child: below == null
                        ? const SizedBox()
                        : Semantics(
                            liveRegion: error != null,
                            child: Text(
                              below,
                              style: type.sm.copyWith(
                                color: error == null
                                    ? colors.muted
                                    : danger.softForeground,
                              ),
                            ),
                          ),
                  ),
                  if (counter != null)
                    DefaultTextStyle(
                      style: type.sm.copyWith(
                        color: colors.muted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                      child: counter,
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// The ring around a field while it is being filled in.
class FieldRing extends StatelessWidget {
  const new({
    required this.visible,
    required this.radius,
    required this.child,
    this.color,
    super.key,
  });

  final bool visible;
  final double radius;
  final Color? color;
  final Widget child;

  @override
  Widget build(BuildContext context) => SpringBuilder(
    target: visible ? 1 : 0,
    builder: (context, value, child) => FocusRing(
      visible: value,
      radius: radius,
      gap: -1,
      color: color,
      child: child!,
    ),
    child: child,
  );
}
