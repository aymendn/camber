import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/expand.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CStepper].
@immutable
class CStepperStyle extends CStyle<CStepperStyle> {
  /// Creates a partial style.
  const new({this.marker, this.line, this.title, this.description});

  /// The circle with the number. It is `selected` for the current step and the
  /// ones that are done.
  final CPartStyle? marker;

  /// The line between two steps. It is `selected` once the step before it is
  /// done.
  final CPartStyle? line;

  /// The font of the name of a step.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  @override
  CStepperStyle merge(CStepperStyle closer) => CStepperStyle(
    marker: CPartStyle.merge(marker, closer.marker),
    line: CPartStyle.merge(line, closer.line),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
  );

  @override
  List<Object?> get props => [marker, line, title, description];
}

/// One step of a [CStepper].
@immutable
class CStep {
  /// Creates a step.
  const new(
    this.label, {
    this.description,
    this.error,
    this.icon,
    this.enabled = true,
    this.child,
  });

  /// The name of the step.
  final String label;

  /// More about it.
  final String? description;

  /// What is wrong in this step. Replaces the [description].
  final String? error;

  /// Replaces the number in the circle, for as long as the step is not done.
  final Widget? icon;

  /// Whether the user can go to this step.
  final bool enabled;

  /// What to do in this step. Only shown for the current step of a vertical
  /// [CStepper].
  final Widget? child;
}

/// Shows how far someone is in a task with a few steps, such as a checkout.
///
/// ```dart
/// CStepper(
///   step: step,
///   steps: const [CStep('Address'), CStep('Payment'), CStep('Review')],
///   onChanged: (value) => setState(() => step = value),
/// )
/// ```
///
/// With `axis: .vertical`, every step can have a `child` that unfolds when it
/// is its turn. Use [CStepper.dots] for a compact progress bar in onboarding
/// and multi-step flows.
class CStepper extends StatelessWidget {
  /// Creates the steps.
  const new({
    required this.step,
    required this.steps,
    this.onChanged,
    this.axis = Axis.horizontal,
    this.linear = true,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(step >= 0, 'The first step is 0.'),
       _count = null;

  /// Creates a compact row of dots where the active step stretches into a pill.
  ///
  /// ```dart
  /// CStepper.dots(step: step, count: 4)
  /// ```
  const new dots({
    required this.step,
    required int count,
    this.onChanged,
    this.linear = true,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(count > 0, 'Use at least one step.'),
       assert(step >= 0, 'The first step is 0.'),
       steps = const [],
       axis = Axis.horizontal,
       _count = count;

  final int? _count;

  /// The current step, starting with 0. Use the number of steps once all are
  /// done.
  final int step;

  /// All steps, in order. Empty for [CStepper.dots].
  final List<CStep> steps;

  /// Lets the user go back to a step that is done. Without it, the steps only
  /// show the progress.
  final ValueChanged<int>? onChanged;

  /// Whether the steps have to be done in order. Turn it off to let the user go
  /// to any step.
  final bool linear;

  /// Next to each other, or below each other.
  final Axis axis;

  /// Names the stepper for screen readers.
  final String? semanticLabel;

  /// Changes the look of these steps only.
  final CStepperStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CStepperStyle(
        marker: .new(
          background: .neutral,
          foreground: .muted,
          radius: .full,
          size: const Size.square(32),
          text: theme.text.sm.semibold,
          selected: const .new(color: .accent),
        ),
        line: const .new(
          background: .border,
          radius: .full,
          selected: .new(background: .accent),
        ),
        title: theme.text.sm.medium,
        description: theme.text.sm.copyWith(color: theme.colors.muted),
      ),
      this.style,
    );
    if (_count case final count?) {
      return _Dots(
        step: step,
        count: count,
        onChanged: onChanged,
        semanticLabel: semanticLabel,
        style: style,
        linear: linear,
      );
    }
    final vertical = axis == Axis.vertical;
    final children = [
      for (final (index, item) in steps.indexed)
        _Step(
          index: index,
          item: item,
          step: step,
          first: index == 0,
          last: index == steps.length - 1,
          vertical: vertical,
          style: style,
          onPressed:
              onChanged != null &&
                  item.enabled &&
                  (linear ? index < step : index != step)
              ? () => onChanged!(index)
              : null,
        ),
    ];
    return Semantics(
      container: true,
      label: semanticLabel,
      explicitChildNodes: true,
      child: vertical
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: children,
            )
          : LimitedBox(
              // In something that scrolls sideways.
              maxWidth: 120.0 * steps.length,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final child in children) Expanded(child: child),
                ],
              ),
            ),
    );
  }
}

class _Dots extends StatelessWidget {
  const new({
    required this.step,
    required this.count,
    required this.onChanged,
    required this.semanticLabel,
    required this.style,
    required this.linear,
  });

  final int step;
  final int count;
  final ValueChanged<int>? onChanged;
  final String? semanticLabel;
  final CStepperStyle style;
  final bool linear;

