import 'package:camber/src/components/page_route.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:camber/src/theme/theme_root.dart';
import 'package:flutter/widgets.dart';

/// The start of an app: a theme, pages, and everything Flutter needs around
/// them.
///
/// ```dart
/// void main() => runApp(const CApp(home: HomePage()));
/// ```
///
/// Your design system goes into [theme]:
///
/// ```dart
/// CApp(
///   theme: const CThemeData(accent: .green, radius: 12),
///   home: const HomePage(),
/// )
/// ```
///
/// It follows the light and dark mode of the device. Set `context.themeMode`
/// anywhere to change that.
class CApp extends StatefulWidget {
  /// Creates an app. Give its first page as [home], or as `'/'` in [routes].
  const new({
    this.home,
    this.theme,
    this.mode = CThemeMode.system,
    this.onModeChanged,
    this.transition = CThemeTransition.fade,
    this.title = '',
    this.navigatorKey,
    this.navigatorObservers = const [],
    this.routes = const {},
    this.onGenerateRoute,
    this.onUnknownRoute,
    this.initialRoute,
    this.restorationScopeId,
    this.scrollBehavior,
    this.builder,
    this.locale,
    this.supportedLocales = const [Locale('en', 'US')],
    this.localizationsDelegates,
    this.debugShowCheckedModeBanner = false,
    super.key,
  }) : routerConfig = null;

  /// Creates an app for a router package, such as go_router.
  ///
  /// Use `CPage` for its pages to get the same transitions.
  const new router({
    required RouterConfig<Object> this.routerConfig,
    this.theme,
    this.mode = CThemeMode.system,
    this.onModeChanged,
    this.transition = CThemeTransition.fade,
    this.title = '',
    this.restorationScopeId,
    this.scrollBehavior,
    this.builder,
    this.locale,
    this.supportedLocales = const [Locale('en', 'US')],
    this.localizationsDelegates,
    this.debugShowCheckedModeBanner = false,
    super.key,
  }) : home = null,
       navigatorKey = null,
       navigatorObservers = const [],
       routes = const {},
       onGenerateRoute = null,
       onUnknownRoute = null,
       initialRoute = null;

  /// The first page.
  final Widget? home;

  /// Your design. Null is Camber's default.
  final CThemeData? theme;

  /// The mode to start with, such as the one you saved last time.
  final CThemeMode mode;

  /// Called when something in the app sets `context.themeMode`. Save it here.
  final ValueChanged<CThemeMode>? onModeChanged;

  /// How a change of theme is animated.
  final CThemeTransition transition;

  /// The name of the app, for the device.
  final String title;

  /// Opens pages without a context.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// Told about every page that opens and closes, such as for analytics.
  final List<NavigatorObserver> navigatorObservers;

  /// Pages by name, for [Navigator.pushNamed].
  final Map<String, WidgetBuilder> routes;

  /// Makes the page for a name that is not in [routes].
  final RouteFactory? onGenerateRoute;

  /// Makes the page for a name that nothing else knows, such as "not found".
  final RouteFactory? onUnknownRoute;

  /// The name of the first page. The one the device asks for, or `'/'`, if you
  /// leave it out.
  final String? initialRoute;

  /// Turns on restoring the state of the app after the device closed it.
  final String? restorationScopeId;

  /// How everything in the app scrolls, such as which devices can drag.
  final ScrollBehavior? scrollBehavior;

  /// From your router package.
  final RouterConfig<Object>? routerConfig;

  /// Wraps every page. It is inside of the theme.
  final TransitionBuilder? builder;

  /// The language, instead of the one of the device.
  final Locale? locale;

  /// The languages your app has.
  final Iterable<Locale> supportedLocales;

  /// Where translations come from.
  final Iterable<LocalizationsDelegate<Object?>>? localizationsDelegates;

  /// Whether to show Flutter's banner in debug mode.
  final bool debugShowCheckedModeBanner;

  @override
  State<CApp> createState() => _CAppState();
}

class _CAppState extends State<CApp> {
  // Only for the task switcher on Android.
  static const _color = Color(0xFF0A0A0B);

  final _heroes = HeroController();

  @override
  void dispose() {
    _heroes.dispose();
    super.dispose();
  }

  Widget _themed(BuildContext context, Widget? child) {
    final result = CThemeRoot(
      theme: widget.theme,
      mode: widget.mode,
      onModeChanged: widget.onModeChanged,
      transition: widget.transition,
      child: switch (widget.builder) {
        null =>
          child ??
              (throw FlutterError(
                'CApp needs a home, routes, onGenerateRoute or builder.',
              )),
        final builder => Builder(builder: (context) => builder(context, child)),
      },
    );
    final behavior = widget.scrollBehavior;
    return behavior == null
        ? result
        : ScrollConfiguration(behavior: behavior, child: result);
  }

  @override
  Widget build(BuildContext context) {
    final app = widget.routerConfig == null
        ? WidgetsApp(
            title: widget.title,
            color: _color,
            builder: _themed,
            pageRouteBuilder: CPageRoute.from,
            home: widget.home,
            routes: widget.routes,
            initialRoute: widget.initialRoute,
            navigatorKey: widget.navigatorKey,
            navigatorObservers: widget.navigatorObservers,
            onGenerateRoute: widget.onGenerateRoute,
            onUnknownRoute: widget.onUnknownRoute,
            restorationScopeId: widget.restorationScopeId,
            locale: widget.locale,
            supportedLocales: widget.supportedLocales,
            localizationsDelegates: widget.localizationsDelegates,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
          )
        : WidgetsApp.router(
            title: widget.title,
            color: _color,
            builder: _themed,
            routerConfig: widget.routerConfig,
            restorationScopeId: widget.restorationScopeId,
            locale: widget.locale,
            supportedLocales: widget.supportedLocales,
            localizationsDelegates: widget.localizationsDelegates,
            debugShowCheckedModeBanner: widget.debugShowCheckedModeBanner,
          );
    // An app that brings its own must not get two for the same flight.
    return widget.navigatorObservers.any((it) => it is HeroController)
        ? app
        : HeroControllerScope(controller: _heroes, child: app);
  }
}
