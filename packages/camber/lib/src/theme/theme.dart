import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Changes a theme into another one.
typedef CThemeTransform = CThemeData Function(CThemeData theme);

/// Sets the theme for the widgets below it.
///
/// Use [CTheme.override] to change a few things for part of the screen, and the
/// default constructor to replace the theme completely.
///
/// ```dart
/// CTheme.override(
///   (theme) => theme.withAccent(brandRed),
///   child: const CheckoutSection(),
/// );
/// ```
class CTheme extends StatefulWidget {
  /// Replaces the theme with [data].
  new({required CThemeData data, required this.child, super.key})
    : _transform = ((_) => data);

  /// Derives a theme from the one above.
  ///
  /// The transform runs again whenever the theme above changes, so an override
  /// stays in step with light and dark mode instead of freezing a copy. It can
  /// be written inline: dependents only rebuild if the *result* differs.
  const new override(this._transform, {required this.child, super.key});

  final CThemeTransform _transform;

  /// The widgets that use this theme.
  final Widget child;

  /// The nearest theme. The calling widget rebuilds when it changes.
  ///
  /// Without any theme above, it follows the platform's light or dark mode.
  static CThemeData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ThemeScope>()?.data ??
      _platformDefault(context);

  static CThemeData _platformDefault(BuildContext context) =>
      MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark
      ? CThemeData.dark()
      : CThemeData.light();

  @override
  State<CTheme> createState() => _CThemeState();
}

class _CThemeState extends State<CTheme> {
  late final _layer = _ThemeLayer(widget._transform);

  @override
  void didUpdateWidget(CTheme oldWidget) {
    super.didUpdateWidget(oldWidget);
    _layer.transform = widget._transform;
  }

  @override
  Widget build(BuildContext context) {
    final parent = context.dependOnInheritedWidgetOfExactType<_ThemeScope>();
    _layer.parent = parent?.layer;
    return _ThemeScope.themed(
      context,
      parent: parent?.data,
      data: widget._transform(parent?.data ?? CTheme._platformDefault(context)),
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
  new(this._transform);

  _ThemeLayer? parent;

  CThemeTransform get transform => _transform;
  CThemeTransform _transform;
  set transform(CThemeTransform value) {
    if (_transform == value) return;
    _transform = value;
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
  static Widget themed(
    BuildContext context, {
    required CThemeData? parent,
    required CThemeData data,
    required _ThemeLayer? layer,
    required Widget child,
  }) {
    // Only when the text itself changes: an override for, say, buttons must
    // not undo the text style of the card around it.
    final restyle =
        parent == null ||
        parent.typography != data.typography ||
        parent.colors.foreground != data.colors.foreground;
    final foreground = data.colors.foreground;
    return _ThemeScope(
      data: data,
      layer: layer,
      child: DefaultTextStyle.merge(
        style: restyle
            ? data.typography.base.copyWith(color: foreground)
            : null,
        child: IconTheme.merge(
          data: restyle
              ? IconThemeData(color: foreground, size: 20)
              : const IconThemeData(),
          child: child,
        ),
      ),
    );
  }

  final CThemeData data;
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
  final CThemeData fallback;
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
        : CTheme._platformDefault(context);
    for (final layer in _chain) {
      data = layer.transform(data);
    }
    return _ThemeScope.themed(
      context,
      parent: ambient,
      data: data,
      layer: widget.layer,
      child: widget.child,
    );
  }
}
