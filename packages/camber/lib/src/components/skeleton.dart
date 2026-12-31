import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// A shimmering placeholder while content loads.
///
/// Give it a size, or wrap the real content and switch [loading] off:
///
/// ```dart
/// CSkeleton(loading: user == null, child: Text(user?.name ?? 'Placeholder'))
/// ```
class CSkeleton extends StatefulWidget {
  /// Creates a placeholder.
  const new({
    this.width,
    this.height,
    this.radius,
    this.loading = true,
    this.child,
    super.key,
  });

  /// The width. Defaults to the size of [child].
  final double? width;

  /// The height. Defaults to the size of [child].
  final double? height;

  /// The corners. [CRadius.sm] by default.
  final CRadius? radius;

  /// Whether to show the placeholder instead of [child].
  final bool loading;

  /// The real content.
  final Widget? child;

  @override
  State<CSkeleton> createState() => _CSkeletonState();
}

class _CSkeletonState extends State<CSkeleton>
    with SingleTickerProviderStateMixin {
  late final _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  void _sync() {
    if (widget.loading && !MediaQuery.disableAnimationsOf(context)) {
      if (!_shimmer.isAnimating) _shimmer.repeat();
    } else {
      _shimmer.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(CSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _shimmer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final muted = theme.colors.muted;
    final base = muted.withValues(alpha: .22);
    final glow = muted.withValues(alpha: .1);
    final child = widget.child;

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 200),
      child: !widget.loading
          ? KeyedSubtree(
              key: const ValueKey(false),
              child: child ?? const SizedBox.shrink(),
            )
          : ExcludeSemantics(
              key: const ValueKey(true),
              child: AnimatedBuilder(
                animation: _shimmer,
                builder: (context, child) => DecoratedBox(
                  decoration:
                      boxShape(
                        corners: (widget.radius ?? CRadius.sm).of(context),
                      ).copyWithGradient(
                        LinearGradient(
                          begin: Alignment(-3 + 4 * _shimmer.value, 0),
                          end: Alignment(-1 + 4 * _shimmer.value, 0),
                          colors: [base, glow, base],
                        ),
                      ),
                  child: child,
                ),
                child: SizedBox(
                  width: widget.width,
                  height: widget.height,
                  child: child == null
                      ? null
                      : Visibility.maintain(visible: false, child: child),
                ),
              ),
            ),
    );
  }
}

extension on ShapeDecoration {
  ShapeDecoration copyWithGradient(Gradient gradient) =>
      ShapeDecoration(shape: shape, gradient: gradient);
}
