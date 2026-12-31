import 'dart:math' as math;

import 'package:camber/src/components/badge.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/bar_surface.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/widgets.dart';

/// How a [CNavigationBar] sits on the screen.
enum CNavigationBarVariant {
  /// Rests against the bottom edge.
  attached,

  /// A pill with space on all sides.
  floating,
}

/// The look of a [CNavigationBar].
@immutable
class CNavigationBarStyle extends CStyle<CNavigationBarStyle> {
  /// Creates a partial style.
  const new({
    this.bar,
    this.item,
    this.indicator,
    this.badge,
    this.margin,
    this.maxWidth,
  });

  /// The bar itself. Its background is the one of the page by default.
  final CPartStyle? bar;

  /// The icon and label of each destination.
  final CPartStyle? item;

  /// The sliding shape behind the selected icon.
  final CPartStyle? indicator;

  /// Dots and counts.
  final CBadgeStyle? badge;

  /// The space around a [CNavigationBarVariant.floating] bar.
  final EdgeInsetsGeometry? margin;

  /// The width of a [CNavigationBarVariant.floating] bar on wide screens.
  final double? maxWidth;

  @override
  CNavigationBarStyle merge(CNavigationBarStyle closer) => CNavigationBarStyle(
    bar: CPartStyle.merge(bar, closer.bar),
    item: CPartStyle.merge(item, closer.item),
    indicator: CPartStyle.merge(indicator, closer.indicator),
    badge: closer.badge == null
        ? badge
        : badge?.merge(closer.badge!) ?? closer.badge,
    margin: closer.margin ?? margin,
    maxWidth: closer.maxWidth ?? maxWidth,
  );

  @override
  List<Object?> get props => [bar, item, indicator, badge, margin, maxWidth];
}

/// One section of an app, in a [CNavigationBar] or `CSidebar`.
@immutable
class CDestination<T extends Object> {
  /// Creates a destination.
  const new(
    this.label, {
    required this.value,
    required this.icon,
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
///     CDestination('Inbox', value: Section.inbox, icon: mail, badge: 3),
///     CDestination('Saved', value: Section.saved, icon: star),
///   ],
/// );
/// ```
class CNavigationBar<T extends Object> extends StatelessWidget {
  /// Creates a bottom bar. A wide `CScaffold` shows it as a rail.
  const new({
    required this.value,
    required this.onChanged,
    required this.destinations,
    this.variant = CNavigationBarVariant.attached,
    this.style,
    super.key,
  });

  /// The selected destination.
  final T value;

  /// Also called on reselect. A `CScaffold` then scrolls its page to the top
  /// by itself.
  final ValueChanged<T> onChanged;

  /// The sections in reading order, each with a distinct value.
  final List<CDestination<T>> destinations;

  /// Whether the bar rests against the bottom edge or floats as a pill.
  final CNavigationBarVariant variant;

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
    final floating = !rail && variant == CNavigationBarVariant.floating;
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final accent = colors.tone(CColor.accent);
    final page = scope?.color;
    final style = theme.style(
      CNavigationBarStyle(
        bar: floating
            ? const CPartStyle(
                background: CColor.overlay,
                border: CBorder(CColor.border),
                shadow: CShadow.overlay,
                radius: CRadius.full,
              )
            : CPartStyle(
                background: page == null ? CColor.background : .from(page),
              ),
        item: .new(
          foreground: .muted,
          text: theme.text.xs.semibold,
          selected: .new(foreground: .from(accent.softForeground)),
        ),
        indicator: .new(background: .from(accent.soft), radius: .lg),
        badge: const CBadgeStyle(background: CColor.danger),
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        maxWidth: 420,
      ),
      this.style,
    );
    final background = style.bar!.background!.of(context);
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
            final pill = math.max<double>(0, math.min<double>(58, width - 6));
            return CSpringBuilder(
              target: selected.toDouble(),
              spring: CSpring.pop,
              builder: (context, position, child) => Stack(
                fit: StackFit.expand,
                children: [
                  PositionedDirectional(
                    start: (width - pill) / 2 + (rail ? 0 : position * width),
                    top: 7 + (rail ? position * height : 0),
                    width: pill,
                    height: 32,
                    child: CSurface(style: style.indicator!),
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
                        onPressed: () {
                          if (index == selected) scope?.scrollToTop?.call();
                          onChanged(destination.value);
                        },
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
          color: background,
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
    if (floating) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: style.margin!,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: style.maxWidth!),
              child: CSurface(
                style: style.bar!,
                clip: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: tabs,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return BarSurface(
      overlap: scope?.overlap ?? false,
      bottom: true,
      color: background,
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

  final CDestination<Object> destination;
  final bool selected;
  final CNavigationBarStyle style;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final badge = destination.badge;
    final label = destination.label;
    return CPressable(
      haptic: selected ? CHaptic.none : CHaptic.selection,
      onPressed: onPressed,
      selected: selected,
      button: false,
      semanticLabel:
          destination.semanticLabel ??
          switch (badge) {
            null => label,
            0 => '$label, ${CLabels.of(context).newItems}',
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
              radius: theme.radius * .5,
              child: CSpringBuilder(
                target: selected ? 1 : 0,
                spring: CSpring.pop,
                builder: (context, active, _) {
                  final color = CLook.resolve(
                    style.item!,
                    theme,
                    CPressState(
                      selected: (active + state.hover * .65 + state.press)
                          .clamp(0, 1),
                    ),
                  ).foreground;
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
                                border: CBorder(style.bar!.background!),
                              ).merge(style.badge!),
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
                          style: style.item!.text!.copyWith(color: color),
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
