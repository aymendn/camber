import 'dart:ui' show ImageFilter;

import 'package:camber/src/foundation/motion.dart';
import 'package:flutter/widgets.dart';

/// Draws [child] while it arrives, with [animation] going from 0 to 1, and
/// while it leaves, going back.
///
/// The animation can go past 1 for a moment when its spring bounces.
typedef CTransitionBuilder = Widget Function(
  BuildContext context,
  Animation<double> animation,
  Widget child,
);

/// How something arrives and leaves.
///
/// Describe what it looks like before it is there:
///
/// ```dart
/// const CTransition(opacity: 0, scale: .8)                       // grows in
/// const CTransition(opacity: 0, offset: Offset(0, .2))           // rises
/// const CTransition(opacity: 0, blur: 12, spring: .bouncy)
/// const CTransition.custom(flipIn)                               // anything
/// ```
///
/// The same type works for pages, dialogs, menus and your own widgets, with
/// `CReveal`.
@immutable
class CTransition {
  /// Creates a transition from the look before arriving.
  const new({
    this.opacity = 1,
    this.scale = 1,
    this.offset = Offset.zero,
    this.turns = 0,
    this.blur = 0,
    this.alignment = Alignment.center,
    this.spring = CSpring.move,
  }) : builder = null,
       _adaptive = false;

  /// Draws every frame yourself.
  ///
  /// Use a static or top-level function as [builder] to keep it const.
  const new custom(
    CTransitionBuilder this.builder, {
    this.spring = CSpring.move,
  }) : opacity = 1,
       scale = 1,
       offset = Offset.zero,
       turns = 0,
       blur = 0,
       alignment = Alignment.center,
       _adaptive = false;

  const new _adaptive()
    : builder = null,
      opacity = 0,
      scale = 1,
      offset = Offset.zero,
      turns = 0,
      blur = 0,
      alignment = Alignment.center,
      spring = CSpring.move,
      _adaptive = true;

  /// For pages: [slide] on iOS, [rise] on Android, and [fade] everywhere else.
  /// Anything other than a page fades.
  static const adaptive = CTransition._adaptive();

  /// Comes in from the end side.
  ///
  /// On a page, it also pushes the previous page back, and swiping from the
  /// edge of the screen goes back.
  static const slide = CTransition(offset: Offset(1, 0));

  /// Fades in while moving up a little.
  ///
  /// On a page, it also follows the back gesture of Android.
  static const rise = CTransition(
    opacity: 0,
    offset: Offset(0, .04),
    spring: CSpring.press,
  );

  /// Only fades.
  static const fade = CTransition(opacity: 0, spring: CSpring.press);

  /// Fades in while growing a little.
  static const zoom = CTransition(
    opacity: 0,
    scale: .95,
    spring: CSpring.press,
  );

  /// Fades in while settling gently into focus.
  static const reveal = CTransition(
    opacity: 0,
    scale: .96,
    offset: Offset(0, -.08),
    blur: 6,
    alignment: Alignment.topCenter,
    spring: CSpring.press,
  );

  /// Is just there.
  static const none = CTransition(spring: CSpring.none);

  /// The opacity before arriving.
  final double opacity;

  /// The scale before arriving.
  final double scale;

  /// Where it comes from, as a fraction of its own size.
  ///
  /// `Offset(1, 0)` is the end side, so it mirrors in right-to-left languages.
  /// `Offset(0, 1)` is below.
  final Offset offset;

  /// The rotation before arriving. 1 is a full turn.
  final double turns;

  /// The blur before arriving, in logical pixels.
  final double blur;

  /// Where [scale] and [turns] pivot around.
  final AlignmentGeometry alignment;

  /// The movement.
  final CSpring spring;

  /// Replaces all of the above.
  final CTransitionBuilder? builder;

  final bool _adaptive;

  /// Draws [child] at the current value of [animation].
  ///
  /// It only fades when the device asks for reduced motion.
  Widget build(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  ) {
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      return FadeTransition(opacity: _Clamped(animation), child: child);
    }
    final builder = this.builder;
    if (builder != null) return builder(context, animation, child);
    final direction = Directionality.maybeOf(context);
    final rtl = direction == TextDirection.rtl;
    final resolvedAlignment = alignment.resolve(direction);
    var result = child;
    if (blur > 0) {
      result = AnimatedBuilder(
        animation: animation,
        builder: (context, child) {
          final sigma = blur * (1 - animation.value).clamp(0, 1) / 2;
          return ImageFiltered(
            enabled: sigma > .01,
            imageFilter: ImageFilter.blur(
              sigmaX: sigma,
              sigmaY: sigma,
              tileMode: TileMode.decal,
            ),
            child: child,
          );
        },
        child: result,
      );
    }
    if (scale != 1) {
      result = ScaleTransition(
        alignment: resolvedAlignment,
        scale: animation.drive(Tween(begin: scale, end: 1)),
        child: result,
      );
    }
    if (turns != 0) {
      result = RotationTransition(
        alignment: resolvedAlignment,
        turns: animation.drive(Tween(begin: rtl ? -turns : turns, end: 0)),
        child: result,
      );
    }
    if (offset != Offset.zero) {
      result = SlideTransition(
        position: animation.drive(Tween(begin: offset, end: Offset.zero)),
        textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
        child: result,
      );
    }
    if (opacity != 1) {
      result = FadeTransition(
        opacity: _Clamped(animation).drive(Tween(begin: opacity, end: 1)),
        child: result,
      );
    }
    return result;
  }

  @override
  bool operator ==(Object other) =>
      other is CTransition &&
      other.opacity == opacity &&
      other.scale == scale &&
      other.offset == offset &&
      other.turns == turns &&
      other.blur == blur &&
      other.alignment == alignment &&
      other.spring == spring &&
      other.builder == builder &&
      other._adaptive == _adaptive;

  @override
  int get hashCode => Object.hash(
    opacity,
    scale,
    offset,
    turns,
    blur,
    alignment,
    spring,
    builder,
    _adaptive,
  );
}

/// Keeps a bouncing animation inside of what an opacity accepts.
class _Clamped extends Animation<double> with AnimationWithParentMixin<double> {
  const new(this.parent);

  @override
  final Animation<double> parent;

  @override
  double get value => parent.value.clamp(0, 1);
}
