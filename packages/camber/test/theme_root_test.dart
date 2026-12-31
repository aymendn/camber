import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final light = CThemeValues(Brightness.light);
  final dark = CThemeValues(Brightness.dark);
  var builds = 0;
  late CThemeValues theme;
  late BuildContext page;
  final saved = <CThemeMode>[];
  setUp(() {
    builds = 0;
    saved.clear();
  });

  Widget app({
    MediaQueryData media = const MediaQueryData(),
    CThemeTransition transition = CThemeTransition.fade,
    CThemeMode mode = CThemeMode.light,
    CThemeData? data,
  }) => MediaQuery(
    data: media,
    child: Directionality(
      textDirection: TextDirection.ltr,
      child: CThemeRoot(
        theme: data,
        mode: mode,
        onModeChanged: saved.add,
        transition: transition,
        child: Builder(
          builder: (context) {
            builds++;
            page = context;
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

    page.themeMode = CThemeMode.dark;
    await tester.pump();
    expect(theme, dark);
    expect(saved, [CThemeMode.dark]);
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
    page.themeMode = CThemeMode.dark;
    await tester.pumpAndSettle();
    expect(find.text('1'), findsOneWidget);
  });

  testWidgets('interrupting a transition is fine', (tester) async {
    await tester.pumpWidget(app(transition: CThemeTransition.reveal));
    for (final mode in [CThemeMode.dark, CThemeMode.light, CThemeMode.dark]) {
      page.themeMode = mode;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
    }
    expect(theme, dark);
    await tester.pumpAndSettle();
    expect(transition, findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('switches at once with reduced motion or no transition', (
    tester,
  ) async {
    await tester.pumpWidget(
      app(media: const MediaQueryData(disableAnimations: true)),
    );
    page.themeMode = CThemeMode.dark;
    await tester.pump();
    expect(theme, dark);
    expect(transition, findsNothing);

    await tester.pumpWidget(app(transition: CThemeTransition.none));
    page.themeMode = CThemeMode.light;
    await tester.pump();
    expect(theme, light);
    expect(transition, findsNothing);
  });

  testWidgets('the app can be switched from outside as well', (tester) async {
    await tester.pumpWidget(app());
    await tester.pumpWidget(app(mode: CThemeMode.dark));
    expect(theme, dark);
    // Nothing to save: it came from there.
    expect(saved, isEmpty);
    await tester.pumpAndSettle();
  });

  testWidgets('follows the device in system mode', (tester) async {
    await tester.pumpWidget(app(mode: CThemeMode.system));
    expect(theme, light);

    await tester.pumpWidget(
      app(
        mode: CThemeMode.system,
        media: const MediaQueryData(platformBrightness: Brightness.dark),
      ),
    );
    expect(theme, dark);
    expect(transition, findsOneWidget);
    await tester.pumpAndSettle();
  });

  testWidgets('uses the high contrast colors when asked to', (tester) async {
    const data = CThemeData(highContrast: .new(accent: .black));
    await tester.pumpWidget(app(data: data));
    expect(theme.colors.accent, light.colors.accent);
    await tester.pumpWidget(
      app(data: data, media: const MediaQueryData(highContrast: true)),
    );
    expect(theme.colors.accent, const Color(0xFF000000));
    await tester.pumpAndSettle();
  });

  testWidgets('CApp is all an app needs', (tester) async {
    late BuildContext home;
    await tester.pumpWidget(
      CApp(
        theme: const CThemeData(accent: .green, radius: 12),
        mode: CThemeMode.light,
        home: Builder(
          builder: (context) {
            home = context;
            return CScaffold(
              title: 'Home',
              children: [CButton('Save', onPressed: () {})],
            );
          },
        ),
      ),
    );
    expect(CTheme.of(home).radius, 12);
    home.themeMode = CThemeMode.dark;
    await tester.pumpAndSettle();
    expect(CTheme.of(home).brightness, Brightness.dark);
    CToast.show(home, 'Saved');
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsOneWidget);
    Navigator.push(
      home,
      CPageRoute<void>(
        builder: (_) => const CScaffold(title: 'Next', children: []),
      ),
    ).ignore();
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 5));
    expect(tester.takeException(), isNull);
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
