import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('a pane shares spare height and scrolls when full', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget pane(double height) => Center(
      child: SizedBox(
        height: 240,
        child: CScrollColumn(
          controller: controller,
          padding: const EdgeInsets.all(10),
          spacing: 5,
          children: [
            SizedBox(height: height),
            const Spacer(),
            const SizedBox(height: 30, child: Text('End')),
          ],
        ),
      ),
    );
    await pumpPage(tester, pane(40));
    expect(tester.getTopLeft(find.text('End')), const Offset(10, 480));
    expect(controller.position.maxScrollExtent, 0);
    await pumpPage(tester, pane(300));
    expect(controller.position.maxScrollExtent, 120);
    await tester.drag(find.byType(CScrollColumn), const Offset(0, -180));
    await tester.pumpAndSettle();
    expect(controller.offset, 120);
  });

  testWidgets('mouse drag moves a horizontal row', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await pumpPage(
      tester,
      Center(
        child: CScrollRow(
          controller: controller,
          spacing: 10,
          padding: const EdgeInsets.all(5),
          children: const [
            SizedBox(width: 300, height: 40),
            SizedBox(width: 300, height: 40),
          ],
        ),
      ),
    );
    expect(controller.position.maxScrollExtent, 220);
    await tester.drag(
      find.byType(CScrollRow),
      const Offset(-150, 0),
      kind: PointerDeviceKind.mouse,
    );
    await tester.pumpAndSettle();
    expect(controller.offset, greaterThan(0));
  });

  testWidgets('shadow follows the physical edges in RTL and clears on resize', (
    tester,
  ) async {
    final key = GlobalKey();
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget row(double width) => Center(
      child: RepaintBoundary(
        key: key,
        child: CScrollRow(
          controller: controller,
          shadow: true,
          children: [
            SizedBox(
              width: width,
              height: 40,
              child: const ColoredBox(color: red),
            ),
          ],
        ),
      ),
    );
    Future<void> edges({required bool left, required bool right}) async {
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final image = await boundary.toImage();
        final bytes = (await image.toByteData())!;
        bool faded(int x) =>
            bytes.getUint8((20 * image.width + x) * 4 + 3) < 128;
        expect([faded(1), faded(image.width - 2)], [left, right]);
        image.dispose();
      });
    }

    await pumpPage(tester, row(800), direction: TextDirection.rtl);
    await edges(left: true, right: false);
    controller.jumpTo(200);
    await edges(left: true, right: true);
    controller.jumpTo(400);
    await edges(left: false, right: true);
    await pumpPage(tester, row(400), direction: TextDirection.rtl);
    await edges(left: false, right: false);
  });

  testWidgets('header and list footer scroll while footer stays put', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    Widget screen(int count) => CScaffold.list(
      controller: controller,
      header: const Text('Filters'),
      listFooter: const Text('End'),
      footer: const Text('Save'),
      empty: const Text('Empty'),
      itemCount: count,
      itemBuilder: (_, i) => SizedBox(height: 80, child: Text('Row $i')),
    );
    await pumpPage(tester, screen(0));
    for (final text in ['Filters', 'Empty', 'End', 'Save']) {
      expect(find.text(text), findsOneWidget);
    }
    await pumpPage(tester, screen(40));
    final save = tester.getTopLeft(find.text('Save'));
    expect(find.text('Row 39'), findsNothing);
    expect(
      tester.getTopLeft(find.text('Row 0')).dy -
          tester.getBottomLeft(find.text('Filters')).dy,
      16,
    );
    controller.jumpTo(controller.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('Filters').hitTestable(), findsNothing);
    expect(find.text('End').hitTestable(), findsOneWidget);
    expect(tester.getTopLeft(find.text('Save')), save);
  });

  testWidgets('loads short pages once and stops when exhausted', (
    tester,
  ) async {
    var count = 0;
    var calls = 0;
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (context, update) => CScaffold.list(
          itemCount: count,
          hasMore: count < 3,
          onLoadMore: () async {
            calls++;
            update(() => count++);
          },
          itemBuilder: (_, i) => Text('Row $i'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 3);
    expect(find.text('Row 2'), findsOneWidget);
  });

  testWidgets('guards concurrent requests and stalls until re-entry', (
    tester,
  ) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    final pending = Completer<void>();
    var calls = 0;
    await pumpPage(
      tester,
      CScaffold.list(
        controller: controller,
        loadMoreThreshold: 100,
        itemCount: 50,
        itemBuilder: (_, i) => const SizedBox(height: 80),
        onLoadMore: () async {
          calls++;
          await pending.future;
        },
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 0);
    Future<void> near(double distance) async {
      controller.jumpTo(controller.position.maxScrollExtent - distance);
      await tester.pumpAndSettle();
    }

    await near(90);
    await near(40);
    expect(calls, 1);
    pending.complete();
    await near(10);
    expect(calls, 1);
    await near(300);
    await near(0);
    expect(calls, 2);
  });

  testWidgets('a temporary loading footer cannot trigger a retry loop', (
    tester,
  ) async {
    var calls = 0;
    var loading = false;
    final done = Completer<void>();
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (context, update) => CScaffold.list(
          itemCount: 1,
          itemBuilder: (_, index) => const SizedBox(height: 720),
          loadMoreThreshold: 20,
          listFooter: loading ? const SizedBox(height: 120) : null,
          onLoadMore: () async {
            calls++;
            update(() => loading = true);
            await done.future;
            update(() => loading = false);
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(calls, 1);
    done.complete();
    await tester.pumpAndSettle();
    expect(calls, 1);
  });
}
