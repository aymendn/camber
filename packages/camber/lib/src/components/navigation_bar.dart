import 'dart:math' as math;

import 'package:camber/src/components/badge.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

/// The look of a [CNavigationBar].
@immutable
class CNavigationBarStyle extends CStyle<CNavigationBarStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.activeForeground,
    this.indicator,
    this.badge,
  });

  /// The fill behind the destinations.
  final Color? background;

  /// Inactive icons and labels.
  final Color? foreground;

  /// The selected icon and label.
  final Color? activeForeground;

  /// The sliding shape behind the selected icon.
  final Color? indicator;

  /// The fill of dots and counts.
  final Color? badge;

  @override
  CNavigationBarStyle merge(CNavigationBarStyle? other) => other == null
      ? this
      : CNavigationBarStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          activeForeground: other.activeForeground ?? activeForeground,
          indicator: other.indicator ?? indicator,
          badge: other.badge ?? badge,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    activeForeground,
    indicator,
    badge,
  ];
}

/// One section in a [CNavigationBar].
@immutable
class CNavigationDestination<T> {
  /// Creates a destination.
  const new({
    required this.value,
    required this.icon,
    required this.label,
    this.selectedIcon,
    this.badge,
    this.semanticLabel,
  }) : assert(badge == null || badge >= 0, 'Use zero for a dot.');

  /// What this destination stands for.
  final T value;

  /// The icon above the label.
  final Widget icon;

  /// Replaces [icon] while selected.
  final Widget? selectedIcon;

  /// A short name shown under the icon.
  final String label;

  /// A count, zero for a dot, or null for no badge.
  final int? badge;

  /// Replaces the spoken label and badge, for example to localize a count.
  final String? semanticLabel;
}

/// Switches between two to five main sections of an app.
///
/// ```dart
/// CNavigationBar(
///   value: section,
///   onChanged: select,
///   destinations: [
///     CNavigationDestination(value: 0, icon: mail, label: 'Inbox', badge: 3),
///     CNavigationDestination(value: 1, icon: star, label: 'Saved'),
///   ],
/// );
/// ```
class CNavigationBar<T> extends StatelessWidget {
  /// Creates a bottom bar. A wide `CScaffold` shows it as a rail.
  const new({
    required this.value,
    required this.onChanged,
    required this.destinations,
    this.style,
    super.key,
  });

  /// The selected destination.
  final T value;

  /// Also called on reselect, so the current section can scroll to the top.
  final ValueChanged<T> onChanged;

  /// The sections in reading order, each with a distinct value.
  final List<CNavigationDestination<T>> destinations;

  /// Changes the look of this bar only.
  final CNavigationBarStyle? style;

  @override
  Widget build(BuildContext context) {
    final count = destinations.length;
    assert(count >= 2 && count <= 5, 'Provide two to five destinations.');
    assert(
      destinations.map((d) => d.value).toSet().length == count,
      'Destination values must be distinct.',
    );
    final selected = destinations.indexWhere((d) => d.value == value);
    assert(selected >= 0, 'The selected destination must be in destinations.');
    final scope = BarScope.of(context);
    final rail = scope?.rail ?? false;
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final accent = colors.tone(CColor.accent);
    final style = theme.resolveStyle(
      CNavigationBarStyle(
        background: scope?.color ?? colors.background,
        foreground: colors.muted,
        activeForeground: accent.softForeground,
        indicator: accent.soft,
        badge: colors.danger,
      ),
      style: this.style,
    );
    final height = destinationHeight(context);
    final tabs = SizedBox(
      height: height * (rail ? count : 1),
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        role: SemanticsRole.tabBar,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth / (rail ? 1 : count);
            final pill = math.min<double>(58, width - 6);
            return SpringBuilder(
              target: selected.toDouble(),
              spring: CSprings.bouncy,
              builder: (context, position, child) => Stack(
                fit: StackFit.expand,
                children: [
                  PositionedDirectional(
                    start: (width - pill) / 2 + (rail ? 0 : position * width),
                    top: 7 + (rail ? position * height : 0),
                    width: pill,
                    height: 32,
                    child: DecoratedBox(
                      decoration: boxShape(
                        color: style.indicator,
                        radius: theme.radii.xl,
                      ),
                    ),
                  ),
                  child!,
                ],
              ),
              child: Flex(
                direction: rail ? Axis.vertical : Axis.horizontal,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, destination) in destinations.indexed)
                    Expanded(
                      child: _Item(
                        key: ValueKey(destination.value),
                        destination: destination,
                        selected: index == selected,
                        style: style,
                        onPressed: () => onChanged(destination.value),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
    if (rail) {
      return DecoratedBox(
        decoration: BoxDecoration(
          color: style.background,
          border: BorderDirectional(
            end: BorderSide(color: colors.separator, width: 0),
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            primary: false,
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: tabs,
          ),
        ),
      );
    }
    return BarSurface(
      overlap: scope?.overlap ?? false,
      bottom: true,
      color: style.background!,
      child: SafeArea(top: false, child: tabs),
    );
  }
}

class _Item extends StatelessWidget {
  const new({
    required this.destination,
    required this.selected,
    required this.style,
    required this.onPressed,
    super.key,
  });

  final CNavigationDestination<dynamic> destination;
  final bool selected;
  final CNavigationBarStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final badge = destination.badge;
    final label = destination.label;
    return CPressable(
      onPressed: onPressed,
      selected: selected,
      button: false,
      semanticLabel:
          destination.semanticLabel ??
          switch (badge) {
            null => label,
            0 => '$label, new',
            _ => '$label, $badge',
          },
      builder: (context, state) => Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        child: ExcludeSemantics(
          child: Padding(
            padding: const EdgeInsets.all(3),
            child: FocusRing(
              visible: state.focus,
              gap: 0,
              radius: theme.radii.lg,
              child: SpringBuilder(
                target: selected ? 1 : 0,
                spring: CSprings.bouncy,
                builder: (context, active, _) {
                  final color = Color.lerp(
                    style.foreground,
                    style.activeForeground,
                    (active + state.hover * .65 + state.press).clamp(0, 1),
                  );
                  return Column(
                    children: [
                      const SizedBox(height: 4),
                      SizedBox(
                        height: 32,
                        child: Center(
                          child: MediaQuery.withNoTextScaling(
                            child: CBadge(
                              count: badge == 0 ? null : badge,
                              visible: badge != null,
                              style: CBadgeStyle(
                                background: style.badge,
                                foreground: CColors.foregroundFor(style.badge!),
                                ring: style.background,
                                ringWidth: 1,
                              ),
                              child: SizedBox(
                                height: 24,
                                // A number needs more room than a dot.
                                width: (badge ?? 0) > 0 ? 34 : 24,
                                child: Center(
                                  child: Transform.scale(
                                    scale: 1 + active * .09 - state.press * .08,
                                    child: IconTheme.merge(
                                      data: IconThemeData(
                                        color: color,
                                        size: 22,
                                      ),
                                      child: selected
                                          ? destination.selectedIcon ??
                                                destination.icon
                                          : destination.icon,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 3),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          label,
                          maxLines: 1,
                          style: theme.typography.xs.semibold.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
