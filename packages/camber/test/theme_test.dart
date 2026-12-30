import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CamberThemeData theme;
  final probe = Builder(
    builder: (context) {
      theme = CamberTheme.of(context);
      return const SizedBox();
    },
  );

  Widget withBrightness(Brightness brightness, Widget child) => MediaQuery(
    data: MediaQueryData(platformBrightness: brightness),
    child: child,
  );

  testWidgets('follows the platform brightness by default', (tester) async {
    await tester.pumpWidget(withBrightness(Brightness.light, probe));
    expect(theme, const CamberThemeData.light());

    await tester.pumpWidget(withBrightness(Brightness.dark, probe));
    expect(theme, const CamberThemeData.dark());
  });

  testWidgets('an explicit theme wins and updates dependents', (tester) async {
    Widget themed(CamberThemeData data) =>
        withBrightness(Brightness.light, CamberTheme(data: data, child: probe));

    await tester.pumpWidget(themed(const CamberThemeData.dark()));
    expect(theme, const CamberThemeData.dark());

    await tester.pumpWidget(themed(const CamberThemeData.light()));
    expect(theme, const CamberThemeData.light());
  });
}
