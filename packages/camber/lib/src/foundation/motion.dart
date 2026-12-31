import 'package:camber/src/foundation/transition.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/widgets.dart' show Curve;

/// One movement: how long it takes, and how much it bounces.
///
/// ```dart
/// const CSpring(ms: 300, bounce: .3)      // your own spring
/// const CSpring.curve(Curves.easeOut)     // a fixed curve instead
/// CSpring.move                            // whatever the theme uses
/// ```
///
/// Springs keep their speed when they are interrupted. Curves start over.
@immutable
class CSpring {
  /// A spring that settles in about [ms] milliseconds.
  ///
  /// A [bounce] of 0 never overshoots, .2 is playful and .5 is a lot.
  const new({this.ms = 250, this.bounce = 0})
    : assert(ms >= 0, 'A movement cannot take less than no time.'),
      assert(bounce > -1 && bounce < 1, 'Use a bounce between -1 and 1.'),
      _curve = null,
      _role = null;

  /// A movement that follows a curve for exactly [ms] milliseconds.
  const new curve(Curve this._curve, {this.ms = 250})
    : bounce = 0,
      _role = null;

  const new _role(_Role this._role) : ms = 0, bounce = 0, _curve = null;

  /// No movement at all. Things are just there.
  static const none = CSpring(ms: 0);

  /// Quick, with no visible overshoot.
  static const snappy = CSpring();

  /// Calm, with no overshoot.
  static const smooth = CSpring(ms: 420);

  /// A small overshoot.
  static const bouncy = CSpring(ms: 450, bounce: .2);

  /// The theme's movement for presses, hovers and toggles.
  static const press = CSpring._role(_Role.press);

  /// The theme's movement for large things, such as sheets and pages.
  static const move = CSpring._role(_Role.move);

  /// The theme's movement for playful details, such as badges.
  static const pop = CSpring._role(_Role.pop);

  /// How long it takes to settle, in milliseconds.
  final int ms;

  /// How far it overshoots.
  final double bounce;

  final Curve? _curve;
  final _Role? _role;

  /// Turns [press], [move] and [pop] into the movement of the theme.
  CSpring resolve(CMotion motion) => switch (_role) {
    null => this,
    _Role.press => motion._scale(motion.press),
    _Role.move => motion._scale(motion.move),
    _Role.pop => motion._scale(motion.pop),
  };

  /// The physics from [start] to [end].
  Simulation simulate(
    double start,
    double end, {
    double velocity = 0,
    Tolerance tolerance = Tolerance.defaultTolerance,
  }) {
    assert(_role == null, 'Resolve $this with a theme first.');
    final curve = _curve;
    if (curve != null || ms == 0) {
      return _CurveSimulation(curve, ms / 1000, start, end);
    }
    return SpringSimulation(
      SpringDescription.withDurationAndBounce(
        duration: Duration(milliseconds: ms),
        bounce: bounce,
      ),
      start,
      end,
      velocity,
      tolerance: tolerance,
      snapToEnd: true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CSpring &&
      other.ms == ms &&
      other.bounce == bounce &&
      other._curve == _curve &&
      other._role == _role;

  @override
  int get hashCode => Object.hash(ms, bounce, _curve, _role);

  @override
  String toString() => switch (_role) {
    null =>
      'CSpring(ms: $ms, bounce: $bounce${_curve == null ? '' : ', '
                '$_curve'})',
    final role => 'CSpring.${role.name}',
  };
}

enum _Role { press, move, pop }

class _CurveSimulation extends Simulation {
  new(this.curve, this.seconds, this.start, this.end);

  final Curve? curve;
  final double seconds;
  final double start;
  final double end;

  @override
  double x(double time) => time >= seconds
      ? end
      : start + (end - start) * (curve?.transform(time / seconds) ?? 1);

  @override
  double dx(double time) =>
      isDone(time) ? 0 : (x(time + .001) - x(time)) / .001;

  @override
  bool isDone(double time) => time >= seconds;
}

/// How the whole app moves.
///
/// ```dart
/// CMotion.lively                                      // a preset
/// const CMotion(speed: 1.5)                           // everything faster
/// const CMotion(pop: .new(ms: 600, bounce: .4))       // one kind of movement
/// const CMotion(page: .fade, dialog: .new(scale: .8)) // how things arrive
/// ```
///
/// When the device asks for reduced motion, that always wins.
@immutable
class CMotion {
  /// Creates a motion. Everything you leave out keeps Camber's default.
  const new({
    this.press = CSpring.snappy,
    this.move = CSpring.smooth,
    this.pop = CSpring.bouncy,
    this.page = CTransition.adaptive,
    this.dialog = CTransition.zoom,
    this.menu,
    this.speed = 1,
  }) : assert(speed > 0, 'To turn motion off, use CMotion.none.');

  /// Camber's default.
  static const CMotion standard = .new();

  /// Slower, and nothing bounces.
  static const calm = CMotion(
    press: CSpring(ms: 300),
    move: CSpring(ms: 560),
    pop: CSpring.smooth,
  );

  /// Everything overshoots a little.
  static const lively = CMotion(
    press: CSpring(ms: 320, bounce: .25),
    move: CSpring(ms: 480, bounce: .15),
    pop: CSpring(ms: 520, bounce: .4),
    dialog: CTransition(opacity: 0, scale: .85),
  );

  /// Nothing moves.
  static const none = CMotion(
    press: CSpring.none,
    move: CSpring.none,
    pop: CSpring.none,
    page: CTransition.none,
    dialog: CTransition.none,
    menu: CTransition.none,
  );

  /// Presses, hovers, toggles and menus.
  final CSpring press;

  /// Sheets, pages, bars, accordions and everything else that is large.
  final CSpring move;

  /// Badges, sliding indicators and other playful details.
  final CSpring pop;

  /// How pages arrive.
  final CTransition page;

  /// How dialogs arrive.
  final CTransition dialog;

  /// How menus, selects and popovers arrive. By default, they grow out of what
  /// opened them.
  final CTransition? menu;

  /// 2 is twice as fast, .5 is half as fast. Only affects [press], [move] and
  /// [pop].
  final double speed;

  CSpring _scale(CSpring spring) => speed == 1 || spring.ms == 0
      ? spring
      : spring._curve == null
      ? CSpring(ms: (spring.ms / speed).round(), bounce: spring.bounce)
      : CSpring.curve(spring._curve, ms: (spring.ms / speed).round());

  @override
  bool operator ==(Object other) =>
      other is CMotion &&
      other.press == press &&
      other.move == move &&
      other.pop == pop &&
      other.page == page &&
      other.dialog == dialog &&
      other.menu == menu &&
      other.speed == speed;

  @override
  int get hashCode => Object.hash(press, move, pop, page, dialog, menu, speed);
}
