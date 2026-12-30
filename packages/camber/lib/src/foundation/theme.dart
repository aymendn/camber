import 'package:camber/src/foundation/colors.dart';
import 'package:flutter/widgets.dart';

/// The values Camber components read from [CamberTheme].
@immutable
class CamberThemeData {
  /// Creates a theme from custom [colors].
  const new({required this.colors});

  /// The default light theme.
  const new light() : colors = const CamberColors.light();

  /// The default dark theme.
  const new dark() : colors = const CamberColors.dark();

  /// The semantic colors.
  final CamberColors colors;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CamberThemeData && other.colors == colors;

  @override
  int get hashCode => colors.hashCode;
}

/// Provides a [CamberThemeData] to the widgets below it.
class CamberTheme extends InheritedWidget {
  /// Creates a theme scope.
  const new({required this.data, required super.child, super.key});

  /// The theme for this subtree.
  final CamberThemeData data;

  /// The nearest theme, or a light or dark default that follows the platform.
  static CamberThemeData of(BuildContext context) {
    final theme = context.dependOnInheritedWidgetOfExactType<CamberTheme>();
    if (theme != null) return theme.data;
    return MediaQuery.maybePlatformBrightnessOf(context) == Brightness.dark
        ? const CamberThemeData.dark()
        : const CamberThemeData.light();
  }

  @override
  bool updateShouldNotify(CamberTheme oldWidget) => data != oldWidget.data;
}
