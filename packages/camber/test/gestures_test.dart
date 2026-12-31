import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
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
        'Read',
        icon: const SizedBox(),
        onPressed: () => pressed = 'Read',
      ),
    ],
    end: [
      CSwipeAction(
        'Delete',
        icon: const SizedBox(),
        dismisses: true,
        onPressed: () => pressed = 'Delete',
      ),
      CSwipeAction(
        'Star',
        icon: const SizedBox(),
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

  group('CRefresh', () {
    late CRefreshController controller;
    late int calls;
    late Completer<void> done;
    setUp(() {
      controller = CRefreshController();
      calls = 0;
    });
    Widget refresh({
      bool enabled = true,
      bool reverse = false,
      CRefreshVariant? variant,
      CRefreshIndicatorBuilder? indicatorBuilder,
    }) => CRefresh(
      controller: controller,
      enabled: enabled,
      variant: variant,
      indicatorBuilder: indicatorBuilder,
      onRefresh: () {
        calls++;
        return (done = Completer<void>()).future;
      },
      child: ListView(
        reverse: reverse,
        physics: const ClampingScrollPhysics(),
        children: const [SizedBox(height: 60, child: Text('Mail'))],
      ),
    );
    double top(WidgetTester tester) => tester.getTopLeft(find.text('Mail')).dy;

    testWidgets('disabled, only the controller works', (tester) async {
      await pumpPage(tester, refresh(enabled: false));
      await tester.drag(find.text('Mail'), const Offset(0, 300));
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(controller.isRefreshing.value, isFalse);
      final refreshed = controller.refresh();
      expect(controller.isRefreshing.value, isTrue);
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(top(tester), closeTo(56, 1));
      done.complete();
      await refreshed;
      expect(controller.isRefreshing.value, isFalse);
      await tester.pumpAndSettle();
      expect(top(tester), 0);
    });

    testWidgets('leaving while it loads is fine', (tester) async {
      await pumpPage(
        tester,
        Column(
          children: [
            ValueListenableBuilder(
              valueListenable: controller.isRefreshing,
              builder: (_, value, _) => Text('$value'),
            ),
            Expanded(child: refresh()),
          ],
        ),
      );
      unawaited(controller.refresh());
      await tester.pump();
      expect(find.text('true'), findsOne);
      await pumpPage(
        tester,
        Column(
          children: [
            ValueListenableBuilder(
              valueListenable: controller.isRefreshing,
              builder: (_, value, _) => Text('$value'),
            ),
          ],
        ),
      );
      await tester.pump();
      expect(find.text('false'), findsOne);
      done.complete();
      await tester.pumpAndSettle();
    });

    testWidgets('it waits for the last finger', (tester) async {
      await pumpPage(tester, refresh());
      final first = await tester.startGesture(const Offset(100, 30));
      final second = await tester.startGesture(const Offset(200, 30));
      await second.moveBy(const Offset(0, 30));
      await second.moveBy(const Offset(0, 200));
      await first.up();
      await tester.pump();
      expect(calls, 0);
      await second.up();
      expect(calls, 1);
      done.complete();
      await tester.pumpAndSettle();
    });

    for (final kind in [PointerDeviceKind.mouse, PointerDeviceKind.trackpad]) {
      testWidgets('a ${kind.name} pulls', (tester) async {
        await pumpPage(tester, refresh());
        final gesture = await tester.createGesture(kind: kind);
        const at = Offset(100, 30);
        if (kind == PointerDeviceKind.trackpad) {
          await gesture.panZoomStart(at);
          await gesture.panZoomUpdate(at, pan: const Offset(0, 40));
          await gesture.panZoomUpdate(at, pan: const Offset(0, 240));
          await gesture.panZoomEnd();
        } else {
          await gesture.down(at);
          await gesture.moveBy(const Offset(0, 40));
          await gesture.moveBy(const Offset(0, 200));
          await gesture.up();
        }
        expect(calls, 1);
        done.complete();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a reversed list can be pulled and let go', (tester) async {
      await pumpPage(tester, refresh(reverse: true));
      final start = top(tester);
      final gesture = await tester.startGesture(const Offset(100, 300));
      await gesture.moveBy(const Offset(0, 30));
      await gesture.moveBy(const Offset(0, 200));
      await tester.pump();
      expect(top(tester), greaterThan(start + 56));
      await gesture.moveBy(const Offset(0, -180));
      await tester.pump();
      expect(top(tester), lessThan(start + 56));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(calls, 0);
      expect(top(tester), start);
    });

    testWidgets('a cancelled pull goes straight back', (tester) async {
      await pumpPage(tester, refresh());
      final gesture = await tester.startGesture(const Offset(100, 30));
      await gesture.moveBy(const Offset(0, 30));
      for (var i = 1; i < 6; i++) {
        await gesture.moveBy(
          const Offset(0, 14),
          timeStamp: Duration(milliseconds: i * 8),
        );
      }
      await tester.pump();
      var last = top(tester);
      expect(last, greaterThan(0));
      await gesture.up(timeStamp: const Duration(milliseconds: 48));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        expect(top(tester), lessThanOrEqualTo(last));
        last = top(tester);
      }
      await tester.pumpAndSettle();
      expect(calls, 0);
    });

    testWidgets('a pill and your own indicator follow the phases', (
      tester,
    ) async {
      final phases = <CRefreshPhase>[];
      for (final own in [false, true]) {
        await pumpPage(
          tester,
          refresh(
            variant: .pill,
            indicatorBuilder: own
                ? (_, phase, progress) {
                    if (phases.lastOrNull != phase) phases.add(phase);
                    return Text('$progress');
                  }
                : null,
          ),
        );
        final gesture = await tester.startGesture(const Offset(100, 30));
        await gesture.moveBy(const Offset(0, 30));
        await gesture.moveBy(const Offset(0, 40));
        await tester.pump();
        if (!own) expect(find.text('Pull to refresh'), findsOne);
        await gesture.moveBy(const Offset(0, 160));
        await tester.pump();
        if (!own) expect(find.text('Release to refresh'), findsOne);
        await gesture.up();
        await tester.pump();
        if (!own) expect(find.text('Refreshing…'), findsOne);
        done.complete();
        await tester.pumpAndSettle();
      }
      expect(phases, CRefreshPhase.values);
    });

    testWidgets('CMotion.none does not keep frames coming', (tester) async {
      await pumpPage(
        tester,
        refresh(variant: .spinner),
        theme: const CThemeData(motion: CMotion.none),
      );
      unawaited(controller.refresh());
      await tester.pumpAndSettle();
      expect(top(tester), 56);
      done.complete();
      await tester.pumpAndSettle();
      expect(top(tester), 0);
    });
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
        CSheet.show<void>(page, builder: (_) => CSheet(child: row('B'))),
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
