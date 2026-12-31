import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/step_flow.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/barrier_route.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/modal_presets.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/sheet_layout.dart';
import 'package:camber/src/primitives/sheet_motion.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How a sheet sits on the screen.
enum CSheetVariant {
  /// Grows out of the bottom edge.
  attached,

  /// A card with space on all sides.
  floating,
}

/// What a sheet does to the page behind it.
enum CSheetBarrier {
  /// Darkens it.
  dim,

  /// Blurs it.
  blur,

  /// Nothing. The page stays visible and usable, like a map behind its details.
  none,
}

/// The look of a [CSheet], or of any other sheet.
@immutable
class CSheetStyle extends CStyle<CSheetStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.grabber,
    this.title,
    this.description,
    this.barrier,
    this.margin,
    this.maxWidth,
    this.variants,
  });

  /// The sheet itself. Its padding goes around the content of a [CSheet].
  final CPartStyle? panel;

  /// The handle at the top.
  final CPartStyle? grabber;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// The color over the page behind.
  final CColor? barrier;

  /// The space around a [CSheetVariant.floating] sheet.
  final double? margin;

  /// The width on large screens.
  final double? maxWidth;

  /// More changes for one variant.
  final Map<CSheetVariant, CSheetStyle>? variants;

  @override
  CSheetStyle merge(CSheetStyle closer) => CSheetStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    grabber: CPartStyle.merge(grabber, closer.grabber),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    barrier: closer.barrier ?? barrier,
    margin: closer.margin ?? margin,
    maxWidth: closer.maxWidth ?? maxWidth,
    variants: mergeStyles(variants, closer.variants),
  );

  @override
  CSheetStyle select(List<Enum> when) {
    final part = when.isEmpty ? null : variants?[when.first];
    return part == null ? this : merge(part);
  }

  @override
  List<Object?> get props => [
    panel,
    grabber,
    title,
    description,
    barrier,
    margin,
    maxWidth,
    variants,
  ];
}

/// Moves an open sheet, and tells where it is.
///
/// It notifies on every frame the sheet moves, so that other things can move
/// along with it:
///
/// ```dart
/// final sheet = CSheetController.of(context);
/// ListenableBuilder(
///   listenable: sheet,
///   builder: (context, child) =>
///       Opacity(opacity: sheet.progress, child: child),
///   child: closeIcon,
/// );
/// ```
class CSheetController extends ChangeNotifier {
  SheetMotion? _motion;
  CSheetRoute<dynamic>? _route;

  /// The controller of the sheet around [context].
  ///
  /// Every sheet has one, whether or not you passed one to it.
  static CSheetController of(BuildContext context) =>
      _SheetScope.of(context).controller;

  /// Whether a sheet is using this controller.
  bool get isAttached => _motion != null;

  /// The index of the detent the sheet rests at, or is heading to.
  int get detent => _motion?.detent ?? -1;

  /// The visible height, in logical pixels.
  double get height => _motion?.extent ?? 0;

  /// How open the sheet is, from 0 when off screen to 1 at its smallest detent.
  double get progress => _motion?.progress ?? 0;

  /// The detent as a continuous value: 0.5 is halfway between the first two,
  /// and -1 is off screen.
  double get position => _motion?.position ?? -1;

  /// Moves the sheet to one of its detents.
  void animateTo(int detent) {
    final motion = _motion;
    assert(motion != null, 'This controller is not attached to a sheet.');
    final last = (_route?.detents.length ?? 1) - 1;
    motion?.settle(detent.clamp(0, last));
  }

  /// Closes the sheet, unless a [PopScope] in it keeps it open.
  void close() => _route?.close();

  @override
  void dispose() {
    // The page that owns it may be gone before the sheet has closed.
    _motion?.removeListener(notifyListeners);
    _motion = null;
    _route = null;
    super.dispose();
  }

  void _attach(SheetMotion motion, CSheetRoute<dynamic> route) {
    _route = route;
    _motion?.removeListener(notifyListeners);
    _motion = motion..addListener(notifyListeners);
  }

  void _detach(SheetMotion motion) {
    motion.removeListener(notifyListeners);
    if (_motion != motion) return;
    _motion = null;
    _route = null;
  }
}

