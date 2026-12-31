import 'dart:ui' show Tristate;

import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const icon = SizedBox.square(dimension: 20);

/// Keeps count of how often it was made.
class Counted extends StatefulWidget {
  const new(this.text, {super.key});

  final String text;

  @override
  State<Counted> createState() => _CountedState();
}

class _CountedState extends State<Counted> {
  int taps = 0;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => setState(() => taps++),
    child: Text('${widget.text} $taps'),
  );
}

void main() {
  group('CApp', () {
    testWidgets('starts from routes without a home', (tester) async {
      await tester.pumpWidget(
        CApp(
          routes: {
            '/': (_) => const Text('Start'),
            '/late': (_) => const Text('Late'),
          },
          initialRoute: '/late',
          onUnknownRoute: (settings) =>
              CPageRoute(builder: (_) => Text('No ${settings.name}')),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Late'), findsOneWidget);
      tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/x');
      await tester.pumpAndSettle();
      expect(find.text('No /x'), findsOneWidget);
    });

    testWidgets('flies heroes between pages', (tester) async {
      const photo = Hero(tag: 'photo', child: SizedBox.square(dimension: 40));
      await tester.pumpWidget(
        const CApp(
          home: Align(alignment: Alignment.topLeft, child: photo),
        ),
      );
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator
          .push(CPageRoute<void>(builder: (_) => const Center(child: photo)))
          .ignore();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // In flight, it is in neither of the two pages.
      expect(
        find.descendant(of: find.byType(Hero), matching: find.byType(SizedBox)),
        findsWidgets,
      );
      expect(
        HeroControllerScope.maybeOf(navigator.context),
        isA<HeroController>(),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('scrolls the way it is told', (tester) async {
      const behavior = ScrollBehavior();
      late ScrollBehavior found;
      await tester.pumpWidget(
        CApp(
          scrollBehavior: behavior,
          home: Builder(
            builder: (context) {
              found = ScrollConfiguration.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(found, behavior);
    });
  });

  group('CAppBar', () {
    testWidgets('shows its bottom and takes its own height alone', (
      tester,
    ) async {
      await pumpPage(
        tester,
        ListView(
          children: const [
            CAppBar('Title', size: .large, bottom: Text('Search')),
            CAppBar('Trip', cover: ColoredBox(color: red)),
          ],
        ),
      );
      expect(find.text('Search'), findsOneWidget);
      expect(tester.getSize(find.byType(CAppBar).last).height, 280);
      expect(
        tester.getTopLeft(find.text('Search')).dy,
        greaterThan(tester.getBottomLeft(find.text('Title')).dy),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('puts the description under the title', (tester) async {
      await pumpPage(
        tester,
        const Column(children: [CAppBar('Title', description: 'Online')]),
      );
      final title = tester.getRect(find.text('Title'));
      final below = tester.getRect(find.text('Online'));
      expect(below.top, greaterThanOrEqualTo(title.bottom - .1));
      expect(below.center.dx, closeTo(title.center.dx, 1));
      expect(
        below.bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(CAppBar)).bottom),
      );
    });

    testWidgets('onBack replaces going back', (tester) async {
      var backs = 0;
      await pumpPage(
        tester,
        CScaffold(
          appBar: CAppBar(
            'Edit',
            onBack: () => backs++,
            actionsSpacing: 12,
            actions: const [
              SizedBox.square(key: Key('a'), dimension: 20),
              SizedBox.square(key: Key('b'), dimension: 20),
            ],
          ),
          children: const [],
        ),
      );
      await tester.tap(find.bySemanticsLabel('Back'));
      expect(backs, 1);
      expect(
        tester.getTopLeft(find.byKey(const Key('b'))).dx -
            tester.getTopRight(find.byKey(const Key('a'))).dx,
        12,
      );
    });
  });

  group('CScaffold', () {
    const places = [
      CDestination('Home', value: 1, icon: icon),
      CDestination('Orders', value: 2, icon: icon),
    ];

    testWidgets('the rail leaves room for a notch only once', (tester) async {
      await pumpPage(
        tester,
        CScaffold(
          bottomBar: CNavigationBar(
            value: 1,
            onChanged: (_) {},
            destinations: places,
          ),
          children: const [],
        ),
        size: const Size(900, 400),
        padding: const EdgeInsets.symmetric(horizontal: 44),
      );
      final item = tester.getRect(find.text('Orders'));
      expect(item.left, greaterThan(44));
      expect(item.center.dx, closeTo(44 + 48, 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('the keyboard does not reset the bottom bar', (tester) async {
      Widget scaffold() => const CScaffold(
        bottomBar: SizedBox(height: 60, child: Counted('Bar')),
        children: [],
      );
      await pumpPage(tester, scaffold());
      await tester.tap(find.text('Bar 0'));
      await tester.pump();
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(find.text('Bar 1'), findsNothing);
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      expect(find.text('Bar 1').hitTestable(), findsOneWidget);
    });

    testWidgets('the keyboard can cover the page', (tester) async {
      await pumpPage(
        tester,
        const CScaffold(
          resizeToAvoidBottomInset: false,
          footer: Text('Footer'),
          children: [],
        ),
      );
      final before = tester.getRect(find.text('Footer'));
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Footer')), before);
    });

    testWidgets('refreshes from code', (tester) async {
      var refreshes = 0;
      final controller = CRefreshController();
      await pumpPage(
        tester,
        CScaffold(
          refreshController: controller,
          onRefresh: () async => refreshes++,
          children: const [Text('Row')],
        ),
      );
      controller.refresh().ignore();
      await tester.pumpAndSettle();
      expect(refreshes, 1);
    });

    testWidgets('a see-through page asks for readable system icons', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const CScaffold(
          style: .new(background: .transparent),
          children: [],
        ),
      );
      final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
        find.byType(AnnotatedRegion<SystemUiOverlayStyle>).first,
      );
      expect(region.value.statusBarIconBrightness, Brightness.dark);
    });
  });

  group('CNavigationBar', () {
    Widget bar({
      CLabelVisibility labels = .always,
      CNavigationBarStyle? style,
    }) => Align(
      alignment: Alignment.bottomCenter,
      child: Held(
        1,
        (value, set) => CNavigationBar(
          value: value,
          onChanged: set,
          labelVisibility: labels,
          style: style,
          destinations: const [
            CDestination('Home', value: 1, icon: icon),
            CDestination('Orders', value: 2, icon: icon, badge: 1200),
          ],
        ),
      ),
    );

    testWidgets('shows fewer labels when asked, but reads all', (tester) async {
      await pumpPage(tester, bar(labels: .selected));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Orders'), findsNothing);
      await tester.tap(find.bySemanticsLabel(RegExp('Orders')));
      await tester.pumpAndSettle();
      expect(find.text('Orders'), findsOneWidget);
      expect(find.text('Home'), findsNothing);
      expect(find.bySemanticsLabel('Home'), findsOneWidget);

      final tall = tester.getSize(find.byType(CNavigationBar<int>)).height;
      await pumpPage(tester, bar(labels: .never));
      await tester.pumpAndSettle();
      expect(find.text('Home'), findsNothing);
      expect(
        tester.getSize(find.byType(CNavigationBar<int>)).height,
        lessThan(tall),
      );
    });

    testWidgets('makes room for a large font, and pads the bar', (
      tester,
    ) async {
      await pumpPage(tester, bar());
      final height = tester.getSize(find.byType(CNavigationBar<int>)).height;
      await pumpPage(
        tester,
        bar(
          style: const .new(
            item: .new(text: TextStyle(fontSize: 28, height: 1.5)),
            variants: {
              .attached: .new(
                bar: .new(radius: .lg, padding: .only(top: 10)),
              ),
            },
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.getSize(find.byType(CNavigationBar<int>)).height,
        greaterThan(height + 20),
      );
    });
  });

  group('CTabs', () {
    Widget tabs({List<String>? log, bool enabled = false}) => Center(
      child: Held(
        'a',
        (value, set) => CTabs(
          value: value,
          onChanged: (next) {
            log?.add(next);
            set(next);
          },
          tabs: [
            const CTab('A', value: 'a'),
            CTab('B', value: 'b', enabled: enabled),
            const CTab('C', value: 'c', badge: 4),
          ],
        ),
      ),
    );

    testWidgets('arrow keys, Home and End select', (tester) async {
      final log = <String>[];
      await pumpPage(tester, tabs(log: log));
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await press(.tab);
      await press(.arrowRight);
      await press(.arrowRight);
      await press(.end);
      await press(.home);
      await press(.arrowLeft);
      expect(log, ['c', 'a', 'c', 'a', 'c']);
    });

    testWidgets('are one stop for the tab key', (tester) async {
      final after = FocusNode();
      addTearDown(after.dispose);
      await pumpPage(
        tester,
        Column(
          children: [
            tabs(enabled: true),
            CButton('Next', onPressed: () {}, focusNode: after),
          ],
        ),
      );
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(after.hasFocus, false);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(after.hasFocus, true);
    });

    testWidgets('sizes, variants and numbers', (tester) async {
      Widget build(CSize size) => SizedTabs(size: size);
      await pumpPage(tester, Center(child: build(.sm)));
      final small = tester.getSize(find.byType(CTabs<int>)).height;
      await pumpPage(tester, Center(child: build(.lg)));
      expect(
        tester.getSize(find.byType(CTabs<int>)).height,
        greaterThan(small),
      );
    });

    testWidgets('a count on a colored segment is readable', (tester) async {
      await pumpPage(
        tester,
        Center(
          child: CTabs(
            value: 1,
            onChanged: (_) {},
            color: .accent,
            tabs: const [CTab('One', value: 1, badge: 7)],
          ),
        ),
      );
      Color? color(String text) => tester
          .renderObject<RenderParagraph>(find.text(text))
          .text
          .style!
          .color;
      expect(color('7'), color('One'));
    });

    testWidgets('tabs can go', (tester) async {
      Widget build(int count) => Center(
        child: CTabs(
          value: 0,
          onChanged: (_) {},
          tabs: [for (var i = 0; i < count; i++) CTab('T$i', value: i)],
        ),
      );
      await pumpPage(tester, build(3));
      await pumpPage(tester, build(1));
      await tester.pumpAndSettle();
      await pumpPage(tester, build(0));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('CTabView', () {
    Widget view(
      String value,
      List<String> names, {
      ValueChanged<String>? onChanged,
    }) => CTabView(
      value: value,
      onChanged: onChanged,
      swipeable: onChanged != null,
      children: {for (final name in names) name: Counted(name)},
    );

    testWidgets('keeps the view when tabs come and go before it', (
      tester,
    ) async {
      await pumpPage(tester, view('b', ['a', 'b']));
      await tester.tap(find.text('b 0'));
      await tester.pump();
      await pumpPage(tester, view('b', ['new', 'a', 'b', 'c']));
      expect(find.text('b 1').hitTestable(), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('b 1').hitTestable(), findsOneWidget);
      await pumpPage(tester, view('b', ['b', 'c']));
      expect(find.text('b 1').hitTestable(), findsOneWidget);
      // The one on screen goes, and the value with it.
      await pumpPage(tester, view('c', ['c']));
      await tester.pumpAndSettle();
      expect(find.text('c 0').hitTestable(), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('quick changes end at the right view', (tester) async {
      const names = ['a', 'b', 'c', 'd', 'e'];
      await pumpPage(tester, view('a', names));
      for (final path in [
        ['d', 'c'],
        ['a', 'e', 'd', 'a'],
        ['e', 'b', 'c'],
      ]) {
        for (final value in path) {
          await pumpPage(tester, view(value, names));
          await tester.pump(const Duration(milliseconds: 60));
        }
        await tester.pumpAndSettle();
        expect(find.text('${path.last} 0').hitTestable(), findsOneWidget);
      }
      expect(tester.takeException(), isNull);
    });

    testWidgets('a mouse can drag it', (tester) async {
      String? changed;
      await pumpPage(
        tester,
        view('a', ['a', 'b'], onChanged: (value) => changed = value),
      );
      await tester.drag(
        find.byType(CTabView<String>),
        const Offset(-300, 0),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pumpAndSettle();
      expect(changed, 'b');
    });
  });

  group('CPagination', () {
    testWidgets('names pages, goes to both ends and shows more of them', (
      tester,
    ) async {
      final log = <int>[];
      await pumpPage(
        tester,
        Center(
          child: CPagination(
            page: 10,
            pageCount: 20,
            onChanged: log.add,
            showFirstLast: true,
            boundaries: 2,
          ),
        ),
        size: const Size(900, 400),
      );
      expect(find.text('2'), findsOneWidget);
      expect(find.text('19'), findsOneWidget);
      expect(find.text('3'), findsNothing);
      await tester.tap(find.bySemanticsLabel('Page 11'));
      await tester.tap(find.bySemanticsLabel('First page'));
      await tester.tap(find.bySemanticsLabel('Last page'));
      expect(log, [11, 1, 20]);
    });

    testWidgets('fits, whatever its padding and font', (tester) async {
      for (final width in [120.0, 260.0, 400.0, 900.0]) {
        await pumpPage(
          tester,
          Center(
            child: CPagination(
              page: 500,
              pageCount: 1000,
              onChanged: (_) {},
              style: const .new(
                item: .new(
                  padding: .symmetric(horizontal: 12, vertical: 8),
                  text: TextStyle(fontSize: 26),
                ),
              ),
            ),
          ),
          size: Size(width, 400),
        );
        expect(tester.takeException(), isNull, reason: '$width');
      }
    });

    testWidgets('keeps its width near the ends', (tester) async {
      double? width;
      for (var page = 1; page <= 12; page++) {
        await pumpPage(
          tester,
          Center(
            child: CPagination(page: page, pageCount: 12, onChanged: (_) {}),
          ),
          size: const Size(900, 400),
        );
        final now = tester.getSize(find.byType(Row).first).width;
        expect(now, width ??= now);
        expect(find.text('$page'), findsOneWidget);
      }
    });
  });

  group('CBreadcrumb', () {
    testWidgets('only the last of equal steps is the current one', (
      tester,
    ) async {
      const same = CCrumb('Folder');
      await pumpPage(tester, const CBreadcrumb(items: [same, same]));
      final nodes = find.semantics.byLabel('Folder').evaluate().toList();
      expect(nodes, hasLength(2));
      expect(nodes.first.flagsCollection.isSelected, isNot(Tristate.isTrue));
      expect(nodes.last.flagsCollection.isSelected, Tristate.isTrue);
    });

    testWidgets('icons, separators and room for a finger', (tester) async {
      await pumpPage(
        tester,
        Center(
          child: CBreadcrumb(
            separator: const Text('/'),
            items: [
              CCrumb('Home', leading: icon, onPressed: () {}),
              const CCrumb('Now'),
            ],
          ),
        ),
      );
      expect(find.text('/'), findsOneWidget);
      expect(find.byWidget(icon), findsOneWidget);
      expect(
        tester.getSize(find.byType(CPressable)).height,
        greaterThanOrEqualTo(44),
      );
    });
  });

  group('CStepper', () {
    testWidgets('goes forward only when not linear', (tester) async {
      final log = <int>[];
      Widget build({required bool linear}) => CStepper(
        step: 1,
        linear: linear,
        onChanged: log.add,
        steps: const [
          CStep('One', error: 'Missing'),
          CStep('Two', icon: icon),
          CStep('Three'),
          CStep('Four', enabled: false),
        ],
      );
      await pumpPage(tester, build(linear: true));
      expect(find.text('Missing'), findsOneWidget);
      expect(find.byWidget(icon), findsOneWidget);
      await tester.tap(find.text('Three'), warnIfMissed: false);
      expect(log, isEmpty);
      await pumpPage(tester, build(linear: false));
      await tester.tap(find.text('Three'));
      await tester.tap(find.text('Four'), warnIfMissed: false);
      await tester.tap(find.text('One'));
      expect(log, [2, 0]);
    });

    testWidgets('dots leave room for a finger', (tester) async {
      final log = <int>[];
      await pumpPage(
        tester,
        Center(
          child: CStepper.dots(
            step: 2,
            count: 4,
            linear: false,
            onChanged: log.add,
          ),
        ),
      );
      final dots = find.byType(CPressable);
      expect(dots, findsNWidgets(3));
      expect(tester.getSize(dots.first), const Size(24, 44));
      await tester.tap(dots.last);
      expect(log, [3]);
    });
  });
}

/// Tabs with a look for one size.
class SizedTabs extends StatelessWidget {
  const new({required this.size, super.key});

  final CSize size;

  @override
  Widget build(BuildContext context) => CTabs(
    value: 1,
    onChanged: (_) {},
    size: size,
    color: .danger,
    style: const .new(
      sizes: {.lg: .new(tab: .new(padding: .all(20)))},
    ),
    tabs: const [CTab('One', value: 1), CTab('Two', value: 2, badge: 9)],
  );
}
