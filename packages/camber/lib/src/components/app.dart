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
class CApp extends StatelessWidget {
  /// Creates an app with a first page.
  const new({
    required Widget this.home,
    this.theme,
    this.mode = CThemeMode.system,
    this.onModeChanged,
    this.transition = CThemeTransition.fade,
    this.title = '',
    this.navigatorKey,
    this.navigatorObservers = const [],
    this.routes = const {},
    this.onGenerateRoute,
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
       onGenerateRoute = null;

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

  // Only for the task switcher on Android.
  static const _color = Color(0xFF0A0A0B);

  Widget _themed(BuildContext context, Widget? child) => CThemeRoot(
    theme: theme,
    mode: mode,
    onModeChanged: onModeChanged,
    transition: transition,
    child: switch (builder) {
      null => child!,
      final builder => Builder(builder: (context) => builder(context, child)),
    },
  );

  @override
  Widget build(BuildContext context) => routerConfig == null
      ? WidgetsApp(
          title: title,
          color: _color,
          builder: _themed,
          pageRouteBuilder: CPageRoute.from,
          home: home,
          routes: routes,
          navigatorKey: navigatorKey,
          navigatorObservers: navigatorObservers,
          onGenerateRoute: onGenerateRoute,
          locale: locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: localizationsDelegates,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        )
      : WidgetsApp.router(
          title: title,
          color: _color,
          builder: _themed,
          routerConfig: routerConfig,
          locale: locale,
          supportedLocales: supportedLocales,
          localizationsDelegates: localizationsDelegates,
          debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        );
}
