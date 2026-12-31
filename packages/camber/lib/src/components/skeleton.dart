import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/sheet_layout.dart';
import 'package:camber/src/primitives/view_switch.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How a [CSkeleton] shows that something is on its way.
enum CSkeletonEffect {
  /// A light band passes over it.
  shimmer,

  /// It fades in and out.
  pulse,

  /// It doesn't move.
  none,
}

/// The look of a [CSkeleton] or [CSkeletonGroup].
@immutable
class CSkeletonStyle extends CStyle<CSkeletonStyle> {
  /// Creates a partial style.
  const new({
    this.effect,
    this.base,
    this.highlight,
    this.duration,
    this.radius,
  });

  /// How it moves.
  final CSkeletonEffect? effect;

  /// The resting color.
  final CColor? base;

  /// The color of the passing band, or the other end of a pulse.
  final CColor? highlight;

  /// How long one round of the [effect] takes. In a [CSkeletonGroup], the group
  /// decides.
  final Duration? duration;

  /// The corners. [CRadius.sm] by default.
  final CRadius? radius;

  @override
  CSkeletonStyle merge(CSkeletonStyle closer) => CSkeletonStyle(
    effect: closer.effect ?? effect,
    base: closer.base ?? base,
    highlight: closer.highlight ?? highlight,
    duration: closer.duration ?? duration,
    radius: closer.radius ?? radius,
  );

  @override
  List<Object?> get props => [effect, base, highlight, duration, radius];
}

CSkeletonStyle _resolve(
  BuildContext context,
  CSkeletonStyle? own, [
  CSkeletonStyle? group,
]) {
  final theme = CTheme.of(context);
  final muted = theme.colors.muted;
  final dark = theme.brightness == Brightness.dark;
  return theme.style(
    CSkeletonStyle(
      effect: CSkeletonEffect.shimmer,
      base: .from(muted.withValues(alpha: .22)),
      // Light comes from above in both modes, so the band is always brighter.
      highlight: .from(muted.withValues(alpha: dark ? .4 : .1)),
      duration: const Duration(milliseconds: 1500),
      radius: CRadius.sm,
    ),
    own,
    const [],
    group,
  );
}

/// Runs [controller] while there is something to show.
void _run(
  BuildContext context,
  AnimationController controller,
  CSkeletonStyle style, {
  required bool loading,
}) {
  final duration = style.duration!;
  if (!loading ||
      stillOf(context) ||
      style.effect == CSkeletonEffect.none ||
      duration <= Duration.zero) {
    controller.stop();
  } else if (!controller.isAnimating || controller.duration != duration) {
    controller
      ..duration = duration
      ..repeat();
  }
}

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
    this.style,
    super.key,
  });

  /// Whether descendant [CSkeleton]s without an explicit `loading` show
  /// placeholders.
  final bool loading;

  /// Read once for the whole group while [loading]. Defaults to
  /// `CLabels.loading`.
  final String? semanticLabel;

  /// Changes the look of every skeleton inside.
  final CSkeletonStyle? style;

  /// The subtree containing one or more [CSkeleton]s.
  final Widget child;

  @override
  State<CSkeletonGroup> createState() => _CSkeletonGroupState();
}

class _CSkeletonGroupState extends State<CSkeletonGroup>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this);

  void _sync() => _run(
    context,
    _motion,
    _resolve(context, widget.style),
    loading: widget.loading,
  );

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
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = _SkeletonScope(
      loading: widget.loading,
      motion: _motion,
      style: widget.style,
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
    required this.motion,
    required this.style,
    required super.child,
  });

  final bool loading;
  final Animation<double> motion;
  final CSkeletonStyle? style;

  static _SkeletonScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_SkeletonScope>();

  @override
  bool updateShouldNotify(_SkeletonScope oldWidget) =>
      oldWidget.loading != loading ||
      oldWidget.motion != motion ||
      oldWidget.style != style;
}

enum _Shape { box, circle, text, listTile, card }

