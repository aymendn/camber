import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CBadge].
@immutable
class CBadgeStyle extends CStyle<CBadgeStyle> {
  /// Creates a partial style.
  const new({this.background, this.foreground, this.ring, this.ringWidth});

  /// The dot or count background.
  final Color? background;

  /// The count text.
  final Color? foreground;

  /// Matches the surface behind the child.
  final Color? ring;

  /// The width of the ring.
  final double? ringWidth;

  @override
  CBadgeStyle merge(CBadgeStyle? other) => other == null
      ? this
      : CBadgeStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          ring: other.ring ?? ring,
          ringWidth: other.ringWidth ?? ringWidth,
        );

  @override
  List<Object?> get props => [background, foreground, ring, ringWidth];
}

/// Adds a count or dot to a corner without changing the child's size.
///
/// ```dart
/// CBadge(count: unread, semanticLabel: '$unread unread', child: inbox)
/// ```
class CBadge extends StatefulWidget {
  /// Creates a badge. Omit [count] for a dot.
  const new({
    required this.child,
    this.count,
    this.maxCount = 99,
    this.visible = true,
    this.color = CColor.danger,
    this.alignment = AlignmentDirectional.topEnd,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(maxCount > 0, 'maxCount must be positive.');

  /// The widget behind the badge.
  final Widget child;

  /// The number to show. Zero and negative counts hide the badge.
  final int? count;

  /// Counts above this show a plus sign.
  final int maxCount;

  /// Whether to show the badge.
  final bool visible;

  /// The badge color.
  final CColor color;

  /// The corner to use, relative to the reading direction.
  final AlignmentDirectional alignment;

  /// Announced alongside the child. Defaults to the full count.
  final String? semanticLabel;

  /// Changes the look of this badge only.
  final CBadgeStyle? style;

  @override
  State<CBadge> createState() => _BadgeState();
}

class _BadgeState extends State<CBadge> {
  int? _lastCount;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(widget.color);
    final style = theme.resolveStyle(
      CBadgeStyle(
        background: tone.solid,
        foreground: tone.foreground,
        ring: theme.colors.background,
        ringWidth: 2,
      ),
      when: [widget.color],
      style: widget.style,
    );
    final show = widget.visible && (widget.count ?? 1) > 0;
    // Keep the last visible content until the exit spring settles.
    if (show) _lastCount = widget.count;
    final count = _lastCount;
    final corner = widget.alignment.resolve(Directionality.of(context)) * .7;
    final diameter = count == null ? 10.0 : 20.0;
    return MergeSemantics(
      child: Semantics(
        label: show ? widget.semanticLabel ?? count?.toString() : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            widget.child,
            Positioned.fill(
              child: OverflowBox(
                minWidth: 0,
                maxWidth: double.infinity,
                minHeight: 0,
                maxHeight: double.infinity,
                alignment: corner,
                child: IgnorePointer(
                  child: ExcludeSemantics(
                    child: FractionalTranslation(
                      translation: Offset(corner.x * .5, corner.y * .5),
                      child: SpringBuilder(
                        target: show ? 1 : 0,
                        spring: CSprings.bouncy,
                        builder: (context, t, child) => t <= 0
                            ? const SizedBox.shrink()
                            : Transform.scale(scale: t, child: child),
                        child: Container(
                          alignment: Alignment.center,
                          constraints: BoxConstraints(
                            minWidth: diameter,
                            minHeight: diameter,
                          ),
                          padding: count == null
                              ? null
                              : const EdgeInsets.symmetric(horizontal: 5),
                          decoration: boxShape(
                            radius: 100,
                            color: style.background,
                            border: BorderSide(
                              color: style.ring!,
                              width: style.ringWidth!,
                              strokeAlign: BorderSide.strokeAlignOutside,
                            ),
                          ),
                          child: count == null
                              ? null
                              : Text(
                                  count > widget.maxCount
                                      ? '${widget.maxCount}+'
                                      : '$count',
                                  textDirection: TextDirection.ltr,
                                  style: theme.typography.xs.semibold.copyWith(
                                    color: style.foreground,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
