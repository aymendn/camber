import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Light, dark, or whatever the device is set to.
enum CThemeMode {
  /// Follow the device setting.
  system,

  /// Always light.
  light,

  /// Always dark.
  dark,
}

/// Changes the theme for the widgets below it.
///
/// ```dart
/// CTheme(data: .new(accent: .pink), child: checkout)  // part of the screen
/// CTheme(mode: .dark, child: hero)                    // always dark
/// ```
///
/// Everything you leave out follows the theme above, also when that changes.
/// For the whole app, use `CApp(theme: …)`.
class CTheme extends StatefulWidget {
  /// Puts [data] on top of the theme above.
  const new({required this.child, this.data, this.mode, super.key});

  /// What changes. Null changes nothing.
  final CThemeData? data;

  /// Light or dark. Null means the same as above.
  final CThemeMode? mode;

  /// The widgets that use this theme.
  final Widget child;

  /// The nearest theme. The calling widget rebuilds when it changes.
  ///
  /// Without any theme above, it follows the device.
  static CThemeValues of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ThemeScope>()?.data ??
      _deviceDefault(context);

  /// The final style of your own component: its [defaults], then the styles in
  /// `CThemeData.styles`, then its [own] style.
  static S style<S extends CStyle<S>>(
    BuildContext context,
    S defaults, [
    S? own,
  ]) => of(context).style(defaults, own);

  /// Your own value of type [T] from `CThemeData.extensions`.
  static T extension<T extends Object>(BuildContext context) =>
      of(context).extension<T>();

  static CThemeValues _deviceDefault(BuildContext context) => CThemeValues(
    MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light,
    highContrast: MediaQuery.maybeHighContrastOf(context) ?? false,
  );

  @override
  State<CTheme> createState() => _CThemeState();
}

/// The theme, one word away.
extension CThemeContext on BuildContext {
  /// The colors at this place, as Flutter colors.
  CColors get colors => CTheme.of(this).colors;

  /// The text styles at this place.
  CTextValues get text => CTheme.of(this).text;
}

/// Internal. [parent] with [change] on top.
CThemeValues applyTheme(
  BuildContext context,
  CThemeValues parent,
  CThemeChange change,
) => switch (change) {
  (data: null, mode: null) => parent,
  (:final data, :final mode) => parent.apply(
    data,
    brightness: switch (mode) {
      null => null,
      CThemeMode.light => Brightness.light,
      CThemeMode.dark => Brightness.dark,
      CThemeMode.system => MediaQuery.maybePlatformBrightnessOf(context),
    },
  ),
};

/// Internal. What one [CTheme] changes.
typedef CThemeChange = ({CThemeData? data, CThemeMode? mode});

/// Internal. The motion at [context], without rebuilding when it changes.
CMotion motionOf(BuildContext context) =>
    context.getInheritedWidgetOfExactType<_ThemeScope>()?.data.motion ??
    CMotion.standard;

/// Internal. Whether the theme at [context] turns all movement off.
bool frozenOf(BuildContext context) {
  final motion = CTheme.of(context).motion;
  return motion.press.ms == 0 && motion.move.ms == 0 && motion.pop.ms == 0;
}

/// Internal. Whether things should jump instead of move at [context], because
/// of the device or the theme.
bool stillOf(BuildContext context) =>
    (MediaQuery.maybeDisableAnimationsOf(context) ?? false) ||
    frozenOf(context);

class _CThemeState extends State<CTheme> {
  late final _layer = _ThemeLayer(_change);
  CThemeValues? _values;

  CThemeChange get _change => (data: widget.data, mode: widget.mode);

  @override
  void didUpdateWidget(CTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    _layer.change = _change;
  }

  @override
  Widget build(BuildContext context) {
    final parent = context.dependOnInheritedWidgetOfExactType<_ThemeScope>();
    _layer.parent = parent?.layer;
    final above = parent?.data ?? CTheme._deviceDefault(context);
    final values = applyTheme(context, above, _change);
    return _ThemeScope.themed(
      parent: parent?.data,
      // The old one has its styles worked out already.
      data: values == _values ? _values! : _values = values,
      layer: _layer,
      child: widget.child,
    );
  }
}

