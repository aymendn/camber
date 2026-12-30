import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final physics in const [
    ClampingScrollPhysics(),
    BouncingScrollPhysics(),
    BouncingScrollPhysics(decelerationRate: ScrollDecelerationRate.fast),
  ]) {
    final name = physics is BouncingScrollPhysics
        ? physics.decelerationRate.name
        : 'clamped';
    testWidgets('short slivers pull, hold and return with $name physics', (
      tester,
    ) async {
      final done = Completer<void>();
      final controller = CRefreshController();
      var calls = 0;
      await pumpPage(
        tester,
        CRefresh(
          controller: controller,
          onRefresh: () {
            calls++;
            return done.future;
          },
          child: CustomScrollView(
            controller: ScrollController(),
            physics: physics,
            slivers: const [SliverToBoxAdapter(child: Text('Mail'))],
          ),
        ),
      );
      final mail = find.text('Mail');
      double top() => tester.getTopLeft(mail).dy;
      final gesture = await tester.startGesture(const Offset(100, 100));
      await gesture.moveBy(const Offset(0, 30));
      for (var i = 0; i < 15; i++) {
        await gesture.moveBy(const Offset(0, 10));
      }
      await tester.pump();
      expect(top(), greaterThan(50));
      expect(calls, 0);
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(calls, 1);
      expect(top(), closeTo(56, 1));
      final joined = controller.refresh();
      expect(calls, 1);
      done.complete();
      await joined;
      await tester.pumpAndSettle();
      expect(top(), 0);
    });
  }

  testWidgets('reversing cancels and a failed refresh can be retried', (
    tester,
  ) async {
    var calls = 0;
    final controller = CRefreshController();
    await pumpPage(
      tester,
      CRefresh(
        controller: controller,
        onRefresh: () async {
          if (++calls == 1) throw StateError('offline');
        },
        child: ListView(children: const [Text('Mail'), SizedBox(height: 1500)]),
      ),
    );
    final gesture = await tester.startGesture(const Offset(160, 100));
    await gesture.moveBy(const Offset(0, 30));
    await gesture.moveBy(const Offset(0, 160));
    await gesture.moveBy(const Offset(0, -140));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(calls, 0);
    expect(tester.getTopLeft(find.text('Mail')).dy, 0);
    await expectLater(controller.refresh(), throwsStateError);
    await tester.pumpAndSettle();
    await controller.refresh();
    await tester.pumpAndSettle();
    expect(calls, 2);
  });

  var pressed = '';
  Widget row(String label) => CSwipeActions(
    key: ValueKey(label),
    start: [
      CSwipeAction(
        icon: const SizedBox(),
        label: 'Read',
        onPressed: () => pressed = 'Read',
      ),
    ],
    end: [
      CSwipeAction(
        icon: const SizedBox(),
        label: 'Delete',
        dismisses: true,
        onPressed: () => pressed = 'Delete',
      ),
      CSwipeAction(
        icon: const SizedBox(),
        label: 'Star',
        onPressed: () => pressed = 'Star',
      ),
    ],
    child: SizedBox(height: 80, child: Text(label)),
  );
  setUp(() => pressed = '');

  testWidgets('pulling does not make the list set itself up again', (
    tester,
  ) async {
    var setups = 0;
    await pumpPage(
      tester,
      CRefresh(
        onRefresh: () async {},
        child: Builder(
          builder: (context) {
            ScrollConfiguration.of(context);
            setups++;
            return ListView(
              physics: const BouncingScrollPhysics(),
              children: const [SizedBox(height: 60)],
            );
          },
        ),
      ),
    );
    final before = setups;
    final drag = await tester.startGesture(const Offset(200, 200));
    for (var i = 0; i < 8; i++) {
      await drag.moveBy(const Offset(0, 15));
      await tester.pump();
    }
    await drag.up();
    await tester.pumpAndSettle();
    expect(setups, before);
  });

  testWidgets('one row stays open until a press or vertical scroll', (
    tester,
  ) async {
    await pumpPage(
      tester,
      ListView(children: [row('A'), row('B'), const SizedBox(height: 1000)]),
    );
    await tester.drag(find.text('A'), const Offset(-145, 0));
    await tester.pumpAndSettle();
    expect(find.text('Star'), findsOneWidget);
    await tester.drag(find.text('B'), const Offset(80, 0));
    await tester.pumpAndSettle();
    expect(find.text('Star'), findsNothing);
    expect(find.text('Read'), findsOneWidget);
    await tester.dragFrom(const Offset(190, 112), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsNothing);
    expect(tester.getTopLeft(find.text('B')).dy, lessThan(80));
    expect(pressed, isEmpty);
  });

  testWidgets('a second drag catches a moving row and can disarm deletion', (
    tester,
  ) async {
    await pumpPage(tester, ListView(children: [row('A')]));
    await tester.drag(find.text('A'), const Offset(-100, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    double left() => tester.getTopLeft(find.text('A')).dx;
    final before = left();
    expect(before, inExclusiveRange(-160, -100));
    final drag = await tester.startGesture(const Offset(225, 40));
    await drag.moveBy(const Offset(-30, 0));
    await tester.pump();
    expect(left(), closeTo(before - 30, .1));
    await drag.moveBy(const Offset(-150, 0));
    await tester.pump();
    await drag.moveBy(const Offset(140, 0));
    await drag.up();
    await tester.pumpAndSettle();
    expect(pressed, isEmpty);
    await tester.tap(find.text('Star'));
    await tester.pumpAndSettle();
    expect(pressed, 'Star');
    expect(left(), 0);
  });

  testWidgets('RTL full swipe slides out before collapsing', (tester) async {
    await pumpPage(
      tester,
      ListView(children: [row('A'), row('B')]),
      direction: .rtl,
    );
    await tester.dragFrom(const Offset(25, 40), const Offset(300, 0));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    expect(tester.getTopLeft(find.text('A')).dx, greaterThan(300));
    expect(tester.getTopLeft(find.text('B')).dy, 80);
    expect(pressed, isEmpty);
    await tester.pumpAndSettle();
    expect(pressed, 'Delete');
    expect(tester.getTopLeft(find.text('B')).dy, 0);
  });

  testWidgets('keyboard and semantics reach closed row actions', (
    tester,
  ) async {
    await pumpPage(tester, ListView(children: [row('A')]), still: true);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(pressed, 'Read');
    final node = tester.getSemantics(find.text('A'));
    final id = CustomSemanticsAction.getIdentifier(
      const CustomSemanticsAction(label: 'Star'),
    );
    node.owner!.performAction(node.id, SemanticsAction.customAction, id);
    await tester.pumpAndSettle();
    expect(pressed, 'Star');
  });

  testWidgets(
    'the route owns the back edge and the sheet keeps vertical drags',
    (tester) async {
      await pumpPage(tester, const SizedBox.expand());
      Navigator.push(
        page,
        CPageRoute<void>(
          transition: .slide,
          builder: (_) => ListView(children: [row('A')]),
        ),
      );
      await tester.pumpAndSettle();
      await tester.dragFrom(const Offset(5, 40), const Offset(310, 0));
      await tester.pumpAndSettle();
      expect(find.text('A'), findsNothing);
      expect(pressed, isEmpty);
      unawaited(
        showCSheet<void>(
          context: page,
          builder: (_) => CSheet(child: row('B')),
        ),
      );
      await tester.pumpAndSettle();
      await tester.drag(find.text('B'), const Offset(80, 0));
      await tester.pumpAndSettle();
      expect(find.text('Read'), findsOneWidget);
      await tester.drag(find.byType(CSwipeActions), const Offset(0, 220));
      await tester.pumpAndSettle();
      expect(find.text('B'), findsNothing);
    },
  );
}
