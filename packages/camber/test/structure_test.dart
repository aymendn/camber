import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _destinations = <CDestination<int>>[
  CDestination('Inbox', value: 0, icon: SizedBox(), badge: 104),
  CDestination(
    'Saved',
    value: 1,
    icon: SizedBox(),
    selectedIcon: Text('*'),
    badge: 0,
  ),
];

void main() {
  testWidgets('a list inside of a page has no second safe area', (
    tester,
  ) async {
    late EdgeInsets padding;
    await pumpPage(
      tester,
      CScaffold(
        title: 'Home',
        children: [
          Builder(
            builder: (context) {
              padding = MediaQuery.paddingOf(context);
              return const Text('Content');
            },
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(10, 40, 10, 30),
    );
    expect(padding, EdgeInsets.zero);
  });

  testWidgets('the route supplies a back button only when it can pop', (
    tester,
  ) async {
    const bar = CAppBar('Mail');
    const screen = CScaffold.custom(appBar: bar, child: SizedBox());
    await pumpPage(tester, screen, direction: .rtl);
    final back = find.bySemanticsLabel('Back');
    expect(back, findsNothing);
    Navigator.push(
      page,
      CPageRoute<void>(transition: .slide, builder: (_) => screen),
    );
    await tester.pumpAndSettle();
    expect(tester.getCenter(back).dx, greaterThan(350));
    expect(tester.getSize(back).shortestSide, greaterThanOrEqualTo(44));
    await tester.tap(back);
    await tester.pumpAndSettle();
    expect(back, findsNothing);
    expect(find.text('Mail'), findsOneWidget);
  });

  testWidgets(
    'the title stretches, collapses, then stays centered over content',
    (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pumpPage(
        tester,
        CustomScrollView(
          controller: scroll,
          physics: const BouncingScrollPhysics(),
          slivers: const [
            CAppBar.sliver('Mail'),
            SliverToBoxAdapter(child: SizedBox(height: 1800)),
          ],
        ),
        padding: const EdgeInsets.only(top: 30),
      );
      final title = find.text('Mail');
      final expanded = tester.getRect(title);
      expect(expanded.left, 20);
      final drag = await tester.startGesture(const Offset(160, 200));
      await drag.moveBy(const Offset(0, 100));
      await tester.pump();
      expect(tester.getTopLeft(title).dy, greaterThan(expanded.top));
      await drag.up();
      await tester.pumpAndSettle();
      scroll.jumpTo(28);
      await tester.pump();
      expect(
        tester.getCenter(title).dx,
        inExclusiveRange(expanded.center.dx, 200),
      );
      scroll.jumpTo(150);
      await tester.pumpAndSettle();
      expect(tester.getCenter(title), const Offset(200, 58));
      expect(tester.getSize(title).height, lessThan(expanded.height));
      expect(
        tester.widget<BackdropFilter>(find.byType(BackdropFilter)).enabled,
        isTrue,
      );
    },
  );

  testWidgets('safe areas, bars and keyboard leave both ends reachable', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold.custom(
        appBar: const CAppBar('Inbox'),
        bottomBar: CNavigationBar(
          value: 0,
          destinations: _destinations,
          onChanged: (_) {},
        ),
        child: ListView.builder(
          itemExtent: 60,
          itemCount: 20,
          itemBuilder: (_, i) => Text('Row $i'),
        ),
      ),
      padding: const EdgeInsets.only(top: 20, bottom: 16),
    );
    await tester.pumpAndSettle();
    Iterable<bool> blur() => tester
        .widgetList<BackdropFilter>(find.byType(BackdropFilter))
        .map((filter) => filter.enabled);
    expect(blur(), [false, true]);
    expect(
      tester.getTopLeft(find.text('Row 0')).dy,
      tester.getBottomLeft(find.byType(CAppBar)).dy,
    );
    await tester.drag(find.byType(ListView), const Offset(0, -1000));
    await tester.pumpAndSettle();
    expect(blur(), [true, false]);
    expect(
      tester.getBottomLeft(find.text('Row 19')).dy,
      tester.getTopLeft(find.byType(CNavigationBar<int>)).dy,
    );
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(ListView)).height, 480);
    expect(find.text('Saved'), findsNothing);
  });

  testWidgets('five large labels, full spoken count and keyboard reselect', (
    tester,
  ) async {
    final changes = <int>[];
    await pumpPage(
      tester,
      MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(1.6)),
        child: CScaffold.custom(
          bottomBar: CNavigationBar(
            value: 1,
            onChanged: changes.add,
            destinations: const [
              ..._destinations,
              CDestination('Discover', value: 2, icon: SizedBox()),
              CDestination('Activity', value: 3, icon: SizedBox()),
              CDestination('Settings', value: 4, icon: SizedBox()),
            ],
          ),
          child: const SizedBox(),
        ),
      ),
      size: const Size(320, 568),
      direction: .rtl,
    );
    expect(find.text('*'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    expect(find.bySemanticsLabel('Inbox, 104'), findsOneWidget);
    expect(
      tester.getSemantics(find.bySemanticsLabel('Saved, new')),
      isSemantics(label: 'Saved, new', isSelected: true, hasTapAction: true),
    );
    expect(tester.getCenter(find.text('Inbox')).dx, greaterThan(250));
    await tester.tap(find.text('Saved'));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(changes, [1, 0]);
  });

  testWidgets('wide pages put the rail on the reading side', (tester) async {
    await pumpPage(
      tester,
      CScaffold.custom(
        bottomBar: CNavigationBar(
          value: 0,
          destinations: _destinations,
          onChanged: (_) {},
        ),
        child: const ColoredBox(color: red, key: ValueKey('body')),
      ),
      size: const Size(900, 600),
      direction: .rtl,
    );
    final body = tester.getRect(find.byKey(const ValueKey('body')));
    expect(tester.getCenter(find.text('Saved')).dx, greaterThan(body.right));
    expect(
      tester.getCenter(find.text('Saved')).dy,
      greaterThan(tester.getCenter(find.text('Inbox')).dy),
    );
    expect(body.height, 600);
  });
}
