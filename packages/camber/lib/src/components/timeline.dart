import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// One event in a [CTimeline].
class CTimelineItem {
  /// Creates an event with an optional custom marker and body.
  const new(
    this.title, {
    this.description,
    this.trailing,
    this.marker,
    this.child,
    this.color = CColor.accent,
  });

  /// Event heading.
  final String title;

  /// Detail below the heading.
  final String? description;

  /// Usually a timestamp.
  final Widget? trailing;

  /// Replaces the dot.
  final Widget? marker;

  /// Additional content.
  final Widget? child;

  /// Dot color.
  final CColor color;
}

/// A vertical sequence of events, in the order supplied.
class CTimeline extends StatelessWidget {
  /// Connects markers across variable-height events.
  const new({
    required this.items,
    this.spacing = 24,
    this.line = CColor.separator,
    super.key,
  }) : assert(spacing >= 0, 'Spacing cannot be negative.');

  /// Events in display order.
  final List<CTimelineItem> items;

  /// Space between events.
  final double spacing;

  /// Connector color.
  final CColor line;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final (i, event) in items.indexed)
          Stack(
            children: [
              if (i < items.length - 1)
                PositionedDirectional(
                  start: 11,
                  top: 12,
                  bottom: 0,
                  width: 2,
                  child: ColoredBox(color: line.of(context)),
                ),
              if (i > 0)
                PositionedDirectional(
                  start: 11,
                  top: 0,
                  height: 12,
                  width: 2,
                  child: ColoredBox(color: line.of(context)),
                ),
              SizedBox.square(
                dimension: 24,
                child: Center(
                  child:
                      event.marker ??
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: event.color.of(context),
                        ),
                      ),
                ),
              ),
              Padding(
                padding: EdgeInsetsDirectional.only(
                  start: 34,
                  bottom: i < items.length - 1 ? spacing : 0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 24),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(event.title, style: theme.text.base),
                          ),
                          ?event.trailing,
                        ],
                      ),
                    ),
                    if (event.description case final detail?)
                      Text(
                        detail,
                        style: theme.text.sm.copyWith(
                          color: theme.colors.muted,
                        ),
                      ),
                    ?event.child,
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}