/// The route behind [CSheet.show], for pushing a sheet on a navigator yourself.
///
/// Sheets stack: one opened from another covers it, and closing it brings the
/// other one back. To close all of them:
///
/// ```dart
/// Navigator.popUntil(context, (route) => route is! CSheetRoute);
/// ```
class CSheetRoute<T> extends PopupRoute<T> with BarrierRoute<T> {
  /// Creates a route.
  new({
    required this.builder,
    this.detents = const [.fit],
    this.initialDetent = 0,
    this.variant = CSheetVariant.attached,
    this.barrier = CSheetBarrier.dim,
    this.dismissible = true,
    this.draggable = true,
    bool? grabber,
    this.sheetController,
    this.onDetentChanged,
    this.style,
    this.capturedThemes,
    this.motion,
    super.settings,
  }) : grabber = grabber ?? draggable,
       assert(detents.isNotEmpty, 'A sheet needs at least one detent.'),
       assert(
         initialDetent >= 0 && initialDetent < detents.length,
         'initialDetent is not one of the detents.',
       );

  /// Builds the content, usually a [CSheet]. Any other widget works too.
  ///
  /// A vertical list in it moves together with the sheet, as long as it doesn't
  /// have a [ScrollController] of its own.
  final WidgetBuilder builder;

  /// The heights the sheet can rest at, smallest first.
  final List<CDetent> detents;

  /// The index of the detent to open at.
  final int initialDetent;

  /// How the sheet sits on the screen.
  final CSheetVariant variant;

  /// What the sheet does to the page behind it.
  final CSheetBarrier barrier;

  /// Whether the user can close the sheet: by dragging it down, tapping outside
  /// or going back. [Navigator.pop] always works.
  @override
  final bool dismissible;

  /// Whether the user can drag the sheet.
  final bool draggable;

  /// Whether to show the handle at the top. By default, if the sheet is
  /// [draggable].
  final bool grabber;

  /// Moves the sheet while it is open.
  final CSheetController? sheetController;

  /// Called with the index of the detent the sheet moves on to.
  final ValueChanged<int>? onDetentChanged;

  /// Changes the look of this sheet only.
  final CSheetStyle? style;

  /// The themes to use inside, from [InheritedTheme.capture].
  final CapturedThemes? capturedThemes;

  /// How the sheet moves. [CSheet.show] passes the motion of the theme at its
  /// context. Null uses the one around the navigator.
  final CMotion? motion;

  CHaptics _haptics = CHaptics.auto;
  late final SheetMotion _motion;
  late final CSheetController _controller =
      sheetController ?? CSheetController();
  double _exitVelocity = 0;

  @override
  Color? get barrierColor => null;

  @override
  String? get barrierLabel => null;

  @override
  bool get barrierDismissible => dismissible;

  /// Only the clock behind [animation]. The sheet itself moves with springs.
  @override
  Duration get transitionDuration => const Duration(milliseconds: 250);

  @override
  bool canTransitionTo(TransitionRoute<dynamic> nextRoute) =>
      nextRoute is CSheetRoute;

  @override
  bool canTransitionFrom(TransitionRoute<dynamic> previousRoute) =>
      previousRoute is CSheetRoute;

  @override
  void install() {
    _motion = SheetMotion(
      vsync: navigator!,
      detent: initialDetent,
      dismissible: dismissible,
      draggable: draggable,
      still: MediaQuery.maybeDisableAnimationsOf(navigator!.context) ?? false,
      spring: CSpring.move.resolve(motion ?? motionOf(navigator!.context)),
      onDetentChanged: (index) {
        _haptics.play(CHaptic.selection);
        onDetentChanged?.call(index);
      },
      onDismiss: _dismiss,
    );
    _controller._attach(_motion, this);
    super.install();
  }

  @override
  Animation<double> createAnimation() {
    final clock = super.createAnimation();
    return _motion.still ? clock : _SheetAnimation(clock, _motion);
  }

  @override
  Simulation? createSimulation({required bool forward}) =>
      forward || _motion.still ? null : _motion.close(_exitVelocity);

  @override
  void dispose() {
    _controller._detach(_motion);
    if (sheetController == null) _controller.dispose();
    super.dispose();
    _motion.dispose();
  }