  @override
  Widget build(BuildContext context) {
    final labels = CLabels.of(context);
    final shown = (step + 1).clamp(1, count);
    final dotStyle = CPartStyle(
      background: style.line?.background ?? .border,
      radius: .full,
      selected: style.line?.selected ?? const .new(background: .accent),
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      value: '${labels.formatNumber(shown)} / ${labels.formatNumber(count)}',
      explicitChildNodes: onChanged != null,
      child: Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        // Dots to press bring their own space.
        spacing: onChanged == null ? 6 : 0,
        runSpacing: onChanged == null ? 6 : 0,
        children: [
          for (var i = 0; i < count; i++)
            _Dot(
              index: i,
              active: i == step,
              done: i < step,
              style: dotStyle,
              roomy: onChanged != null,
              onPressed: onChanged != null && (linear ? i < step : i != step)
                  ? () => onChanged!(i)
                  : null,
            ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const new({
    required this.index,
    required this.active,
    required this.done,
    required this.style,
    required this.roomy,
    required this.onPressed,
  });

  final int index;
  final bool active;
  final bool done;
  final CPartStyle style;

  /// Whether it leaves room for a finger, as its neighbors can be pressed.
  final bool roomy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final pill = CSpringBuilder(
      target: active ? 1 : 0,
      builder: (context, stretch, _) {
        final t = stretch.clamp(0.0, 1.0);
        return CSpringBuilder(
          target: active || done ? 1 : 0,
          builder: (context, selected, _) => CSurface(
            style: style,
            state: CPressState(selected: selected.clamp(0, 1)),
            child: SizedBox(width: 8 + 16 * t, height: 8),
          ),
        );
      },
    );
    final target = roomy
        ? Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 18),
            child: pill,
          )
        : pill;
    if (onPressed == null) return ExcludeSemantics(child: target);
    return CPressable(
      haptic: CHaptic.selection,
      semanticLabel: CLabels.of(context).formatNumber(index + 1),
      onPressed: onPressed,
      builder: (context, state) => FocusRing(
        visible: state.focus,
        radius: 12,
        gap: 0,
        child: Transform.scale(scale: 1 + .15 * state.hover, child: target),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const new({
    required this.index,
    required this.item,
    required this.step,
    required this.first,
    required this.last,
    required this.vertical,
    required this.style,
    required this.onPressed,
  });

  final int index;
  final CStep item;
  final int step;
  final bool first;
  final bool last;
  final bool vertical;
  final CStepperStyle style;
  final VoidCallback? onPressed;

  bool get _done => index < step;
  bool get _current => index == step;
  bool get _wrong => item.error != null;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final size = style.marker!.size ?? const Size.square(32);

    Widget line({required bool done}) => CSpringBuilder(
      target: done ? 1 : 0,
      builder: (context, value, _) => CSurface(
        style: style.line!,
        state: CPressState(selected: value.clamp(0, 1)),
        child: vertical
            ? const SizedBox(width: 2)
            : const SizedBox(height: 2, width: double.infinity),
      ),
    );

    final marker = CSpringBuilder(
      target: _done || _current ? 1 : 0,
      builder: (context, value, _) => CSurface(
        style: _wrong
            ? CPartStyle.merge(
                style.marker,
                const .new(selected: .new(color: .danger)),
              )!
            : style.marker!,
        state: CPressState(selected: _wrong ? 1 : value.clamp(0, 1)),
        child: _wrong
            ? const GlyphIcon(Glyph.alert, size: 18)
            : _done
            ? const GlyphIcon(Glyph.check, size: 18)
            : item.icon != null
            ? IconTheme.merge(
                data: const IconThemeData(size: 18),
                child: item.icon!,
              )
            : MediaQuery.withNoTextScaling(
                child: Text(CLabels.of(context).formatNumber(index + 1)),
              ),
      ),
    );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: vertical
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          item.label,
          textAlign: vertical ? null : TextAlign.center,
          maxLines: vertical ? null : 2,
          overflow: vertical ? null : TextOverflow.ellipsis,
          style: style.title!.copyWith(
            color: _done || _current
                ? style.title!.color ?? colors.foreground
                : colors.muted,
          ),
        ),
        if (item.error ?? item.description case final description?)
          Text(
            description,
            textAlign: vertical ? null : TextAlign.center,
            maxLines: vertical ? null : 2,
            overflow: vertical ? null : TextOverflow.ellipsis,
            style: _wrong
                ? style.description!.copyWith(
                    color: colors.tone(CColor.danger).softForeground,
                  )
                : style.description,
          ),
      ],
    );

    Widget pressable(Widget child) => MergeSemantics(
      child: Semantics(
        selected: _current,
        checked: _done,
        enabled: item.enabled ? null : false,
        child: onPressed == null
            ? Opacity(
                opacity: item.enabled ? 1 : theme.disabledOpacity,
                child: child,
              )
            : CPressable(
                onPressed: onPressed,
                builder: (context, state) => CSurface(
                  style: const .new(
                    radius: .sm,
                    hovered: .new(background: .fill),
                  ),
                  state: state,
                  child: child,
                ),
              ),
      ),
    );

    if (!vertical) {
      return Stack(
        children: [
          if (!first)
            PositionedDirectional(
              start: 0,
              end: 0,
              top: size.height / 2 - 1,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: .5,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(end: size.width / 2 + 6),
                  child: line(done: index <= step),
                ),
              ),
            ),
          if (!last)
            PositionedDirectional(
              start: 0,
              end: 0,
              top: size.height / 2 - 1,
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerEnd,
                widthFactor: .5,
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: size.width / 2 + 6,
                  ),
                  child: line(done: _done),
                ),
              ),
            ),
          Center(
            child: pressable(
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [marker, text],
                ),
              ),
            ),
          ),
        ],
      );
    }
    final child = item.child;
    return Stack(
      children: [
        if (!last)
          PositionedDirectional(
            start: size.width / 2 - 1,
            top: size.height + 4,
            bottom: 4,
            child: line(done: _done),
          ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            pressable(
              Row(
                crossAxisAlignment: item.description == null && !_wrong
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  marker,
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: text,
                    ),
                  ),
                ],
              ),
            ),
            if (child != null)
              Padding(
                padding: EdgeInsetsDirectional.only(start: size.width + 12),
                child: Expand(
                  open: _current,
                  child: Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: child,
                    ),
                  ),
                ),
              ),
            if (!last) const SizedBox(height: 20),
          ],
        ),
      ],
    );
  }
}