/// A shimmering placeholder while content loads.
///
/// Give it a size, or wrap the real content and switch [loading] off:
///
/// ```dart
/// CSkeleton(loading: user == null, child: Text(user?.name ?? 'Placeholder'))
/// ```
///
/// For content that isn't there yet, start from a common shape:
///
/// ```dart
/// const CSkeleton.circle(diameter: 48)
/// const CSkeleton.text(lines: 4)
/// const CSkeleton.listTile(action: true)
/// const CSkeleton.card()
/// ```
///
/// Inside a [CSkeletonGroup], [loading] is optional and every placeholder
/// shares one shimmer animation.
class CSkeleton extends StatefulWidget {
  /// Creates a placeholder. Without a size or a [child], it fills its space.
  const new({
    this.width,
    this.height,
    this.radius,
    this.loading,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : _shape = _Shape.box,
       _lines = 0,
       _spacing = 0,
       _lastLineWidth = 1,
       _start = false,
       _end = false;

  /// A circle, for an avatar or an icon.
  const new circle({
    double diameter = 40,
    this.loading,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : _shape = _Shape.circle,
       width = diameter,
       height = diameter,
       radius = CRadius.full,
       _lines = 0,
       _spacing = 0,
       _lastLineWidth = 1,
       _start = false,
       _end = false;

  /// Lines of text. The last one is shorter, by the fraction [lastLineWidth].
  const new text({
    int lines = 3,
    double lineHeight = 14,
    this._spacing = 8,
    double lastLineWidth = .6,
    this.width,
    this.radius,
    this.loading,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : assert(lines > 0, 'Show at least one line.'),
       assert(
         lastLineWidth > 0 && lastLineWidth <= 1,
         'Expected a fraction of the width.',
       ),
       _shape = _Shape.text,
       height = lineHeight,
       _lines = lines,
       _lastLineWidth = lastLineWidth,
       _start = false,
       _end = false;

  /// A row like a `CListItem`, with an [avatar] at the start and an [action] at
  /// the end.
  const new listTile({
    bool avatar = true,
    bool action = false,
    int lines = 2,
    this.loading,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : assert(lines > 0, 'Show at least one line.'),
       _shape = _Shape.listTile,
       width = null,
       height = null,
       radius = null,
       _lines = lines,
       _spacing = 8,
       _lastLineWidth = .6,
       _start = avatar,
       _end = action;

  /// A picture with lines of text below it. Put it in a `CCard`.
  const new card({
    bool media = true,
    int lines = 2,
    this.loading,
    this.semanticLabel,
    this.style,
    this.child,
    super.key,
  }) : assert(lines > 0, 'Show at least one line.'),
       _shape = _Shape.card,
       width = null,
       height = null,
       radius = null,
       _lines = lines,
       _spacing = 8,
       _lastLineWidth = .6,
       _start = media,
       _end = false;

  /// The width. Defaults to the size of [child].
  final double? width;

  /// The height. Defaults to the size of [child]. For [CSkeleton.text], the
  /// height of each line.
  final double? height;

  /// The corners. [CRadius.sm] by default.
  final CRadius? radius;

  /// Whether to show the placeholder instead of [child]. Inherits from a
  /// surrounding [CSkeletonGroup], or defaults to true.
  final bool? loading;

  /// Read by screen readers while it loads. A [CSkeletonGroup] speaks for all
  /// of its skeletons already.
  final String? semanticLabel;

  /// Changes the look of this placeholder only.
  final CSkeletonStyle? style;

  /// The real content.
  final Widget? child;

  final _Shape _shape;
  final int _lines;
  final double _spacing;
  final double _lastLineWidth;
  final bool _start;
  final bool _end;

  @override
  State<CSkeleton> createState() => _CSkeletonState();
}

class _CSkeletonState extends State<CSkeleton>
    with SingleTickerProviderStateMixin {
  AnimationController? _own;
  _SkeletonScope? _scope;
  late CSkeletonStyle _style;

  bool get _loading => widget.loading ?? _scope?.loading ?? true;

  bool get _usesScope => _scope != null && _scope!.loading;

  Animation<double> get _motion =>
      _usesScope ? _scope!.motion : _own ??= AnimationController(vsync: this);

  void _sync() {
    _style = _resolve(context, widget.style, _scope?.style);
    if (_usesScope) {
      _own?.stop();
    } else if (_loading) {
      _run(
        context,
        _own ??= AnimationController(vsync: this),
        _style,
        loading: true,
      );
    } else {
      _own?.stop();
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
    _own?.dispose();
    super.dispose();
  }

  /// One gray box. As large as possible in a direction without a size.
  Widget _bone({
    double? width,
    double? height,
    CRadius? radius,
    Widget? child,
  }) {
    final base = _style.base!.of(context);
    final highlight = _style.highlight!.of(context);
    final effect = stillOf(context) ? CSkeletonEffect.none : _style.effect!;
    final shape = CShape.only((radius ?? _style.radius!).of(context));
    final sized = child == null
        ? LimitedBox(
            maxWidth: width ?? 120,
            maxHeight: height ?? 16,
            child: SizedBox(
              width: width ?? double.infinity,
              height: height ?? double.infinity,
            ),
          )
        : SizedBox(width: width, height: height, child: child);
    if (effect == CSkeletonEffect.none) {
      return DecoratedBox(
        decoration: ShapeDecoration(color: base, shape: shape),
        child: sized,
      );
    }
    final motion = _motion;
    return AnimatedBuilder(
      animation: motion,
      builder: (context, child) {
        final value = motion.value;
        return DecoratedBox(
          decoration: ShapeDecoration(
            shape: shape,
            color: effect == CSkeletonEffect.pulse
                ? Color.lerp(
                    base,
                    highlight,
                    Curves.easeInOut.transform(1 - (2 * value - 1).abs()),
                  )
                : null,
            gradient: effect == CSkeletonEffect.shimmer
                ? LinearGradient(
                    begin: AlignmentDirectional(-3 + 4 * value, 0),
                    end: AlignmentDirectional(-1 + 4 * value, 0),
                    colors: [base, highlight, base],
                  )
                : null,
          ),
          child: child,
        );
      },
      child: sized,
    );
  }

  Widget _text({double? width, double height = 14, CRadius? radius}) {
    Widget line(double share) => FractionallySizedBox(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: share,
      child: _bone(height: height, radius: radius),
    );
    // A fraction needs a width to be a part of.
    return LimitedBox(
      maxWidth: 200,
      child: SizedBox(
        width: width,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: widget._spacing,
          children: [
            for (var i = 0; i < widget._lines; i++)
              line(
                i == widget._lines - 1 && widget._lines > 1
                    ? widget._lastLineWidth
                    : 1,
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() => switch (widget._shape) {
    _Shape.box || _Shape.circle => _bone(
      width: widget.width,
      height: widget.height,
      radius: widget.radius,
      child: switch (widget.child) {
        null => null,
        final child => TickerMode(
          enabled: false,
          child: ExcludeFocus(
            child: Visibility(
              visible: false,
              maintainState: true,
              maintainAnimation: true,
              maintainSize: true,
              child: child,
            ),
          ),
        ),
      },
    ),
    _Shape.text => _text(
      width: widget.width,
      height: widget.height!,
      radius: widget.radius,
    ),
    _Shape.listTile => LimitedBox(
      maxWidth: 280,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          spacing: 12,
          children: [
            if (widget._start) _bone(width: 40, height: 40, radius: .full),
            Expanded(child: _text()),
            if (widget._end) _bone(width: 48, height: 16),
          ],
        ),
      ),
    ),
    _Shape.card => LimitedBox(
      maxWidth: 280,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          if (widget._start)
            AspectRatio(
              aspectRatio: 16 / 9,
              child: _bone(radius: .md),
            ),
          _text(),
        ],
      ),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final placeholder = _loading
        ? ExcludeSemantics(key: const ValueKey(true), child: _placeholder())
        : KeyedSubtree(
            key: const ValueKey(false),
            child: widget.child ?? const SizedBox.shrink(),
          );
    final label = widget.semanticLabel;
    return Semantics(
      container: _loading && label != null,
      label: _loading ? label : null,
      child: ViewSwitch<bool>(
        activeKey: _loading,
        animateSize: !SheetMeasureScope.of(context),
        alignment: AlignmentDirectional.topStart,
        child: placeholder,
      ),
    );
  }
}