  bool _dismiss(double velocity) {
    if (popDisposition == RoutePopDisposition.doNotPop) {
      // Lets a PopScope in the sheet know, for example to ask for confirmation.
      navigator!.maybePop();
      return false;
    }
    _exitVelocity = velocity;
    navigator!.pop();
    return true;
  }

  Widget _themed(Widget child) => capturedThemes?.wrap(child) ?? child;

  @override
  Widget buildModalBarrier() => barrier == CSheetBarrier.none
      ? const SizedBox.shrink()
      : guardBarrier(_themed(_Barrier(route: this)));

  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
  ) => _themed(_Surface(route: this));

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (_motion.still) return FadeTransition(opacity: animation, child: child);
    // Another sheet on top pushes this one back, just enough to see its edge.
    final covered = secondaryAnimation.value;
    const shrink = .06;
    return Transform(
      alignment: Alignment.bottomCenter,
      transform: Matrix4.translationValues(
        0,
        -covered * (_motion.extent * shrink + 10),
        0,
      )..scaleByDouble(1 - covered * shrink, 1 - covered * shrink, 1, 1),
      child: child,
    );
  }
}

/// Reports how open the sheet is, with the status of the route.
class _SheetAnimation extends Animation<double> {
  const new(this.clock, this.motion);

  final Animation<double> clock;
  final SheetMotion motion;

  @override
  double get value => motion.progress;

  @override
  AnimationStatus get status => clock.status;

  @override
  void addListener(VoidCallback listener) => motion.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => motion.removeListener(listener);

  @override
  void addStatusListener(AnimationStatusListener listener) =>
      clock.addStatusListener(listener);

  @override
  void removeStatusListener(AnimationStatusListener listener) =>
      clock.removeStatusListener(listener);
}

class _SheetScope extends InheritedWidget {
  const new({required this.route, required this.style, required super.child});

  final CSheetRoute<dynamic> route;
  final CSheetStyle style;

  CSheetController get controller => route._controller;

  static _SheetScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<_SheetScope>();
    if (scope != null) return scope;
    throw FlutterError(
      'There is no sheet around this widget.\n'
      'Show it with CSheet.show, and use the context of its builder.',
    );
  }

  @override
  bool updateShouldNotify(_SheetScope oldWidget) =>
      route != oldWidget.route || style != oldWidget.style;
}

CSheetStyle _resolveStyle(BuildContext context, CSheetRoute<dynamic> route) {
  final theme = CTheme.of(context);
  final blur = route.barrier == CSheetBarrier.blur;
  return theme.style(
    CSheetStyle(
      panel: const .new(
        background: .overlay,
        foreground: .foreground,
        shadow: .overlay,
        radius: .xl,
        padding: .all(20),
      ),
      grabber: .new(
        background: CColor.foreground.withOpacity(.22),
        radius: .full,
        size: const Size(36, 5),
        hovered: .new(background: CColor.foreground.withOpacity(.42)),
      ),
      title: theme.text.lg.medium,
      description: theme.text.base.copyWith(color: theme.colors.muted),
      barrier: blur ? CColor.backdrop.withOpacity(.4) : CColor.backdrop,
      margin: 12,
      maxWidth: 560,
    ),
    route.style,
    [route.variant],
  );
}

class _Barrier extends StatelessWidget {
  const new({required this.route});

  final CSheetRoute<dynamic> route;

  @override
  Widget build(BuildContext context) {
    final color = _resolveStyle(context, route).barrier!.of(context);
    final open = route.animation!;
    final covered = route.secondaryAnimation!;
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: AnimatedBuilder(
            animation: Listenable.merge([open, covered]),
            builder: (context, _) {
              // A sheet on top brings its own, and two would be too dark.
              final amount = open.value * (1 - covered.value);
              final tint = ColoredBox(
                color: color.withValues(alpha: color.a * amount),
              );
              if (route.barrier != CSheetBarrier.blur || open.value == 0) {
                return tint;
              }
              return BackdropFilter(
                filter: ui.ImageFilter.blur(
                  sigmaX: 14 * open.value,
                  sigmaY: 14 * open.value,
                ),
                child: tint,
              );
            },
          ),
        ),
        ModalBarrier(
          dismissible: route.dismissible,
          semanticsLabel: CLabels.of(context).dismiss,
        ),
      ],
    );
  }
}

