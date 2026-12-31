import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('command search and keyboard selection return a typed value', (
    tester,
  ) async {
    await pumpPage(tester, const SizedBox());
    final result = CCommandPalette.show<int>(
      page,
      commands: const [
        CCommand(1, 'Open', keywords: ['file']),
        CCommand(2, 'New file'),
        CCommand(3, 'Save'),
      ],
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'FILE');
    await tester.pumpAndSettle();
    expect(find.text('Save'), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(find.byType(CCommandPalette<int>), findsNothing);
    expect(await result, 2);
  });
  testWidgets('tags split, deduplicate and remove by backspace', (
    tester,
  ) async {
    var tags = <String>[];
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (_, setState) =>
            CChipInput(value: tags, onChanged: (v) => setState(() => tags = v)),
      ),
    );
    await tester.enterText(find.byType(EditableText), 'a,b, a,');
    await tester.pump();
    expect(tags, ['a', 'b']);
    await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
    await tester.pump();
    expect(tags, ['a']);
  });
  testWidgets('color plane retains opacity', (tester) async {
    Color? result;
    await pumpPage(
      tester,
      Center(
        child: CColorPicker(
          value: const Color(0x80FF0000),
          onChanged: (v) => result = v,
        ),
      ),
    );
    await tester.tapAt(
      tester.getTopLeft(find.byType(CSlider).first) - const Offset(-200, 88),
    );
    await tester.pumpAndSettle();
    expect(result!.toARGB32() >>> 24, 128);
    expect(result?.r, closeTo(.5, .03));
  });
  testWidgets('divider respects the second minimum', (tester) async {
    double? result;
    await pumpPage(
      tester,
      CResizablePanels(
        first: const Text('A'),
        second: const Text('B'),
        minSecond: 96,
        onChanged: (v) => result = v,
      ),
    );
    await tester.dragFrom(const Offset(200, 200), const Offset(190, 0));
    await tester.pumpAndSettle();
    expect(result, .75);
  });
  testWidgets('reorder uses final index and leaves input alone', (
    tester,
  ) async {
    const items = ['a', 'b', 'c'];
    List<String>? result;
    await pumpPage(
      tester,
      CSortableList<String>(
        items: items,
        itemKey: ValueKey.new,
        itemBuilder: (_, v) => SizedBox(height: 60, child: Text(v)),
        onChanged: (v) => result = v,
      ),
    );
    final end = tester.getBottomRight(find.byKey(const ValueKey('c')));
    final gesture = await tester.startGesture(tester.getCenter(find.text('a')));
    await tester.pump(const Duration(milliseconds: 600));
    await gesture.moveBy(const Offset(0, 75));
    await tester.pumpAndSettle();
    await gesture.moveTo(Offset(100, end.dy + 40));
    await tester.pumpAndSettle();
    await gesture.up();
    await tester.pumpAndSettle();
    expect(result, ['b', 'c', 'a']);
    expect(items.first, 'a');
  });
  testWidgets('grip drags immediately and the new position lights up', (
    tester,
  ) async {
    var items = ['a', 'b', 'c'];
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (_, setState) => CSortableList<String>(
          items: items,
          itemKey: ValueKey.new,
          itemBuilder: (_, v) => SizedBox(height: 60, child: Text(v)),
          onChanged: (next) => setState(() => items = next),
        ),
      ),
    );
    final grips = find.byType(CSortableGrip);
    expect(grips, findsNWidgets(3));
    expect(
      tester.getTopLeft(grips.at(1)).dy - tester.getTopLeft(grips.first).dy,
      68,
    );
    final drag = await tester.startGesture(tester.getCenter(grips.first));
    await drag.moveBy(const Offset(0, 30));
    await tester.pumpAndSettle();
    expect(
      find.byWidgetPredicate(
        (w) => w is MouseRegion && w.cursor == SystemMouseCursors.grabbing,
      ),
      findsOneWidget,
    );
    await drag.moveBy(const Offset(0, 28));
    await tester.pumpAndSettle();
    await drag.up();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pump();
    expect(items, ['b', 'a', 'c']);
    final feedback = find.descendant(
      of: find.byKey(const ValueKey('a')),
      matching: find.byType(TweenAnimationBuilder<double>),
    );
    expect(feedback, findsOneWidget);
    await tester.pumpAndSettle();
    expect(feedback, findsNothing);
  });

  testWidgets('handles can be replaced, hidden or disabled', (tester) async {
    const custom = Text('Move');
    Future<void> show(Widget? handle, {bool enabled = true}) => pumpPage(
      tester,
      CSortableList<String>(
        items: const ['a', 'b'],
        itemKey: ValueKey.new,
        itemBuilder: (_, v) => Text(v),
        handle: handle,
        spacing: 0,
        onChanged: enabled ? (_) {} : null,
      ),
    );
    await show(custom);
    expect(find.text('Move'), findsNWidgets(2));
    await show(null);
    expect(find.text('Move'), findsNothing);
    expect(find.byType(ReorderableDelayedDragStartListener), findsNWidgets(2));
    // It stays, faded, so that nothing moves.
    await show(custom, enabled: false);
    expect(find.text('Move'), findsNWidgets(2));
    expect(find.byType(SliverReorderableList), findsNothing);
  });

  testWidgets('hover preview survives the gap and closes on exit', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Center(
        child: CHoverCard(
          content: (_) => const Text('Preview'),
          child: const Text('Trigger'),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Trigger')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getCenter(find.text('Preview')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Preview'), findsOneWidget);
    await mouse.moveTo(const Offset(2, 2));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsNothing);
  });
  testWidgets('timeline and portrait overflow fit narrow RTL pages', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const Column(
        children: [
          CAvatarGroup(
            maxVisible: 1,
            children: [CAvatar('Ada'), CAvatar('Bo'), CAvatar('Cam')],
          ),
          CTimeline(
            items: [
              CTimelineItem('First', description: 'Wrap longer content here'),
              CTimelineItem('Last'),
            ],
          ),
        ],
      ),
      size: const Size(140, 600),
      direction: TextDirection.rtl,
    );
    expect(find.text('+2'), findsOneWidget);
    expect(find.byType(CAvatar), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Last')).dy,
      greaterThan(tester.getBottomLeft(find.text('First')).dy),
    );
  });
}
