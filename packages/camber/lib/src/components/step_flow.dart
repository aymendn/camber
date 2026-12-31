import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// Switches between the views of a multi-step flow, sliding forward or back in
/// the reading direction and resizing smoothly to fit each step.
///
/// ```dart
/// Column(
///   spacing: 20,
///   children: [
///     CStepper.dots(step: step, count: 3),
///     CStepFlow(
///       step: step,
///       children: const [AccountStep(), ProfileStep(), ReviewStep()],
///     ),
///   ],
/// )
/// ```
///
/// Unlike `CTabView`, it takes only the height of the current step, so it fits
/// inside a `CScaffold`, `CCard`, `CSheet` or `CDialog`.
class CStepFlow extends StatefulWidget {
  /// Creates a step flow.
  const new({
    required this.step,
    required this.children,
    this.spring = CSpring.move,
    this.alignment = Alignment.topCenter,
    this.animateSize = true,
    super.key,
  }) : assert(step >= 0, 'The first step is 0.');

  /// The visible step, starting with 0.
  final int step;

  /// The view of each step, in order.
  final List<Widget> children;

  /// How fast the transition moves.
  final CSpring spring;

  /// Where each step sits while the height adjusts.
  final AlignmentGeometry alignment;

  /// Whether to smoothly resize the height between steps.
  final bool animateSize;

  @override
  State<CStepFlow> createState() => _CStepFlowState();
}

class _CStepFlowState extends State<CStepFlow> {
  bool _forward = true;

  @override
  void didUpdateWidget(CStepFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.step != oldWidget.step) {
      _forward = widget.step > oldWidget.step;
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.children.isNotEmpty, 'Use at least one step.');
    assert(
      widget.step >= 0 && widget.step < widget.children.length,
      'step is out of range.',
    );
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final movement = widget.spring.resolve(motionOf(context));
    final duration = still || movement.ms == 0
        ? Duration.zero
        : Duration(milliseconds: movement.ms);
    final currentKey = ValueKey(widget.step);
    final currentChild = KeyedSubtree(
      key: currentKey,
      child: widget.children[widget.step],
    );
    if (duration == Duration.zero) return currentChild;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final direction = (_forward ? 1.0 : -1.0) * (rtl ? -1.0 : 1.0);

    final switcher = AnimatedSwitcher(
      duration: duration,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: widget.alignment,
        fit: StackFit.passthrough,
        children: [
          for (final child in previous)
            IgnorePointer(
              child: ExcludeFocus(child: ExcludeSemantics(child: child)),
            ),
          ?current,
        ],
      ),
      transitionBuilder: (child, animation) {
        final entering = child.key == currentKey;
        final begin = Offset(entering ? direction * .08 : -direction * .08, 0);
        return FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: begin,
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        );
      },
      child: currentChild,
    );

    if (!widget.animateSize) return switcher;
    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: widget.alignment,
      child: switcher,
    );
  }
}