/// The sheet itself, around whatever content it has.
class _Surface extends StatefulWidget {
  const new({required this.route});

  final CSheetRoute<dynamic> route;

  @override
  State<_Surface> createState() => _SurfaceState();
}

class _SurfaceState extends State<_Surface> {
  late final CSheetRoute<dynamic> _route = widget.route;
  late final SheetMotion _motion = _route._motion;
  late final _scroll = SheetScrollController(_motion);

  /// Kept, so that the keyboard doesn't rebuild the content as it moves.
  late final Widget _content = PrimaryScrollController(
    controller: _scroll,
    automaticallyInheritForPlatforms: TargetPlatform.values.toSet(),
    child: SheetMeasureScope(
      measures: detentsMeasure(_route.detents),
      child: Builder(builder: _route.builder),
    ),
  );

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    _route._haptics = theme.haptics;
    final style = _resolveStyle(context, _route);
    final media = MediaQuery.of(context);
    final floating = _route.variant == CSheetVariant.floating;
    final margin = floating ? style.margin! : 0.0;
    final panel = style.panel!;
    final look = CLook.resolve(panel, theme);
    final corners = panel.radius!.resolve(theme.radius);

    return _SheetScope(
      route: _route,
      style: style,
      child: SheetLayout(
        motion: _motion,
        detents: _route.detents,
        topGap: math.max(media.viewPadding.top + 10, 28),
        keyboard: media.viewInsets.bottom,
        margin: margin,
        maxWidth: style.maxWidth!,
        child: Semantics(
          scopesRoute: true,
          explicitChildNodes: true,
          onDismiss: _route.dismissible
              ? () => Navigator.maybePop(context)
              : null,
          child: RawGestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            gestures: {
              if (_route.draggable)
                SheetDragRecognizer:
                    GestureRecognizerFactoryWithHandlers<SheetDragRecognizer>(
                      SheetDragRecognizer.new,
                      (recognizer) => recognizer
                        ..onUpdate = ((details) =>
                            _motion.dragBy(-(details.primaryDelta ?? 0)))
                        ..onEnd = ((details) =>
                            _motion.endDrag(-(details.primaryVelocity ?? 0)))
                        ..onCancel = () => _motion.endDrag(0),
                    ),
            },
            child: Stack(
              fit: StackFit.passthrough,
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  // Goes on below the screen, for when the sheet is pulled up
                  // or the keyboard is translucent.
                  bottom: floating ? 0 : -media.size.height,
                  child: DecoratedBox(decoration: look.decoration(corners)),
                ),
                RepaintBoundary(
                  child: ClipRSuperellipse(
                    borderRadius: floating
                        ? corners
                        : BorderRadius.vertical(top: corners.topLeft),
                    child: MediaQuery(
                      data: media
                          .removeViewInsets(removeBottom: true)
                          .copyWith(
                            padding: media.padding.copyWith(
                              top: 0,
                              bottom: math.max(
                                0,
                                media.padding.bottom - margin,
                              ),
                            ),
                          ),
                      child: DefaultTextStyle(
                        style: theme.text.base
                            .merge(panel.text)
                            .copyWith(color: look.foreground),
                        child: IconTheme.merge(
                          data: IconThemeData(color: look.foreground, size: 20),
                          child: _content,
                        ),
                      ),
                    ),
                  ),
                ),
                if (_route.grabber)
                  Positioned(
                    top: 0,
                    left: 0,
                    right: 0,
                    // Would peek out from behind a sheet on top.
                    child: FadeTransition(
                      opacity: ReverseAnimation(_route.secondaryAnimation!),
                      child: Center(child: _Grabber(route: _route)),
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

/// The handle. With several detents, pressing it moves on to the next one.
class _Grabber extends StatelessWidget {
  const new({required this.route});

  final CSheetRoute<dynamic> route;

  @override
  Widget build(BuildContext context) {
    final style = _resolveStyle(context, route).grabber!;
    const padding = EdgeInsets.fromLTRB(16, 8, 16, 11);
    final count = route.detents.length;
    if (count == 1) {
      return Padding(
        padding: padding,
        child: CSurface(style: style),
      );
    }
    return CPressable(
      semanticLabel: CLabels.of(context).resize,
      onPressed: () => route._motion.settle((route._motion.detent + 1) % count),
      builder: (context, state) => Padding(
        padding: padding,
        child: CSurface(style: style, state: state),
      ),
    );
  }
}

/// A panel from the bottom of the screen, with a header, a body and actions.
///
/// ```dart
/// final update = await CSheet.show<bool>(
///   context,
///   builder: (context) => CSheet(
///     title: 'Keep yourself safe',
///     description: 'Update to the latest version.',
///     actions: [
///       CButton('Update now', onPressed: () => Navigator.pop(context, true)),
///     ],
///   ),
/// );
/// ```
///
/// The header and the actions stay in place while the body scrolls.
class CSheet extends StatelessWidget {
  /// Creates the content. Open it with [show].
  const new({
    this.leading,
    this.title,
    this.description,
    this.header,
    this.child,
    this.actions = const [],
    this.centered = false,
    this.closeButton = false,
    this.childScrolls = false,
    this.childPadding,
    super.key,
  }) : assert(child != null || !childScrolls, 'There is no child to scroll.');

  /// Switches between complete sheets on the same route.
  ///
  /// Change [step] to move forward or back. Pages retain their state by
  /// default. Use stable positions in [pages] for the lifetime of the route.
  static Widget pages({
    required int step,
    required List<CSheet> pages,
    bool keepAlive = true,
    Key? key,
  }) => CStepFlow(
    key: key,
    step: step,
    keepAlive: keepAlive,
    alignment: Alignment.bottomCenter,
    children: pages,
  );

  /// Opens a sheet and returns what it is popped with.
  ///
  /// It uses the theme at [context], including the parts of it that a [CTheme]
  /// changes, and follows it while the sheet is open. The [builder] can return
  /// a [CSheet] or anything else. See [CSheetRoute] for the options.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    List<CDetent> detents = const [.fit],
    int initialDetent = 0,
    CSheetVariant variant = CSheetVariant.attached,
    CSheetBarrier barrier = CSheetBarrier.dim,
    bool dismissible = true,
    bool draggable = true,
    bool? grabber,
    CSheetController? controller,
    ValueChanged<int>? onDetentChanged,
    bool useRootNavigator = true,
    CSheetStyle? style,
    RouteSettings? routeSettings,
  }) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    return navigator.push(
      CSheetRoute<T>(
        builder: builder,
        detents: detents,
        initialDetent: initialDetent,
        variant: variant,
        barrier: barrier,
        dismissible: dismissible,
        draggable: draggable,
        grabber: grabber,
        sheetController: controller,
        onDetentChanged: onDetentChanged,
        style: style,
        motion: motionOf(context),
        capturedThemes: InheritedTheme.capture(
          from: context,
          to: navigator.context,
        ),
        settings: routeSettings,
      ),
    );
  }

  /// Asks something in a sheet, and returns whether the user agreed.
  ///
  /// Pass [onConfirm] to run work before closing. While it runs, the confirm
  /// button shows a spinner, cancel is disabled and the sheet can't be
  /// dismissed.
  ///
  /// ```dart
  /// final deleted = await CSheet.confirm(
  ///   context,
  ///   title: 'Delete this item?',
  ///   description: 'You can not undo this.',
  ///   confirm: 'Delete',
  ///   color: .danger,
  ///   onConfirm: deleteItem,
  /// );
  /// ```
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? description,
    Widget? leading,
    String? confirm,
    String? cancel,
    CColor? color,
    bool centered = false,
    FutureOr<void> Function()? onConfirm,
    CSheetVariant variant = CSheetVariant.attached,
    CSheetBarrier barrier = CSheetBarrier.dim,
    bool dismissible = true,
    bool draggable = true,
    bool? grabber,
    bool useRootNavigator = true,
    CSheetStyle? style,
    RouteSettings? routeSettings,
  }) async {
    final agreed = await show<bool>(
      context,
      variant: variant,
      barrier: barrier,
      dismissible: dismissible,
      draggable: draggable,
      grabber: grabber,
      useRootNavigator: useRootNavigator,
      style: style,
      routeSettings: routeSettings,
      builder: (context) => AsyncModal<bool>(
        onConfirm: onConfirm,
        result: true,
        builder:
            (context, {required busy, required onAgree, required onDismiss}) =>
                CSheet(
                  leading: leading,
                  title: title,
                  description: description,
                  centered: centered,
                  actions: [
                    CButton(
                      confirm ?? CLabels.of(context).ok,
                      color: color,
                      loading: busy,
                      onPressed: onAgree,
                    ),
                    CButton(
                      cancel ?? CLabels.of(context).cancel,
                      variant: CVariant.soft,
                      onPressed: onDismiss == null
                          ? null
                          : () => Navigator.pop(context, false),
                    ),
                  ],
                ),
      ),
    );
    return agreed ?? false;
  }

  /// Shows the result of an action in a sheet, with a tinted badge and one
  /// button.
  ///
  /// ```dart
  /// await CSheet.status(
  ///   context,
  ///   title: 'Booking confirmed',
  ///   description: 'We sent a confirmation to your email.',
  ///   color: .success,
  /// );
  /// ```
  static Future<void> status(
    BuildContext context, {
    required String title,
    String? description,
    CColor color = CColor.neutral,
    Widget? leading,
    String? confirm,
    FutureOr<void> Function()? onConfirm,
    bool centered = true,
    CSheetVariant variant = CSheetVariant.attached,
    CSheetBarrier barrier = CSheetBarrier.dim,
    bool dismissible = true,
    bool draggable = true,
    bool? grabber,
    bool useRootNavigator = true,
    CSheetStyle? style,
    RouteSettings? routeSettings,
  }) => show<void>(
    context,
    variant: variant,
    barrier: barrier,
    dismissible: dismissible,
    draggable: draggable,
    grabber: grabber,
    useRootNavigator: useRootNavigator,
    style: style,
    routeSettings: routeSettings,
    builder: (context) => AsyncModal<void>(
      onConfirm: onConfirm,
      result: null,
      builder:
          (context, {required busy, required onAgree, required onDismiss}) =>
              CSheet(
                leading: leading ?? statusBadge(color),
                title: title,
                description: description,
                centered: centered,
                actions: [
                  CButton(
                    confirm ?? CLabels.of(context).ok,
                    color: color == CColor.danger ? CColor.danger : null,
                    loading: busy,
                    onPressed: onAgree,
                  ),
                ],
              ),
    ),
  );

  /// Shown above the title, usually a large icon.
  final Widget? leading;

  /// What the sheet is about.
  final String? title;

  /// More detail.
  final String? description;

  /// Anything else that stays in place above the body, such as a search field.
  final Widget? header;

  /// Any other content. It scrolls if it doesn't fit.
  final Widget? child;

  /// Buttons, from top to bottom. They fill the width.
  final List<Widget> actions;

  /// Whether to center the icon, title and description.
  final bool centered;

  /// Whether to show a button that closes the sheet.
  final bool closeButton;

  /// Whether [child] scrolls by itself, such as a [ListView].
  ///
  /// It then gets all the space, up to the edges of the sheet.
  final bool childScrolls;

  /// The space around [child], unless it scrolls by itself. By default, it
  /// lines up with the title.
  final EdgeInsetsGeometry? childPadding;

  @override
  Widget build(BuildContext context) {
    final scope = _SheetScope.of(context);
    final media = MediaQuery.of(context);
    final padding = (scope.style.panel!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final safe = media.padding.bottom;
    // Clears the home indicator without doubling the space.
    final bottom = safe == 0
        ? padding.bottom
        : math.max(padding.bottom, safe + 8);
    final child = this.child;
    final hasHeader =
        leading != null ||
        title != null ||
        description != null ||
        this.header != null ||
        closeButton;
    final hasActions = actions.isNotEmpty;
    final top = padding.top + (scope.route.grabber ? 8 : 0);

    Widget? header;
    if (hasHeader) {
      header = Padding(
        padding: padding.copyWith(
          top: top,
          bottom: child != null
              ? 16
              : hasActions
              ? 28
              : bottom,
        ),
        child: _header(context, scope.style),
      );
    }

    // On a phone on its side, a header that stays would leave no room.
    final short = media.size.height < 480 && !childScrolls;
    final headerScrolls = child == null || short;
    final insets = EdgeInsets.only(
      top: hasHeader ? 0 : top,
      bottom: hasActions ? 0 : bottom,
    );
    Widget? content;
    if (childScrolls) {
      content = MediaQuery(
        // Lists turn this into padding, and scroll below it.
        data: media.copyWith(padding: insets),
        child: child ?? const SizedBox(),
      );
    } else if (child != null) {
      content = Padding(
        padding: insets.add(
          childPadding ??
              EdgeInsets.only(left: padding.left, right: padding.right),
        ),
        child: child,
      );
    }
    final body = _ScrollEdges(
      top: hasHeader && !headerScrolls,
      bottom: hasActions,
      child: childScrolls
          ? content!
          : SingleChildScrollView(
              primary: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [if (headerScrolls) ?header, ?content],
              ),
            ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!headerScrolls) ?header,
              Flexible(
                child: headerScrolls
                    ? body
                    : SheetBody(motion: scope.route._motion, child: body),
              ),
            ],
          ),
        ),
        if (hasActions)
          Padding(
            padding: padding.copyWith(
              top: child != null
                  ? 16
                  : hasHeader
                  ? 0
                  : top,
              bottom: bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: actions,
            ),
          ),
      ],
    );
  }

  Widget _header(BuildContext context, CSheetStyle style) {
    final leading = this.leading;
    final title = this.title;
    final description = this.description;
    final align = centered ? TextAlign.center : TextAlign.start;
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        if (leading != null)
          Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 20),
            child: leading,
          ),
        if (title != null)
          Semantics(
            header: true,
            namesRoute: true,
            child: Text(title, style: style.title, textAlign: align),
          ),
        if (description != null)
          Padding(
            padding: EdgeInsets.only(top: title == null ? 0 : 6),
            child: Text(
              description,
              style: style.description,
              textAlign: align,
            ),
          ),
      ],
    );
    Widget withHeader(Widget text) => header == null
        ? text
        : Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [text, header!],
          );
    if (!closeButton) return withHeader(text);

    const size = 32.0;
    final close = CButton.icon(
      const GlyphIcon(Glyph.close),
      variant: CVariant.soft,
      size: CSize.sm,
      label: CLabels.of(context).close,
      style: const .new(
        height: size,
        radius: .full,
        iconSize: 18,
        foreground: .muted,
      ),
      onPressed: () => closeModal(context),
    );
    return withHeader(
      Row(
        crossAxisAlignment: leading == null && description == null
            ? CrossAxisAlignment.center
            : CrossAxisAlignment.start,
        spacing: 12,
        children: [
          // Keeps centered text in the center.
          if (centered) const SizedBox(width: size),
          Expanded(child: text),
          close,
        ],
      ),
    );
  }
}

