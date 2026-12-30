import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late CThemeController controller;
  setUp(() => controller = CThemeController(mode: CThemeMode.light));
  tearDown(() => controller.dispose());

  var builds = 0;
  late CThemeData theme;
  setUp(() => builds = 0);

  Widget app({
    MediaQueryData media = const MediaQueryData(),
    CThemeTransition transition = CThemeTransition.fade,
  }) => MediaQuery(
    data: media,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: CThemeRoot(
        controller: controller,
        transition: transition,
        child: Builder(
          builder: (context) {
            builds++;
            theme = CTheme.of(context);
            return ColoredBox(
              color: theme.colors.background,
              child: const _Counter(),
            );
          },
        ),
      ),
    ),
  );

  final transition = find.byWidgetPredicate(
    (widget) =>
        widget is CustomPaint &&
        '${widget.painter.runtimeType}' == '_TransitionPainter',
  );

  testWidgets('a switch rebuilds once, however long it animates', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    expect(builds, 1);

    controller.mode = CThemeMode.dark;
    await tester.pump();
    expect(theme, CThemeData.dark());
    expect(transition, findsOneWidget);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(builds, 2);

    await tester.pumpAndSettle();
    expect(transition, findsNothing);
    expect(builds, 2);
  });

  testWidgets('a switch keeps the state below', (tester) async {
    await tester.pumpWidget(app());
    await tester.tap(find.byType(_Counter));
    controller.mode = CThemeMode.dark;
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('interrupting a transition is fine', (tester) async {
    await tester.pumpWidget(app(transition: CThemeTransition.reveal));
    for (final mode in [CThemeMode.dark, CThemeMode.light, CThemeMode.dark]) {
      controller.mode = mode;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(theme, CThemeData.dark());
    await tester.pumpAndSettle();
    expect(transition, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion and animate: false switch at once', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(media: const MediaQueryData(disableAnimations: true)),
    );
    controller.mode = CThemeMode.dark;
    await tester.pump();
    expect(theme, CThemeData.dark());
    expect(transition, findsNothing);

    await tester.pumpWidget(app());
    controller.update(mode: CThemeMode.light, animate: false);
    await tester.pump();
    expect(theme, CThemeData.light());
    expect(transition, findsNothing);
  });

  testWidgets('follows the device in system mode', (tester) async {
    controller.mode = CThemeMode.system;
    await tester.pumpWidget(app());
    expect(theme, CThemeData.light());

    await tester.pumpWidget(
      app(media: const MediaQueryData(platformBrightness: Brightness.dark)),
    );
    expect(theme, CThemeData.dark());
    expect(transition, findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('uses high contrast themes when asked to', (tester) async {
    final strong = CThemeData.light(accent: const Color(0xFF000000));
    controller.theme = CThemeFamily(
      light: CThemeData.light(),
      dark: CThemeData.dark(),
      highContrastLight: strong,
    );
    await tester.pumpWidget(
      app(media: const MediaQueryData(highContrast: true)),
    );
    expect(theme, strong);

    controller.mode = CThemeMode.dark;
    await tester.pumpAndSettle();
    expect(theme, CThemeData.dark());
  });

  test('the controller only notifies about real changes', () {
    var notified = 0;
    controller
      ..addListener(() => notified++)
      ..mode = CThemeMode.light
      ..theme = CThemeFamily.accent();
    expect(notified, 0);
    controller.mode = CThemeMode.dark;
    expect(notified, 1);
  });
}

class _Counter extends StatefulWidget {
  const new();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: () => setState(() => _count++),
    child: Text('$_count'),
  );
}
