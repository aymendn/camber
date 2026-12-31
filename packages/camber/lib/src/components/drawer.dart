import 'dart:math' as math;

import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/barrier_route.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart' show CSide;
import 'package:camber/src/primitives/spring_route.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/title_row.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CDrawer].
@immutable
class CDrawerStyle extends CStyle<CDrawerStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.title,
    this.description,
    this.barrier,
    this.width,
  });

  /// The panel itself. Its radius is for the corners away from the edge of the
  /// screen.
  final CPartStyle? panel;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// The color over the page behind. Set it in the theme, because it is there
  /// before the drawer is.
  final CColor? barrier;

  /// The width, if the screen is wide enough. A part of the page always stays
  /// visible.
  final double? width;

  @override
  CDrawerStyle merge(CDrawerStyle closer) => CDrawerStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    barrier: closer.barrier ?? barrier,
    width: closer.width ?? width,
  );

  @override
  List<Object?> get props => [panel, title, description, barrier, width];
}

class _DrawerRoute<T> extends PopupRoute<T>
    with SpringRoute<T>, BarrierRoute<T> {
  new({
    required this.builder,
    required this.side,
    required this.dismissible,
    required this.draggable,
    required this.style,
    required this.motion,
    required this.themes,
    required this.barrierLabel,
    super.settings,
  });

  final WidgetBuilder builder;
  final CSide side;
  @override
  final bool dismissible;
  final bool draggable;
  final CDrawerStyle? style;
  final CapturedThemes themes;

  @override
  final CMotion motion;

  @override
  final String barrierLabel;

  @override
  bool get barrierDismissible => dismissible;

  // Drawn below instead, where it can follow the theme.
  @override
  Color? get barrierColor => null;

  @override
  Duration get transitionDuration => const Duration(milliseconds: 400);

  @override
  CSpring get spring => MediaQuery.disableAnimationsOf(navigator!.context)
      ? CSpring.none
      : CSpring.move;

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => themes.wrap(
    _DrawerScope(
      side: side,
      style: style,
      dismissible: dismissible,
      child: _DrawerFrame(
        route: this,
        child: Builder(builder: builder),
      ),
    ),
  );

  void drag(double delta) {
    if (isCurrent) controller!.value += delta;
  }

  void letGo(double velocity) {
    if (!isCurrent) return;
    releaseVelocity = velocity;
    final stays = velocity.abs() > 1 ? velocity > 0 : controller!.value > .5;
    if (stays || !close()) {
      controller!.animateWith(createSimulation(forward: true)!);
    }
  }
}

/// Internal. The side of the drawer around [context], or null outside of one.
CSide? drawerSideOf(BuildContext context) =>
    context.dependOnInheritedWidgetOfExactType<_DrawerScope>()?.side;

class _DrawerScope extends InheritedWidget {
  const new({
    required this.side,
    required this.style,
    required this.dismissible,
    required super.child,
  });

  final CSide side;
  final CDrawerStyle? style;
  final bool dismissible;

  @override
  bool updateShouldNotify(_DrawerScope oldWidget) =>
      side != oldWidget.side || style != oldWidget.style;
}

/// Puts the panel at its side, and lets it be dragged away.
class _DrawerFrame extends StatefulWidget {
  const new({required this.route, required this.child});

  final _DrawerRoute<dynamic> route;
  final Widget child;

  @override
  State<_DrawerFrame> createState() => _DrawerFrameState();
}

class _DrawerFrameState extends State<_DrawerFrame> {
  final GlobalKey _panel = GlobalKey();

