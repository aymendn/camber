import 'package:camber/camber.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFE11D48);
const _green = Color(0xFF16A34A);

/// Calls [onBuild] with the theme at its place in the tree.
class _Probe extends StatelessWidget {
  const new(this.onBuild);

  final ValueChanged<CThemeValues> onBuild;

  @override
  Widget build(BuildContext context) {
    onBuild(CTheme.of(context));
    return const SizedBox();
  }
}

@immutable
class _Brand {
  const new(this.name);

  final String name;
}

void main() {
  final light = CThemeValues(Brightness.light);
  final dark = CThemeValues(Brightness.dark);
  late CThemeValues theme;
  var builds = 0;
  final probe = _Probe((value) {
    theme = value;
    builds++;
  });
  setUp(() => builds = 0);

  Widget withBrightness(Brightness brightness, Widget child) => MediaQuery(
    data: MediaQueryData(platformBrightness: brightness),
    child: child,
  );

  group('CTheme', () {
    testWidgets('text styles keep the color around them', (tester) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CTheme(
            mode: CThemeMode.dark,
            child: Builder(
              builder: (context) => Text('Title', style: context.text.xl),
            ),
          ),
        ),
      );
      final text = tester.widget<RichText>(find.byType(RichText));
      expect(text.text.style!.color, dark.colors.foreground);
      expect(text.text.style!.fontSize, 24);
    });

    testWidgets('follows the platform without a theme', (tester) async {
      await tester.pumpWidget(withBrightness(Brightness.light, probe));
      expect(theme, light);

      await tester.pumpWidget(withBrightness(Brightness.dark, probe));
      expect(theme, dark);
    });

    testWidgets('a nested theme stays in step with the one above', (
      tester,
    ) async {
      Widget app(CThemeMode mode) => CTheme(
        mode: mode,
        child: CTheme(
          data: const .new(accent: .from(_red)),
          child: probe,
        ),
      );

      await tester.pumpWidget(app(CThemeMode.light));
      expect(theme.colors.accent, _red);
      expect(theme.colors.background, light.colors.background);

      await tester.pumpWidget(app(CThemeMode.dark));
      expect(theme.colors.accent, _red);
      expect(theme.colors.background, dark.colors.background);
    });

    testWidgets('nested themes add up', (tester) async {
      await tester.pumpWidget(
        CTheme(
          data: const .new(
            accent: .from(_red),
            styles: [CButtonStyle(radius: .all(4), height: 60)],
          ),
          child: CTheme(
            data: const .new(styles: [CButtonStyle(radius: .all(8))]),
            child: probe,
          ),
        ),
      );

      expect(theme.colors.accent, _red);
      expect(
        theme.style(const CButtonStyle(), null, [CSize.md, CVariant.filled]),
        const CButtonStyle(radius: .all(8), height: 60),
      );
    });

    testWidgets('an equal theme rebuilds nothing', (tester) async {
      Widget app(Color accent) => CTheme(
        mode: CThemeMode.light,
        child: CTheme(
          // A new object every time.
          data: CThemeData(
            accent: .from(accent),
            styles: [CButtonStyle(background: .from(accent))],
          ),
          child: probe,
        ),
      );

      await tester.pumpWidget(app(_red));
      await tester.pumpWidget(app(_red));
      await tester.pumpWidget(app(_red));
      expect(builds, 1);

      await tester.pumpWidget(app(_green));
      expect(builds, 2);
    });

    testWidgets('plain text follows the theme, but only when it must', (
      tester,
    ) async {
      late TextStyle style;
      final text = Builder(
        builder: (context) {
          style = DefaultTextStyle.of(context).style;
          return const SizedBox();
        },
      );
      await tester.pumpWidget(
        CTheme(
          mode: CThemeMode.light,
          child: CTheme(mode: CThemeMode.dark, child: text),
        ),
      );
      expect(style.color, dark.colors.foreground);

      await tester.pumpWidget(
        CTheme(
          mode: CThemeMode.light,
          child: DefaultTextStyle(
            style: const TextStyle(color: _red),
            child: CTheme(
              data: const .new(accent: .from(_green)),
              child: text,
            ),
          ),
        ),
      );
      expect(style.color, _red);
    });
  });

  group('a design', () {
    test('is const, and says only what is different', () {
      const design = CThemeData(
        accent: .orange,
        radius: 8,
        dark: .new(background: .black),
        styles: [
          CButtonStyle(radius: .full),
          CCardStyle(border: .new(.accent)),
        ],
      );
      final inLight = light.apply(design);
      final inDark = dark.apply(design);
      expect(inLight.colors.accent, CColor.orange.resolve(light.colors));
      expect(inLight.colors.background, light.colors.background);
      expect(inDark.colors.background, const Color(0xFF000000));
      expect(inLight.radius, 8);
    });

    test('one radius moves every corner, but not exact ones', () {
      final round = light.apply(const CThemeData(radius: 12));
      expect(light.corner(.lg), 24);
      expect(round.corner(.lg), 12);
      expect(round.corner(.md), 7);
      expect(round.corner(const .all(5)), 5);
      expect(light.apply(const CThemeData(radius: 0)).corner(.sm), 0);
    });

    test('a new surface brings its own quieter shades', () {
      final paper = light.apply(const CThemeData(surface: .new(0xFFFFF4E0)));
      expect(paper.colors.overlay, const Color(0xFFFFF4E0));
      expect(paper.colors.field, const Color(0xFFFFF4E0));
      expect(
        paper.colors.surfaceSecondary,
        isNot(light.colors.surfaceSecondary),
      );
    });

    test('has room for people who need more contrast', () {
      const design = CThemeData(highContrast: .new(border: .black));
      CThemeValues values({required bool high}) => CThemeValues(
        Brightness.light,
        highContrast: high,
        layers: const [design],
      );
      expect(values(high: true).colors.border, const Color(0xFF000000));
      expect(values(high: false).colors.border, light.colors.border);
    });
  });

  test('text is Inter, or the system font in Apple apps', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final apple =
          platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
      expect(
        CThemeValues(Brightness.light).text.base.fontFamily,
        apple ? null : 'packages/camber/Inter',
      );
      expect(
        light.apply(const CThemeData(font: 'Mine')).text.base.fontFamily,
        'Mine',
      );
    }
  });

  group('extensions', () {
    test('carry any type, and survive other changes', () {
      final theme = light
          .apply(const CThemeData(extensions: [_Brand('camber')]))
          .apply(const CThemeData(accent: .red));
      expect(theme.extension<_Brand>().name, 'camber');
      expect(theme.maybeExtension<int>(), isNull);
      expect(() => theme.extension<int>(), throwsA(isA<FlutterError>()));
    });

    test('are part of equality', () {
      const brand = _Brand('a');
      const data = CThemeData(extensions: [brand]);
      expect(light.apply(data), light.apply(data));
      expect(light.apply(data), isNot(light));
    });
  });

  group('dialogs', () {
    late BuildContext page;
    Widget app(CThemeMode mode) => WidgetsApp(
      color: _red,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, child) => CThemeRoot(mode: mode, child: child!),
      home: _AccentPage(onBuild: (context) => page = context),
    );

    Future<void> openDialog(WidgetTester tester) async {
      CDialog.show<void>(page, builder: (_) => probe).ignore();
      await tester.pumpAndSettle();
    }

    testWidgets('use the theme they were opened from, and follow it', (
      tester,
    ) async {
      await tester.pumpWidget(app(CThemeMode.light));
      await openDialog(tester);
      expect(theme.colors.accent, _red);
      expect(theme.brightness, Brightness.light);
      // From a theme between the page and the root.
      expect(theme.radius, 2);

      // The whole app changes.
      page.themeMode = CThemeMode.dark;
      await tester.pumpAndSettle();
      expect(theme.colors.accent, _red);
      expect(theme.brightness, Brightness.dark);

      // Only the scope around the page changes.
      _AccentPage.accent.value = _green;
      await tester.pumpAndSettle();
      expect(theme.colors.accent, _green);
      expect(theme.brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('outlive the page that opened them', (tester) async {
      await tester.pumpWidget(app(CThemeMode.light));
      await openDialog(tester);

      _AccentPage.visible.value = false;
      await tester.pumpAndSettle();
      await tester.pumpWidget(app(CThemeMode.dark));
      await tester.pumpAndSettle();
      expect(theme.colors.accent, _red);
      expect(theme.brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    });
  });
}

/// A page with two nested themes that can change on their own.
class _AccentPage extends StatefulWidget {
  const new({required this.onBuild});

  static final ValueNotifier<Color> accent = ValueNotifier(_red);
  static final ValueNotifier<bool> visible = ValueNotifier(true);

  final ValueChanged<BuildContext> onBuild;

  @override
  State<_AccentPage> createState() => _AccentPageState();
}

class _AccentPageState extends State<_AccentPage> {
  @override
  void initState() {
    super.initState();
    _AccentPage.accent.value = _red;
    _AccentPage.visible.value = true;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_AccentPage.accent, _AccentPage.visible]),
    builder: (context, _) => !_AccentPage.visible.value
        ? const SizedBox()
        : CTheme(
            data: const .new(radius: 2),
            child: CTheme(
              data: CThemeData(accent: .from(_AccentPage.accent.value)),
              child: Builder(
                builder: (context) {
                  widget.onBuild(context);
                  return const SizedBox();
                },
              ),
            ),
          ),
  );
}