/// Draws a hairline where content scrolls below a header or actions.
class _ScrollEdges extends StatefulWidget {
  const new({required this.top, required this.bottom, required this.child});

  final bool top;
  final bool bottom;
  final Widget child;

  @override
  State<_ScrollEdges> createState() => _ScrollEdgesState();
}

class _ScrollEdgesState extends State<_ScrollEdges> {
  bool _above = false;
  bool _below = false;

  bool _update(ScrollMetrics metrics, int depth) {
    if (depth > 0 || metrics.axis != Axis.vertical) return false;
    final above = metrics.extentBefore > .5;
    final below = metrics.extentAfter > .5;
    if (above != _above || below != _below) {
      setState(() {
        _above = above;
        _below = below;
      });
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    Widget line({required bool visible}) => IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: const Duration(milliseconds: 150),
        child: ColoredBox(
          color: CTheme.of(context).colors.separator,
          child: const SizedBox(height: 1),
        ),
      ),
    );
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: (notification) =>
          _update(notification.metrics, notification.depth),
      child: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) =>
            _update(notification.metrics, notification.depth),
        child: Stack(
          fit: StackFit.passthrough,
          children: [
            widget.child,
            if (widget.top)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: line(visible: _above),
              ),
            if (widget.bottom)
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: line(visible: _below),
              ),
          ],
        ),
      ),
    );
  }
}
