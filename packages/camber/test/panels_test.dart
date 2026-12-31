import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  const keys = [ValueKey('a'), ValueKey('b'), ValueKey('c')];
  const a = SizedBox.expand(key: ValueKey('a'));
  const b = SizedBox.expand(key: ValueKey('b'));
  const c = SizedBox.expand(key: ValueKey('c'));

  // Two dividers of 16 leave 600 for the panels.
  const size = Size(632, 400);
  List<double> widths(WidgetTester tester) => [
    for (final key in keys) tester.getSize(find.byKey(key)).width,
  ];
  Finder handle(int index) => find.byKey(ValueKey('handle $index'));

  Future<void> drag(WidgetTester tester, Finder finder, double by) async {
    final gesture = await tester.startGesture(tester.getCenter(finder));
    // Past the touch slop, which does not count.
    await gesture.moveBy(Offset(by.sign * 20, 0));
    await gesture.moveBy(Offset(by, 0));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();
  }

  testWidgets('fixed, limited and flexible panels share the space', (
    tester,
  ) async {
    final reported = <List<double>>[];
    final ended = <List<double>>[];
    await pumpPage(
      tester,
      size: size,
      CResizablePanels.multi(
        onSizesChanged: reported.add,
        onSizesChangeEnd: ended.add,
        panels: const [
          CResizablePanel(
            initialSize: 150,
            minSize: 100,
            maxSize: 200,
            child: a,
          ),
          CResizablePanel(minSize: 100, child: b),
          CResizablePanel(initialSize: 150, fixed: true, child: c),
        ],
      ),
    );
    expect(widths(tester), [150, 300, 150]);
    await drag(tester, handle(0), 30);
    expect(widths(tester), [180, 270, 150]);
    expect(ended, [
      [180, 270, 150],
    ]);
    await drag(tester, handle(0), 300);
    expect(widths(tester), [200, 250, 150]);
    final before = reported.length;
    await drag(tester, handle(0), 300);
    expect(reported.length, before, reason: 'nothing changed');
    // Nothing after the last divider can change.
    await drag(tester, handle(1), -100);
    expect(widths(tester), [200, 250, 150]);

    // The panels with pixels keep them, the others take the rest.
    tester.view.physicalSize = const Size(832, 400);
    await tester.pump();
    expect(widths(tester), [200, 450, 150]);
  });

  testWidgets('a panel collapses, and comes back at its size', (tester) async {
    final controller = CResizablePanelsController();
    await pumpPage(
      tester,
      size: size,
      CResizablePanels.multi(
        controller: controller,
        panels: const [
          CResizablePanel(
            initialSize: 160,
            minSize: 120,
            collapsible: true,
            child: a,
          ),
          CResizablePanel(child: b),
          CResizablePanel(child: c),
        ],
      ),
    );
    expect(controller.sizes, [160, 220, 220]);
    await drag(tester, handle(0), -80);
    expect(controller.isCollapsed(0), isFalse);
    expect(controller.sizes.first, 120);
    await drag(tester, handle(0), -110);
    expect(controller.isCollapsed(0), isTrue);
    expect(controller.sizes.first, 0);
    controller.expand(0);
    await tester.pumpAndSettle();
    expect(controller.sizes.first, 120);
    controller.resize(0, 200);
    await tester.pumpAndSettle();
    expect(controller.sizes.first, 200);
    final before = controller.sizes;
    controller.toggle(0);
    await tester.pumpAndSettle();
    expect(controller.sizes.first, 0);
    controller.toggle(0);
    await tester.pumpAndSettle();
    for (final (i, size) in controller.sizes.indexed) {
      expect(size, closeTo(before[i], .01));
    }
    controller.reset();
    await tester.pumpAndSettle();
    expect(controller.sizes, [160, 220, 220]);
  });

  testWidgets('two presses put the divider back', (tester) async {
    double? share;
    await pumpPage(
      tester,
      size: const Size(616, 400),
      CResizablePanels(
        initialFraction: .25,
        maxFirst: 300,
        onChanged: (value) => share = value,
        first: a,
        second: b,
      ),
    );
    await drag(tester, handle(0), 400);
    expect(share, .5);
    await tester.tap(handle(0));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.tap(handle(0));
    await tester.pumpAndSettle();
    expect(share, .25);
    expect(tester.getSize(find.byKey(keys.first)).width, 150);
  });

  testWidgets('a parent that keeps the fraction decides', (tester) async {
    final asked = <double>[];
    await pumpPage(
      tester,
      size: const Size(616, 400),
      CResizablePanels(fraction: .5, onChanged: asked.add, first: a, second: b),
    );
    await drag(tester, handle(0), 60);
    expect(asked.last, .6);
    expect(tester.getSize(find.byKey(keys.first)).width, 300);
  });

  testWidgets('arrow keys follow the reading direction', (tester) async {
    await pumpPage(
      tester,
      size: const Size(616, 400),
      direction: TextDirection.rtl,
      const CResizablePanels(minFirst: 100, first: a, second: b),
    );
    double width() => tester.getSize(find.byKey(keys.first)).width;
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pumpAndSettle();
    expect(width(), closeTo(316, .01));
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
    await tester.pumpAndSettle();
    expect(width(), closeTo(252, .01));
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pumpAndSettle();
    expect(width(), closeTo(100, .01));
    await drag(tester, handle(0), -50);
    expect(width(), closeTo(150, .01));
  });
}
