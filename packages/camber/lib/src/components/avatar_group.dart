import 'package:camber/src/components/avatar.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:flutter/widgets.dart';

/// Overlapping portraits with a count for people who do not fit.
class CAvatarGroup extends StatelessWidget {
  /// Shows up to [maxVisible] portraits plus the overflow count.
  const new({
    required this.children,
    this.maxVisible = 4,
    this.extent = 40,
    this.overlap = 10,
    this.ring = CColor.background,
    this.overflowBuilder,
    super.key,
  }) : assert(maxVisible > 0, 'Show at least one portrait.'),
       assert(extent > 4, 'Leave room for the ring.'),
       assert(
         overlap >= 0 && overlap < extent,
         'Overlap must be smaller than the portrait.',
       );

  /// Portraits in reading order.
  final List<CAvatar> children;

  /// Maximum number of portraits, excluding the count.
  final int maxVisible;

  /// Diameter including the ring.
  final double extent;

  /// Distance shared by adjacent portraits.
  final double overlap;

  /// Separates the portraits.
  final CColor ring;

  /// Replaces the count badge.
  final Widget Function(BuildContext, int)? overflowBuilder;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final visible = children.take(maxVisible);
    final extra = children.length - visible.length;
    final items = <Widget>[
      ...visible,
      if (extra > 0)
        overflowBuilder?.call(context, extra) ??
            Container(
              color: CColor.fill.of(context),
              alignment: Alignment.center,
              padding: const EdgeInsets.all(4),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '+$extra',
                  style: TextStyle(color: CColor.foreground.of(context)),
                ),
              ),
            ),
    ];
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1,
      heightFactor: 1,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: extent + (items.length - 1) * (extent - overlap),
          height: extent,
          child: Stack(
            children: [
              for (final (i, item) in items.indexed)
                PositionedDirectional(
                  start: i * (extent - overlap),
                  width: extent,
                  height: extent,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ring.of(context),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: ClipOval(child: item),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
