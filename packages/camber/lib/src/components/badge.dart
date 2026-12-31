import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CBadge].
@immutable
class CBadgeStyle extends CStyle<CBadgeStyle> {
  /// Creates a partial style.
  const new({this.background, this.foreground, this.border, this.text});

  /// The dot or count background.
  final CColor? background;

  /// The count.
  final CColor? foreground;

  /// The gap around the badge. It has the color of the page by default.
  final CBorder? border;

  /// The font of the count.
  final TextStyle? text;

  @override
  CBadgeStyle merge(CBadgeStyle closer) => CBadgeStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    border: closer.border ?? border,
    text: text?.merge(closer.text) ?? closer.text,
  );

  @override
  List<Object?> get props => [background, foreground, border, text];
}

/// Adds a count or dot to a corner without changing the child's size.
///
/// ```dart
/// CBadge(count: unread, semanticLabel: '$unread unread', child: inbox)
/// ```
class CBadge extends StatefulWidget {
  /// Creates a badge. Omit [count] for a dot.
  const new({
    this.child,
    this.count,
    this.maxCount = 99,
    this.visible = true,
    this.label,
    this.color,
    this.showZero = false,
    this.alignment = AlignmentDirectional.topEnd,
    this.offset = Offset.zero,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(maxCount > 0, 'maxCount must be positive.'),
       assert(count == null || label == null, 'Use a count or a label.');

  /// The widget behind the badge.
  /// Null shows the badge on its own, for example at the end of a row.
  final Widget? child;

  /// Whether a [count] of 0 shows too.
  final bool showZero;

  /// Moves the badge, in logical pixels and in reading direction.
  final Offset offset;

  /// The number to show. Zero and negative counts hide the badge.
  final int? count;

  /// A word instead of a number, such as "New".
  final String? label;

  /// Counts above this show a plus sign.
  final int maxCount;

  /// Whether to show the badge.
  final bool visible;

  /// The badge color.
  final CColor? color;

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
  String? _text;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CBadgeStyle(
        background: .danger,
        border: const CBorder(CColor.background, width: 2),
        text: theme.text.xs.semibold,
      ),
      widget.style,
      const [],
      CBadgeStyle(background: widget.color),
    );
    final look = CLook.resolve(
      .new(background: style.background, foreground: style.foreground),
      theme,
    );
    final labels = CLabels.of(context);
    final show =
        widget.visible && (widget.count ?? 1) > (widget.showZero ? -1 : 0);
    // Keep the last visible content until the exit spring settles.
    final count = widget.count;
    if (show) {
      _text = count == null
          ? widget.label
          : count > widget.maxCount
          ? '${labels.formatNumber(widget.maxCount)}+'
          : labels.formatNumber(count);
    }
    final text = _text;
    final diameter = text == null ? 10.0 : 20.0;
    final badge = IgnorePointer(
      child: ExcludeSemantics(
        child: CSpringBuilder(
          target: show ? 1 : 0,
          spring: CSpring.pop,
          builder: (context, t, child) => t <= 0
              ? const SizedBox.shrink()
              : Transform.scale(scale: t, child: child),
          child: Container(
            alignment: Alignment.center,
            constraints: BoxConstraints(
              minWidth: diameter,
              minHeight: diameter,
            ),
            padding: text == null
                ? null
                : const EdgeInsets.symmetric(horizontal: 5),
            decoration: boxShape(
              radius: 100,
              color: look.background,
              border: style.border!
                  .resolve(theme.colors)
                  .copyWith(strokeAlign: BorderSide.strokeAlignOutside),
            ),
            child: text == null
                ? null
                : Text(
                    text,
                    textDirection: count == null ? null : TextDirection.ltr,
                    style: style.text!.copyWith(color: look.foreground),
                  ),
          ),
        ),
      ),
    );
    final child = widget.child;
    final label =
        widget.semanticLabel ??
        widget.label ??
        (count == null ? labels.newItems : labels.formatNumber(count));
    if (child == null) {
      return Semantics(label: show ? label : null, child: badge);
    }
    final ltr = Directionality.of(context) == TextDirection.ltr;
    return MergeSemantics(
      child: Semantics(
        label: show ? label : null,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            child,
            Positioned.fill(
              child: CustomSingleChildLayout(
                delegate: _AtCorner(
                  widget.alignment.resolve(Directionality.of(context)),
                  ltr ? widget.offset : widget.offset.scale(-1, 1),
                ),
                child: badge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Puts the middle of the badge near a corner of what it is about. As far
/// inside on something wide as on something square.
class _AtCorner extends SingleChildLayoutDelegate {
  const new(this.alignment, this.offset);

  final Alignment alignment;
  final Offset offset;

  @override
  BoxConstraints getConstraintsForChild(BoxConstraints constraints) =>
      const BoxConstraints();

  @override
  Offset getPositionForChild(Size size, Size childSize) {
    final inset = size.shortestSide * .15;
    return Offset(
          size.width / 2 + alignment.x * (size.width / 2 - inset),
          size.height / 2 + alignment.y * (size.height / 2 - inset),
        ) -
        childSize.center(Offset.zero) +
        offset;
  }

  @override
  bool shouldRelayout(_AtCorner oldDelegate) =>
      oldDelegate.alignment != alignment || oldDelegate.offset != offset;
}