/// One [CTheme] in the chain of themes around a widget.
///
/// Outlives its [CTheme], so an overlay opened from a page that is gone can
/// still follow the rest of the chain.
class _ThemeLayer extends ChangeNotifier {
  new(this._change);

  _ThemeLayer? parent;

  CThemeChange get change => _change;
  CThemeChange _change;
  set change(CThemeChange value) {
    if (_change == value) return;
    _change = value;
    if (!hasListeners) return;
    // Overlays live in another part of the tree, which can't be marked for
    // rebuild while this part is building.
    final scheduler = SchedulerBinding.instance;
    if (scheduler.schedulerPhase == SchedulerPhase.persistentCallbacks) {
      scheduler.addPostFrameCallback((_) => notifyListeners());
    } else {
      notifyListeners();
    }
  }
}

class _ThemeScope extends InheritedTheme {
  const new({required this.data, required this.layer, required super.child});

  /// A scope that also makes plain `Text` and `Icon` widgets follow the theme.
  static Widget themed({
    required CThemeValues? parent,
    required CThemeValues data,
    required _ThemeLayer? layer,
    required Widget child,
  }) {
    // Only when the text itself changes: an override for, say, buttons must
    // not undo the text style of the card around it.
    final restyle =
        parent == null ||
        parent.text != data.text ||
        parent.colors.foreground != data.colors.foreground;
    final foreground = data.colors.foreground;
    return _ThemeScope(
      data: data,
      layer: layer,
      child: DefaultTextStyle.merge(
        style: restyle ? data.text.base.copyWith(color: foreground) : null,
        child: IconTheme.merge(
          data: restyle
              ? IconThemeData(color: foreground, size: 20)
              : const IconThemeData(),
          child: child,
        ),
      ),
    );
  }

  final CThemeValues data;
  final _ThemeLayer? layer;

  @override
  bool updateShouldNotify(_ThemeScope oldWidget) => data != oldWidget.data;

  /// Called for dialogs, menus and other overlays, which sit outside of the
  /// subtree that opened them.
  ///
  /// Flutter's own themes hand over a frozen copy here, and only the nearest
  /// one. This hands over the whole chain and keeps listening to it.
  @override
  Widget wrap(BuildContext context, Widget child) =>
      _FollowTheme(layer: layer, fallback: data, child: child);
}

class _FollowTheme extends StatefulWidget {
  const new({required this.layer, required this.fallback, required this.child});

  final _ThemeLayer? layer;
  final CThemeValues fallback;
  final Widget child;

  @override
  State<_FollowTheme> createState() => _FollowThemeState();
}

class _FollowThemeState extends State<_FollowTheme> {
  /// From the outermost theme to the innermost.
  List<_ThemeLayer> _chain = const [];

  @override
  void initState() {
    super.initState();
    _follow();
  }

  @override
  void didUpdateWidget(_FollowTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.layer != widget.layer) {
      _unfollow();
      _follow();
    }
  }

  @override
  void dispose() {
    _unfollow();
    super.dispose();
  }

  void _follow() {
    final chain = <_ThemeLayer>[];
    for (var layer = widget.layer; layer != null; layer = layer.parent) {
      chain.add(layer..addListener(_changed));
    }
    _chain = chain.reversed.toList();
  }

  void _unfollow() {
    for (final layer in _chain) {
      layer.removeListener(_changed);
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Depending on the theme here updates app-wide changes in the same frame.
    final ambient = CTheme.of(context);
    var data = _chain.isEmpty
        ? widget.fallback
        : CTheme._deviceDefault(context);
    for (final layer in _chain) {
      data = applyTheme(context, data, layer.change);
    }
    return _ThemeScope.themed(
      parent: ambient,
      data: data,
      layer: widget.layer,
      child: widget.child,
    );
  }
}
