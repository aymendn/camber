import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Coordinates the shimmer and loading state of descendant [CSkeleton]s.
///
/// ```dart
/// CSkeletonGroup(
///   loading: fetching,
///   child: Column(
///     children: [
///       CSkeleton(child: Text(user.name)),
///       CSkeleton(child: Text(user.role)),
///     ],
///   ),
/// )
/// ```
///
/// Every skeleton inside shares one shimmer animation so placeholders stay in
/// phase, and the region announces loading once to screen readers.
class CSkeletonGroup extends StatefulWidget {
  /// Creates a skeleton group.
  const new({
    required this.child,
    this.loading = true,
    this.semanticLabel,
    super.key,
  });

  /// Whether descendant [CSkeleton]s without an explicit `loading` show
  /// placeholders.
  final bool loading;

  /// Read once for the whole group while [loading]. Defaults to
  /// `CLabels.loading`.
  final String? semanticLabel;

  /// The subtree containing one or more [CSkeleton]s.
  final Widget child;

  @override
  State<CSkeletonGroup> createState() => _CSkeletonGroupState();
}

class _CSkeletonGroupState extends State<CSkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final _shimmer = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  );

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (widget.loading && !still) {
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
  void didUpdateWidget(CSkeletonGroup oldWidget) {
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
    final child = _SkeletonScope(
      loading: widget.loading,
      shimmer: _shimmer,
      child: widget.child,
    );
    if (!widget.loading) return child;
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.semanticLabel ?? CLabels.of(context).loading,
      child: child,
    );
  }
}

class _SkeletonScope extends InheritedWidget {
  const new({
    required this.loading,
    required this.shimmer,
    required super.child,
  });

  final bool loading;
  final Animation<double> shimmer;

  static _SkeletonScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonScope>();

  @override
  bool updateShouldNotify(_SkeletonScope oldWidget) =>
      oldWidget.loading != loading || oldWidget.shimmer != shimmer;
}

/// A shimmering placeholder while content loads.
///
/// Give it a size, or wrap the real content and switch [loading] off:
///
/// ```dart
/// CSkeleton(loading: user == null, child: Text(user?.name ?? 'Placeholder'))
/// ```
///
/// Inside a [CSkeletonGroup], [loading] is optional and every placeholder
/// shares one shimmer animation.
class CSkeleton extends StatefulWidget {
  /// Creates a placeholder.
  const new({
    this.width,
    this.height,
    this.radius,
    this.loading,
    this.child,
    super.key,
  });

  /// The width. Defaults to the size of [child].
  final double? width;

  /// The height. Defaults to the size of [child].
  final double? height;

  /// The corners. [CRadius.sm] by default.
  final CRadius? radius;

  /// Whether to show the placeholder instead of [child]. Inherits from a
  /// surrounding [CSkeletonGroup], or defaults to true.
  final bool? loading;

  /// The real content.
  final Widget? child;

  @override
  State<CSkeleton> createState() => _CSkeletonState();
}

class _CSkeletonState extends State<CSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _ownShimmer;
  _SkeletonScope? _scope;

  bool get _loading => widget.loading ?? _scope?.loading ?? true;

  bool get _usesScope => _scope != null && _scope!.loading;

  Animation<double> _animation(bool still) {
    if (still) return kAlwaysDismissedAnimation;
    if (_usesScope) return _scope!.shimmer;
    return _ownShimmer ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  void _sync() {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (_usesScope) {
      _ownShimmer?.stop();
      return;
    }
    if (_loading && !still) {
      final controller = _ownShimmer ??= AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1500),
      );
      if (!controller.isAnimating) controller.repeat();
    } else {
      _ownShimmer?.stop();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scope = _SkeletonScope.maybeOf(context);
    _sync();
  }

  @override
  void didUpdateWidget(CSkeleton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  @override
  void dispose() {
    _ownShimmer?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final muted = theme.colors.muted;
    final base = muted.withValues(alpha: .22);
    final glow = muted.withValues(alpha: .1);
    final child = widget.child;
    final loading = _loading;

    return AnimatedSwitcher(
      duration: still ? Duration.zero : const Duration(milliseconds: 200),
      child: !loading
          ? KeyedSubtree(
              key: const ValueKey(false),
              child: child ?? const SizedBox.shrink(),
            )
          : ExcludeSemantics(
              key: const ValueKey(true),
              child: AnimatedBuilder(
                animation: _animation(still),
                builder: (context, child) {
                  final value = _animation(still).value;
                  return DecoratedBox(
                    decoration:
                        boxShape(
                          corners: (widget.radius ?? CRadius.sm).of(context),
                        ).copyWithGradient(
                          LinearGradient(
                            begin: AlignmentDirectional(-3 + 4 * value, 0),
                            end: AlignmentDirectional(-1 + 4 * value, 0),
                            colors: [base, glow, base],
                          ),
                        ),
                    child: child,
                  );
                },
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
