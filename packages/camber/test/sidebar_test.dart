import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  const icon = SizedBox.square(key: ValueKey('icon'), dimension: 20);
  const groups = [
    CSidebarGroup([
      CDestination('Home', value: 1, icon: icon),
      CDestination('Orders', value: 2, icon: SizedBox(), badge: 3),
    ], title: 'Shop'),
  ];
  final sidebar = find.byType(CSidebar<int>);

  Widget row(Widget child, {CSide side = CSide.start}) => Row(
    children: [
      if (side == CSide.start) child,
      const Expanded(child: SizedBox()),
      if (side == CSide.end) child,
    ],
  );

  for (final width in [48.0, 64.0, 80.0]) {
    for (final direction in TextDirection.values) {
      testWidgets('icons are in the middle at $width, ${direction.name}', (
        tester,
      ) async {
        await pumpPage(
          tester,
          size: const Size(800, 600),
          direction: direction,
          row(
            CSidebar(
              value: 1,
              onChanged: (_) {},
              collapsed: true,
              collapsedWidth: width,
              groups: groups,
            ),
          ),
        );
        expect(tester.getSize(sidebar).width, width);
        expect(
          tester.getCenter(find.byKey(const ValueKey('icon'))).dx,
          closeTo(tester.getCenter(sidebar).dx, .01),
        );
      });
    }
  }

  testWidgets('the button collapses and expands it', (tester) async {
    var collapsed = false;
    await pumpPage(
      tester,
      size: const Size(800, 600),
      StatefulBuilder(
        builder: (context, setState) => row(
          CSidebar(
            value: null,
            onChanged: (_) {},
            collapsed: collapsed,
            onCollapsedChanged: (value) => setState(() => collapsed = value),
            header: const Text('Full logo'),
            collapsedHeader: const Text('L'),
            groups: groups,
          ),
        ),
      ),
    );
    final semantics = tester.ensureSemantics();
    await tester.pump();
    expect(find.semantics.byLabel('Full logo'), findsOne);
    expect(find.semantics.byLabel('L'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Collapse'));
    await tester.pumpAndSettle();
    expect(collapsed, isTrue);
    expect(tester.getSize(sidebar).width, 64);
    expect(find.semantics.byLabel('Full logo'), findsNothing);
    expect(find.semantics.byLabel('Shop'), findsNothing);
    expect(find.semantics.byLabel('L'), findsOne);
    await tester.tap(find.bySemanticsLabel('Expand'));
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 248);
    semantics.dispose();
  });

  for (final side in [CSide.start, CSide.end]) {
    testWidgets('dragging the edge at the ${side.name} resizes', (
      tester,
    ) async {
      var collapsed = false;
      final widths = <double>[];
      await pumpPage(
        tester,
        size: const Size(800, 600),
        StatefulBuilder(
          builder: (context, setState) => row(
            side: side,
            CSidebar(
              value: 1,
              onChanged: (_) {},
              side: side,
              resizable: true,
              onWidthChanged: widths.add,
              collapsed: collapsed,
              onCollapsedChanged: (value) => setState(() => collapsed = value),
              groups: groups,
            ),
          ),
        ),
      );
      final sign = side == CSide.start ? 1.0 : -1.0;
      double width() => tester.getSize(sidebar).width;
      Offset edge() => side == CSide.start
          ? tester.getTopRight(sidebar) + const Offset(-4, 300)
          : tester.getTopLeft(sidebar) + const Offset(4, 300);
      Future<void> drag(double by) async {
        final gesture = await tester.startGesture(edge());
        await gesture.moveBy(Offset(by.sign * sign * 20, 0));
        await gesture.moveBy(Offset(by * sign, 0));
        await gesture.up();
        await tester.pumpAndSettle();
      }

      await drag(50);
      expect(width(), 298);
      expect(widths.last, 298);
      await drag(400);
      expect(width(), 400);
      await tester.tapAt(edge());
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tapAt(edge());
      await tester.pumpAndSettle();
      expect(width(), 248);
      await drag(-80);
      expect(width(), 180);
      await drag(-170);
      expect(collapsed, isTrue);
      expect(width(), 64);
      expect(widths.last, 180, reason: 'it comes back at this width');
    });
  }

  testWidgets('arrow keys resize it', (tester) async {
    await pumpPage(
      tester,
      size: const Size(800, 600),
      row(
        CSidebar<int>(
          value: 1,
          onChanged: (_) {},
          resizable: true,
          groups: const [],
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 264);
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 180);
  });

  testWidgets('a group can be opened from outside', (tester) async {
    bool? asked;
    Widget build({required bool open}) => row(
      CSidebar(
        value: 1,
        onChanged: (_) {},
        groups: [
          CSidebarGroup(
            const [CDestination('Home', value: 1, icon: icon)],
            title: 'Shop',
            expandable: true,
            open: open,
            onOpenChanged: (value) => asked = value,
          ),
        ],
      ),
    );
    await pumpPage(tester, size: const Size(800, 600), build(open: false));
    expect(find.text('Home').hitTestable(), findsNothing);
    await tester.tap(find.text('Shop'));
    await tester.pumpAndSettle();
    expect(asked, isTrue);
    expect(find.text('Home').hitTestable(), findsNothing);
    await pumpPage(tester, size: const Size(800, 600), build(open: true));
    await tester.pumpAndSettle();
    expect(find.text('Home').hitTestable(), findsOne);
  });

  testWidgets('in a drawer it leaves a part of the page', (tester) async {
    await pumpPage(tester, size: const Size(280, 600), const SizedBox.expand());
    CDrawer.show<void>(
      page,
      builder: (_) => CSidebar(value: 1, onChanged: (_) {}, groups: groups),
    ).ignore();
    await tester.pumpAndSettle();
    expect(tester.getSize(sidebar).width, 232);
  });
}