  /// Turns pixels into panel widths, positive for opening.
  double _toWidths(double pixels) {
    final width = _panel.currentContext!.size!.width;
    final left =
        (widget.route.side == CSide.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    return pixels / math.max(1, width) * (left ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final route = widget.route;
    final start = route.side == CSide.start;
    final drags = route.draggable && route.dismissible;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: FadeTransition(
            opacity: route.animation!,
            child: ColoredBox(
              color: CTheme.of(context)
                  .style(
                    const CDrawerStyle(barrier: CColor.backdrop),
                    route.style,
                  )
                  .barrier!
                  .of(context),
            ),
          ),
        ),
        Align(
          alignment: start
              ? AlignmentDirectional.centerStart
              : AlignmentDirectional.centerEnd,
          child: SlideTransition(
            textDirection: Directionality.of(context),
            position: route.animation!.drive(
              Tween(
                // A little further, so that the shadow is gone too.
                begin: Offset(start ? -1.1 : 1.1, 0),
                end: Offset.zero,
              ),
            ),
            child: GestureDetector(
              key: _panel,
              behavior: HitTestBehavior.opaque,
              onHorizontalDragUpdate: !drags
                  ? null
                  : (details) =>
                        route.drag(_toWidths(details.primaryDelta ?? 0)),
              onHorizontalDragEnd: !drags
                  ? null
                  : (details) =>
                        route.letGo(_toWidths(details.primaryVelocity ?? 0)),
              onHorizontalDragCancel: !drags
                  ? null
                  : () {
                      if (route.animation!.value < 1) route.letGo(0);
                    },
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                child: widget.child,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A panel from the side of the screen, for navigation or filters.
///
/// ```dart
/// CDrawer.show<void>(
///   context,
///   builder: (context) => CDrawer(
///     title: 'Filters',
///     actions: [CButton('Show 24 results', onPressed: apply)],
///     child: const Filters(),
///   ),
/// );
/// ```
///
/// It can be dragged back to its side. On phones, a `CSheet` is usually easier
/// to reach.
class CDrawer extends StatelessWidget {
  /// Creates the content. Open it with [show].
  const new({
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.closeButton,
    this.childScrolls = false,
    this.style,
    super.key,
  });

  /// Opens a drawer and returns what it is popped with.
  ///
  /// The [side] is `.start` or `.end`, and follows the reading direction. The
  /// [builder] can return a [CDrawer], a `CSidebar` or anything else with a
  /// width.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    CSide side = CSide.start,
    bool dismissible = true,
    bool draggable = true,
    bool useRootNavigator = true,
    CDrawerStyle? style,
    RouteSettings? routeSettings,
  }) {
    assert(
      side == CSide.start || side == CSide.end,
      'A drawer comes from the start or the end. Use CSheet for the bottom.',
    );
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    return navigator.push(
      _DrawerRoute<T>(
        builder: builder,
        side: side,
        dismissible: dismissible,
        draggable: draggable,
        style: style,
        barrierLabel: CLabels.of(context).dismiss,
        motion: motionOf(context),
        themes: InheritedTheme.capture(from: context, to: navigator.context),
        settings: routeSettings,
      ),
    );
  }

  /// What the drawer is about.
  final String? title;

  /// More detail.
  final String? description;

  /// Any other content. It scrolls if it doesn't fit.
  final Widget? child;

  /// Buttons at the bottom, from top to bottom. They fill the width.
  final List<Widget> actions;

  /// Whether to show a button that closes the drawer. By default, there is one
  /// if the drawer is dismissible.
  final bool? closeButton;

  /// Whether [child] scrolls by itself, such as a [ListView]. It then goes up
  /// to the edges of the drawer.
  final bool childScrolls;

  /// Changes the look of this drawer only.
  final CDrawerStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final scope = context.dependOnInheritedWidgetOfExactType<_DrawerScope>();
    final style = theme.style(
      CDrawerStyle(
        panel: .new(
          background: .overlay,
          foreground: .foreground,
          shadow: .overlay,
          radius: .lg,
          padding: const .all(20),
          text: theme.text.base,
        ),
        title: theme.text.lg.medium,
        description: theme.text.base.copyWith(color: theme.colors.muted),
        width: 340,
      ),
      this.style,
      const [],
      scope?.style,
    );
    final side = scope?.side ?? CSide.start;
    final closeButton = this.closeButton ?? scope?.dismissible ?? true;
    final atLeft =
        (side == CSide.start) ==
        (Directionality.of(context) == TextDirection.ltr);
    // A notch on that side makes the panel wider, not its content narrower.
    final media = MediaQuery.of(context);
    final notch = atLeft ? media.padding.left : media.padding.right;
    final corner = theme.corner(style.panel!.radius ?? CRadius.none);
    final panel = CPartStyle.merge(
      withoutPadding(style.panel!),
      CPartStyle(
        radius: side == CSide.start
            ? .only(topEnd: corner, bottomEnd: corner)
            : .only(topStart: corner, bottomStart: corner),
      ),
    )!;
    final padding = (style.panel!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final title = this.title;
    final description = this.description;
    final child = this.child;
    final heading = title == null && description == null
        ? const SizedBox.shrink()
        : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (title != null) Text(title, style: style.title),
              if (description != null)
                Text(description, style: style.description),
            ],
          );
    final hasHeader = title != null || description != null || closeButton;
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.max(
          0,
          math.min(style.width! + notch, media.size.width - 48),
        ),
        minHeight: double.infinity,
      ),
      child: CSurface(
        style: panel,
        child: SafeArea(
          left: atLeft,
          right: !atLeft,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (hasHeader)
                  Padding(
                    padding: padding.copyWith(bottom: 12),
                    child: closeButton
                        ? TitleRow(
                            title: heading,
                            end: FieldAction(
                              glyph: Glyph.close,
                              label: CLabels.of(context).close,
                              onPressed: () => closeModal(context),
                            ),
                          )
                        : heading,
                  ),
                Expanded(
                  child: child == null
                      ? const SizedBox.shrink()
                      : childScrolls
                      ? child
                      : SingleChildScrollView(
                          padding: padding.copyWith(top: hasHeader ? 4 : null),
                          child: child,
                        ),
                ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: padding.copyWith(top: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: actions,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
