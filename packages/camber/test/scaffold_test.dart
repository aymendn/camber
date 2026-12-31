import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const _safe = EdgeInsets.only(top: 30, bottom: 20);

Widget _box(String key, [double height = 100]) =>
    SizedBox(key: ValueKey(key), height: height, child: Text(key));

Rect _rect(WidgetTester tester, String key) =>
    tester.getRect(find.byKey(ValueKey(key)));

CNavigationBar<int> _navigation({ValueChanged<int>? onChanged}) =>
    CNavigationBar(
      value: 0,
      onChanged: onChanged ?? (_) {},
      destinations: const [
        CDestination('Home', value: 0, icon: SizedBox()),
        CDestination('Saved', value: 1, icon: SizedBox()),
      ],
    );

ScrollPosition _position(WidgetTester tester) =>
    tester.state<ScrollableState>(find.byType(Scrollable).first).position;

void main() {
  testWidgets('children get padding, spacing and full width', (tester) async {
    await pumpPage(
      tester,
      CScaffold(title: 'Home', children: [_box('a'), _box('b')]),
      padding: _safe,
    );
    final a = _rect(tester, 'a');
    // 30 safe, 56 bar, 56 large title, 16 padding.
    expect(a, const Rect.fromLTWH(20, 158, 360, 100));
    expect(_rect(tester, 'b').top, a.bottom + 16);
    expect(tester.getTopLeft(find.text('Home')).dx, 20);
    expect(_position(tester).maxScrollExtent, 0);
  });

  testWidgets('Spacer and Expanded fill the screen, then give way', (
    tester,
  ) async {
    Widget page(double height) => CScaffold(
      children: [
        _box('top', height),
        const Spacer(),
        const Expanded(
          child: ColoredBox(key: ValueKey('fill'), color: red),
        ),
        _box('end'),
      ],
    );
    await pumpPage(tester, page(100), padding: _safe);
    expect(_rect(tester, 'end').bottom, 800 - 20 - 16);
    expect(_rect(tester, 'fill').height, greaterThan(200));
    expect(_position(tester).maxScrollExtent, 0);

    await pumpPage(tester, page(900), padding: _safe);
    expect(_rect(tester, 'fill').height, 0);
    expect(_position(tester).maxScrollExtent, greaterThan(200));
    expect(tester.takeException(), isNull);
  });

  testWidgets('an Expanded child that needs more than its share gets it', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        spacing: 0,
        padding: EdgeInsets.zero,
        children: [
          Expanded(child: _box('tall', 700)),
          const Expanded(child: SizedBox(key: ValueKey('rest'))),
        ],
      ),
    );
    expect(_rect(tester, 'tall').height, 700);
    expect(_rect(tester, 'rest').height, 100);
  });

  testWidgets('align centers short content between the bars', (tester) async {
    await pumpPage(
      tester,
      CScaffold(align: .center, children: [_box('a')]),
      padding: _safe,
    );
    expect(_rect(tester, 'a').center.dy, 405);
  });

  testWidgets('CBleed reaches the edges, among children and slivers', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        children: [
          _box('a'),
          CBleed(child: _box('b')),
        ],
      ),
    );
    expect(_rect(tester, 'a').width, 360);
    expect(_rect(tester, 'b').width, 400);
    await pumpPage(
      tester,
      CScaffold.slivers(
        slivers: [
          SliverToBoxAdapter(child: _box('a')),
          CBleed(child: SliverToBoxAdapter(child: _box('b'))),
        ],
      ),
    );
    expect(_rect(tester, 'a').width, 360);
    expect(_rect(tester, 'b').width, 400);
    expect(_rect(tester, 'b').top, _rect(tester, 'a').bottom + 16);
  });

  testWidgets('wide screens keep the content readable, title included', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(title: 'Home', children: [_box('a')]),
      size: const Size(1200, 800),
    );
    expect(_rect(tester, 'a').width, 640);
    expect(_rect(tester, 'a').center.dx, 600);
    expect(tester.getTopLeft(find.text('Home')).dx, moreOrLessEquals(280));
  });

  testWidgets('the title folds, and never rests half open', (tester) async {
    await pumpPage(
      tester,
      CScaffold(title: 'Home', children: [_box('a', 2000)]),
      padding: _safe,
    );
    final title = find.text('Home');
    final open = tester.getRect(title);
    await tester.drag(find.byType(CScaffold), const Offset(0, -45));
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, anyOf(0, 56));

    _position(tester).jumpTo(20);
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, 0);
    expect(tester.getRect(title), open);

    _position(tester).jumpTo(40);
    await tester.pumpAndSettle();
    expect(_position(tester).pixels, 56);
    expect(tester.getCenter(title), const Offset(200, 58));
    // The content is right below the folded bar.
    expect(_rect(tester, 'a').top, 30 + 56 + 16);
  });

  testWidgets('only the first page has a large title', (tester) async {
    CScaffold build() => CScaffold(title: 'Home', children: [_box('a')]);
    await pumpPage(tester, build(), padding: _safe);
    expect(_rect(tester, 'a').top, 158);
    Navigator.push(page, CPageRoute<void>(builder: (_) => build()));
    await tester.pumpAndSettle();
    expect(_rect(tester, 'a').top, 102);
    expect(find.bySemanticsLabel('Back'), findsOneWidget);
  });

  testWidgets('a list builds only what is visible, or its empty state', (
    tester,
  ) async {
    var built = 0;
    Widget page(int count) => CScaffold.list(
      title: 'Rows',
      itemCount: count,
      itemBuilder: (_, i) {
        built++;
        return _box('$i');
      },
      empty: const Text('Nothing here'),
    );
    await pumpPage(tester, page(1000));
    expect(built, lessThan(20));
    expect(_rect(tester, '1').top, _rect(tester, '0').bottom + 16);
    await pumpPage(tester, page(0));
    expect(
      tester.getCenter(find.text('Nothing here')).dy,
      moreOrLessEquals(456, epsilon: 1),
    );
  });

  testWidgets('pinned slivers stop below the app bar', (tester) async {
    await pumpPage(
      tester,
      CScaffold.slivers(
        title: 'Home',
        slivers: [
          SliverToBoxAdapter(child: _box('a', 300)),
          SliverPersistentHeader(pinned: true, delegate: _Sticky()),
          SliverToBoxAdapter(child: _box('b', 2000)),
        ],
      ),
      padding: _safe,
    );
    _position(tester).jumpTo(900);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'sticky').top, 86);
  });

  testWidgets('a section pushes the pinned header before it away', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold.slivers(
        title: 'Home',
        spacing: 0,
        slivers: [
          for (final name in ['a', 'b'])
            SliverMainAxisGroup(
              slivers: [
                PinnedHeaderSliver(child: _box('$name title', 40)),
                SliverToBoxAdapter(child: _box(name, 1000)),
              ],
            ),
        ],
      ),
      padding: _safe,
    );
    _position(tester).jumpTo(500);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'a title').top, 86);
    _position(tester).jumpTo(1400);
    await tester.pumpAndSettle();
    expect(_rect(tester, 'b title').top, 86);
    expect(find.byKey(const ValueKey('a title')).hitTestable(), findsNothing);
  });

  testWidgets('the footer rides on the keyboard and focus clears it', (
    tester,
  ) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpPage(
      tester,
      CScaffold(
        title: 'Form',
        footer: _box('save', 48),
        bottomBar: _navigation(),
        children: [
          _box('a', 500),
          CTextField(focusNode: focus, key: const ValueKey('field')),
          _box('b', 600),
        ],
      ),
      padding: _safe,
    );
    await tester.pumpAndSettle();
    final navigation = tester.getRect(find.byType(CNavigationBar<int>));
    expect(navigation.bottom, 800);
    expect(_rect(tester, 'save').bottom, navigation.top - 12);

    focus.requestFocus();
    // The keyboard comes up over several frames.
    for (final height in [80.0, 200.0, 300.0]) {
      tester.view.viewInsets = FakeViewPadding(bottom: height);
      await tester.pump(const Duration(milliseconds: 16));
    }
    await tester.pumpAndSettle();
    expect(find.byType(CNavigationBar<int>), findsNothing);
    expect(_rect(tester, 'save').bottom, lessThanOrEqualTo(500 - 12));
    expect(
      _rect(tester, 'field').bottom,
      lessThanOrEqualTo(_rect(tester, 'save').top),
    );
    expect(_rect(tester, 'field').top, greaterThan(86));
  });

  testWidgets('bars hide on the way down and return on the way up', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        title: 'Home',
        hideBarsOnScroll: true,
        bottomBar: _navigation(),
        children: [_box('a', 4000)],
      ),
      padding: _safe,
    );
    double bar() => tester.getRect(find.byType(CNavigationBar<int>)).top;
    final top = bar();
    await tester.drag(find.byType(CScaffold), const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(bar(), 800);
    await tester.drag(find.byType(CScaffold), const Offset(0, 60));
    await tester.pumpAndSettle();
    expect(bar(), top);
  });

  testWidgets('a status bar tap or a reselect scrolls the visible page up', (
    tester,
  ) async {
    final chosen = <int>[];
    await pumpPage(
      tester,
      CScaffold.custom(
        bottomBar: _navigation(onChanged: chosen.add),
        child: IndexedStack(
          index: 1,
          children: [
            CScaffold(children: [_box('hidden', 3000)]),
            CScaffold(title: 'Shown', children: [_box('shown', 3000)]),
          ],
        ),
      ),
    );
    final positions = tester
        .stateList<ScrollableState>(
          find.byType(Scrollable, skipOffstage: false),
        )
        .map((state) => state.position)
        .toList();
    for (final position in positions) {
      position.jumpTo(500);
    }
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(chosen, [0]);
    expect(positions.map((p) => p.pixels), unorderedEquals([500, 0]));

    positions.last.jumpTo(500);
    await tester.pump();
    await tester.binding.defaultBinaryMessenger.handlePlatformMessage(
      SystemChannels.statusBar.name,
      SystemChannels.statusBar.codec.encodeMethodCall(
        const MethodCall('handleScrollToTop'),
      ),
      (_) {},
    );
    await tester.pumpAndSettle();
    expect(positions.last.pixels, 0);
  });

  testWidgets('pulling refreshes below the bar', (tester) async {
    var refreshed = 0;
    await pumpPage(
      tester,
      CScaffold(
        title: 'Home',
        onRefresh: () async => refreshed++,
        children: [_box('a')],
      ),
    );
    await tester.drag(find.byKey(const ValueKey('a')), const Offset(0, 300));
    await tester.pumpAndSettle();
    expect(refreshed, 1);
  });

  testWidgets('a cover opens the bar, turns the title white and folds away', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        appBar: const CAppBar(
          'Rome',
          cover: ColoredBox(color: red, key: ValueKey('cover')),
          bottom: SizedBox(key: ValueKey('tabs'), height: 40),
        ),
        children: [_box('a', 2000)],
      ),
      padding: _safe,
    );
    Color? color() =>
        DefaultTextStyle.of(tester.element(find.text('Rome'))).style.color;
    expect(_rect(tester, 'cover').height, 280);
    expect(_rect(tester, 'tabs').top, 284);
    expect(color(), const Color(0xFFFFFFFF));
    expect(
      CTheme.of(tester.element(find.text('Rome'))).colors.foreground,
      const Color(0xFFFFFFFF),
    );
    _position(tester).jumpTo(600);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('cover')), findsNothing);
    expect(_rect(tester, 'tabs').top, 90);
    expect(color(), CThemeValues(Brightness.light).colors.foreground);
  });

  testWidgets('the footer and floating action come and go with motion', (
    tester,
  ) async {
    Widget page({required bool there}) => CScaffold(
      footer: there ? _box('save', 48) : null,
      floating: there ? _box('add', 56) : null,
      children: [_box('a')],
    );
    await pumpPage(tester, page(there: false));
    await pumpPage(tester, page(there: true));
    await tester.pump(const Duration(milliseconds: 60));
    final early = _rect(tester, 'save').top;
    await tester.pumpAndSettle();
    expect(_rect(tester, 'save').top, lessThan(early));
    expect(_rect(tester, 'add').right, 384);
    await pumpPage(tester, page(there: false));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('save')), findsNothing);
    expect(find.byKey(const ValueKey('add')).hitTestable(), findsNothing);
  });

  testWidgets('without side padding, only the bars keep their distance', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        title: 'Home',
        padding: EdgeInsets.zero,
        footer: _box('save', 48),
        children: [_box('a')],
      ),
    );
    expect(_rect(tester, 'a').left, 0);
    expect(_rect(tester, 'save').left, 20);
    expect(_rect(tester, 'save').width, 360);
    expect(tester.getTopLeft(find.text('Home')).dx, 20);
  });

  testWidgets('one theme style reaches every page', (tester) async {
    await pumpPage(
      tester,
      CScaffold(children: [_box('a')]),
      theme: const CThemeData(
        styles: [CScaffoldStyle(padding: EdgeInsets.all(8), spacing: 4)],
      ),
    );
    expect(_rect(tester, 'a').left, 8);
  });

  testWidgets('works right-to-left, with big text on a tiny screen', (
    tester,
  ) async {
    await pumpPage(
      tester,
      MediaQuery(
        data: const MediaQueryData(
          size: Size(280, 400),
          textScaler: TextScaler.linear(2),
        ),
        child: CScaffold(
          title: 'A rather long title',
          footer: _box('save', 48),
          bottomBar: _navigation(),
          floating: _box('add', 40),
          children: [_box('a')],
        ),
      ),
      size: const Size(280, 400),
      direction: .rtl,
    );
    await tester.pumpAndSettle();
    expect(tester.getTopRight(find.text('A rather long title')).dx, 260);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the clock is readable over a dark page', (tester) async {
    await pumpPage(
      tester,
      const CScaffold(title: 'Home', children: []),
      mode: CThemeMode.dark,
    );
    expect(
      tester
          .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
            find.byType(AnnotatedRegion<SystemUiOverlayStyle>).last,
          )
          .value
          .statusBarIconBrightness,
      Brightness.light,
    );
  });
}

class _Sticky extends SliverPersistentHeaderDelegate {
  @override
  double get minExtent => 40;
  @override
  double get maxExtent => 40;
  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) =>
      _box('sticky', 40);
  @override
  bool shouldRebuild(_Sticky oldDelegate) => false;
}
