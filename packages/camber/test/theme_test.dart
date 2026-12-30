import 'package:camber/camber.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFE11D48);
const _green = Color(0xFF16A34A);

/// Calls [onBuild] with the theme at its place in the tree.
class _Probe extends StatelessWidget {
  const new(this.onBuild);

  final ValueChanged<CThemeData> onBuild;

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
  late CThemeData theme;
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
    testWidgets('type styles keep the text color around them', (tester) async {
      final theme = CThemeData.dark();
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: CTheme(
            data: theme,
            child: Text('Title', style: theme.typography.xl),
          ),
        ),
      );
      final text = tester.widget<RichText>(find.byType(RichText));
      expect(text.text.style!.color, theme.colors.foreground);
      expect(text.text.style!.fontSize, 24);
    });

    testWidgets('follows the platform without a theme', (tester) async {
      await tester.pumpWidget(withBrightness(Brightness.light, probe));
      expect(theme, CThemeData.light());

      await tester.pumpWidget(withBrightness(Brightness.dark, probe));
      expect(theme, CThemeData.dark());
    });

    testWidgets('an override stays in step with the theme above', (
      tester,
    ) async {
      Widget app(CThemeData data) => CTheme(
        data: data,
        child: CTheme.override((theme) => theme.withAccent(_red), child: probe),
      );

      await tester.pumpWidget(app(CThemeData.light()));
      expect(theme.colors.accent, _red);
      expect(theme.colors.background, CThemeData.light().colors.background);

      await tester.pumpWidget(app(CThemeData.dark()));
      expect(theme.colors.accent, _red);
      expect(theme.colors.background, CThemeData.dark().colors.background);
    });

    testWidgets('nested overrides add up', (tester) async {
      await tester.pumpWidget(
        CTheme(
          data: CThemeData.light(),
          child: CTheme.override(
            (theme) => theme
                .withAccent(_red)
                .withStyle(const CButtonStyle(radius: 4, height: 60)),
            child: CTheme.override(
              (theme) => theme.withStyle(const CButtonStyle(radius: 8)),
              child: probe,
            ),
          ),
        ),
      );

      expect(theme.colors.accent, _red);
      expect(
        theme.resolveStyle(const CButtonStyle()),
        const CButtonStyle(radius: 8, height: 60),
      );
    });

    testWidgets('an unchanged result rebuilds nothing', (tester) async {
      // The transform is a new closure every time, but gives an equal theme.
      Widget app(Color accent) => CTheme(
        data: CThemeData.light(),
        child: CTheme.override(
          (theme) => theme
              .withAccent(accent)
              .withStyle(CButtonStyle(background: accent)),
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
          data: CThemeData.light(),
          child: CTheme(data: CThemeData.dark(), child: text),
        ),
      );
      expect(style.color, CThemeData.dark().colors.foreground);

      await tester.pumpWidget(
        CTheme(
          data: CThemeData.light(),
          child: DefaultTextStyle(
            style: const TextStyle(color: _red),
            child: CTheme.override(
              (theme) => theme.withAccent(_green),
              child: text,
            ),
          ),
        ),
      );
      expect(style.color, _red);
    });
  });

  group('styles', () {
    test('layer from general to specific', () {
      final theme = CThemeData.light()
          .withStyle(const CButtonStyle(radius: 1, height: 1, gap: 1))
          .withStyle(const CButtonStyle(radius: 2, height: 2), when: CSize.lg)
          .withStyle(
            const CButtonStyle(radius: 3),
            when: CButtonVariant.primary,
          );

      const defaults = CButtonStyle(
        radius: 0,
        height: 0,
        gap: 0,
        iconSize: 0,
        padding: 0,
      );
      expect(
        theme.resolveStyle(
          defaults,
          when: [CSize.lg, CButtonVariant.primary],
          style: const CButtonStyle(padding: 5),
        ),
        const CButtonStyle(
          radius: 3,
          height: 2,
          gap: 1,
          iconSize: 0,
          padding: 5,
        ),
      );
      expect(
        theme.resolveStyle(defaults, when: [CSize.sm, CButtonVariant.ghost]),
        const CButtonStyle(
          radius: 1,
          height: 1,
          gap: 1,
          iconSize: 0,
          padding: 0,
        ),
      );
    });

    test('a new background drops the highlight made for the old one', () {
      const base = CButtonStyle(background: _red, highlight: _green);
      expect(
        base.merge(const CButtonStyle(background: _green)).highlight,
        isNull,
      );
      expect(base.merge(const CButtonStyle(radius: 2)).highlight, _green);
    });

    test('colors can depend on the state', () {
      const stateful = WidgetStateColor.fromMap({
        WidgetState.pressed: _red,
        WidgetState.any: _green,
      });
      final colors = CStateColors.resolve(stateful, const {
        WidgetState.pressed,
      });
      expect(colors.rest, _green);
      expect(colors.pressed, _red);
      expect(colors.at(press: 1), isSameColorAs(_red));
      expect(colors.at(hover: 1), isSameColorAs(_green));
    });
  });

  test('text is Inter, or the system font in Apple apps', () {
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    for (final platform in TargetPlatform.values) {
      debugDefaultTargetPlatformOverride = platform;
      final apple =
          platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
      expect(
        const CTypography().base.fontFamily,
        apple ? null : 'packages/camber/Inter',
      );
      expect(const CTypography(fontFamily: 'Mine').base.fontFamily, 'Mine');
    }
  });

  group('extensions', () {
    test('carry any type, and survive other changes', () {
      final theme = CThemeData.light()
          .withExtension(const _Brand('camber'))
          .withAccent(_red);
      expect(theme.extension<_Brand>().name, 'camber');
      expect(theme.maybeExtension<int>(), isNull);
      expect(() => theme.extension<int>(), throwsA(isA<FlutterError>()));
    });

    test('are part of equality', () {
      final theme = CThemeData.light();
      const brand = _Brand('a');
      expect(theme.withExtension(brand), theme.withExtension(brand));
      expect(theme.withExtension(brand), isNot(theme));
    });
  });

  group('dialogs', () {
    late BuildContext page;
    Widget app({required CThemeController controller, Color? accent}) =>
        WidgetsApp(
          color: _red,
          pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          ),
          builder: (context, child) =>
              CThemeRoot(controller: controller, child: child!),
          home: accent == null
              ? const SizedBox()
              : _AccentPage(accent, onBuild: (context) => page = context),
        );

    Future<void> openDialog(WidgetTester tester) async {
      showCDialog<void>(context: page, builder: (_) => probe).ignore();
      await tester.pumpAndSettle();
    }

    testWidgets('use the theme they were opened from, and follow it', (
      tester,
    ) async {
      final controller = CThemeController(mode: CThemeMode.light);
      addTearDown(controller.dispose);
      await tester.pumpWidget(app(controller: controller, accent: _red));
      await openDialog(tester);
      expect(theme.colors.accent, _red);
      expect(theme.brightness, Brightness.light);
      // From an override between the page and the root.
      expect(theme.radii.base, 2);

      // The whole app changes.
      controller.mode = CThemeMode.dark;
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
      final controller = CThemeController(mode: CThemeMode.light);
      addTearDown(controller.dispose);
      await tester.pumpWidget(app(controller: controller, accent: _red));
      await openDialog(tester);

      _AccentPage.visible.value = false;
      await tester.pumpAndSettle();
      controller.mode = CThemeMode.dark;
      await tester.pumpAndSettle();
      expect(theme.colors.accent, _red);
      expect(theme.brightness, Brightness.dark);
      expect(tester.takeException(), isNull);
    });
  });
}

/// A page with two nested overrides that can change on their own.
class _AccentPage extends StatefulWidget {
  const new(this.initial, {required this.onBuild});

  static final ValueNotifier<Color> accent = ValueNotifier(_red);
  static final ValueNotifier<bool> visible = ValueNotifier(true);

  final Color initial;
  final ValueChanged<BuildContext> onBuild;

  @override
  State<_AccentPage> createState() => _AccentPageState();
}

class _AccentPageState extends State<_AccentPage> {
  @override
  void initState() {
    super.initState();
    _AccentPage.accent.value = widget.initial;
    _AccentPage.visible.value = true;
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: Listenable.merge([_AccentPage.accent, _AccentPage.visible]),
    builder: (context, _) => !_AccentPage.visible.value
        ? const SizedBox()
        : CTheme.override(
            (theme) => theme.copyWith(radii: const CRadii(2)),
            child: CTheme.override(
              (theme) => theme.withAccent(_AccentPage.accent.value),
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
