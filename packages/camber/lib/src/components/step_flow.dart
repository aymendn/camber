import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/sheet_layout.dart';
import 'package:camber/src/primitives/view_switch.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The movement of a [CStepFlow].
@immutable
class CStepFlowStyle extends CStyle<CStepFlowStyle> {
  /// Creates a partial style.
  const new({this.offset, this.spring});

  /// How far a step slides, as a part of its own size. Use 0 to only fade.
  final double? offset;

  /// How the steps move.
  final CSpring? spring;

  @override
  CStepFlowStyle merge(CStepFlowStyle closer) => CStepFlowStyle(
    offset: closer.offset ?? offset,
    spring: closer.spring ?? spring,
  );

  @override
  List<Object?> get props => [offset, spring];
}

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
    this.spring,
    this.axis = Axis.horizontal,
    this.alignment = Alignment.topCenter,
    this.animateSize = true,
    this.keepAlive = false,
    this.style,
    super.key,
  }) : assert(step >= 0, 'The first step is 0.');

  /// The visible step, starting with 0.
  final int step;

  /// The view of each step, in order.
  final List<Widget> children;

  /// How the transition moves. [CSpring.move] by default.
  final CSpring? spring;

  /// Which way the steps slide.
  final Axis axis;

  /// Where each step sits while the height adjusts.
  final AlignmentGeometry alignment;

  /// Whether to smoothly resize the height between steps.
  final bool animateSize;

  /// Whether steps that were visible keep what was typed and scrolled in them.
  /// Without it, a step starts over each time it is shown.
  final bool keepAlive;

  /// Changes the movement of this flow only.
  final CStepFlowStyle? style;

  @override
  State<CStepFlow> createState() => _CStepFlowState();
}

class _CStepFlowState extends State<CStepFlow> {
  int _direction = 1;

  @override
  void didUpdateWidget(CStepFlow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.step != oldWidget.step) {
      _direction = widget.step > oldWidget.step ? 1 : -1;
    }
  }

  @override
  Widget build(BuildContext context) {
    assert(widget.children.isNotEmpty, 'Use at least one step.');
    assert(
      widget.step >= 0 && widget.step < widget.children.length,
      'step is out of range.',
    );
    final style = CTheme.of(context).style(
      const CStepFlowStyle(offset: .08, spring: CSpring.move),
      widget.style,
      const [],
      CStepFlowStyle(spring: widget.spring),
    );
    final animateSize = widget.animateSize && !SheetMeasureScope.of(context);
    return ViewSwitch<int>(
      activeKey: widget.step,
      direction: _direction,
      spring: style.spring!,
      axis: widget.axis,
      offset: style.offset!,
      alignment: widget.alignment,
      animateSize: animateSize,
      keepAlive: widget.keepAlive,
      keepAliveBuilder: (index) =>
          index < widget.children.length ? widget.children[index] : null,
      child: widget.children[widget.step],
    );
  }
}
