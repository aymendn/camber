import 'package:camber/camber.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  testWidgets('progress loops only while unknown and motion is allowed', (
    tester,
  ) async {
    double? value;
    late StateSetter update;
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (context, setState) {
          update = setState;
          return Center(
            child: CProgress.circle(value: value, semanticLabel: 'Sync'),
          );
        },
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isTrue);
    update(() => value = .42);
    await tester.pumpAndSettle();
    expect(find.semantics.byValue('42%'), findsOne);
    expect(tester.binding.hasScheduledFrame, isFalse);
    await pumpPage(
      tester,
      const Center(child: CProgress(value: null, label: 'Sync')),
      still: true,
    );
    await tester.pumpAndSettle();
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  testWidgets('badge follows the end corner and announces the full count', (
    tester,
  ) async {
    var count = 110;
    late StateSetter update;
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return CBadge(
              count: count,
              child: const SizedBox.square(dimension: 48),
            );
          },
        ),
      ),
      direction: TextDirection.rtl,
    );
    expect(tester.getCenter(find.text('99+')).dx, lessThan(200));
    expect(find.semantics.byLabel('110'), findsOne);
    update(() => count = 0);
    await tester.pumpAndSettle();
    expect(find.text('99+'), findsNothing);
    expect(find.semantics.byLabel('110'), findsNothing);
  });

  testWidgets('number edits clamp on blur and keys respect fractional bounds', (
    tester,
  ) async {
    var value = 1.0;
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => CNumberField(
            focusNode: focus,
            value: value,
            min: -2,
            max: 5,
            step: .25,
            decimals: 2,
            onChanged: (n) => setState(() => value = n),
          ),
        ),
      ),
    );
    final field = find.byType(EditableText);
    await tester.enterText(field, '7.25');
    focus.unfocus();
    await tester.pumpAndSettle();
    expect(value, 5);
    expect(find.text('5.00'), findsOneWidget);
    await tester.enterText(field, '1,25');
    for (final (key, expected) in [
      (LogicalKeyboardKey.arrowUp, 1.5),
      (LogicalKeyboardKey.pageDown, -1.0),
      (LogicalKeyboardKey.home, -2.0),
      (LogicalKeyboardKey.end, 5.0),
    ]) {
      await tester.sendKeyEvent(key);
      await tester.pump();
      expect(value, expected, reason: key.keyLabel);
    }
    await tester.enterText(field, '-');
    focus.unfocus();
    await tester.pumpAndSettle();
    expect(find.text('5.00'), findsOneWidget);
  });

  testWidgets('quantity repeats while held and has adjustable semantics', (
    tester,
  ) async {
    var value = 1.0;
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => CNumberField(
            compact: true,
            semanticLabel: 'Quantity',
            value: value,
            min: 0,
            max: 40,
            onChanged: (n) => setState(() => value = n),
          ),
        ),
      ),
    );
    final quantity = find.semantics.byLabel('Quantity');
    tester.semantics.performAction(quantity, SemanticsAction.increase);
    await tester.pumpAndSettle();
    expect(value, 2);
    final plus =
        tester.getCenter(find.byType(EditableText)) + const Offset(52, 0);
    final gesture = await tester.startGesture(plus);
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pump(const Duration(milliseconds: 500));
    final held = value;
    expect(held, greaterThan(4));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(value, held);
    tester.semantics.performAction(quantity, SemanticsAction.decrease);
    await tester.pumpAndSettle();
    expect(value, held - 1);
  });

  testWidgets('settings expose one toggle per row and honor disabled rows', (
    tester,
  ) async {
    var alerts = false;
    var calls = 0;
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => CList(
            children: [
              CListItem(
                title: const Text('Alerts'),
                trailing: CSwitch(
                  value: alerts,
                  onChanged: (v) => setState(() {
                    alerts = v;
                    calls++;
                  }),
                ),
              ),
              CListItem(
                title: const Text('Digest'),
                enabled: false,
                trailing: CCheckbox(value: false, onChanged: (_) => calls++),
              ),
            ],
          ),
        ),
      ),
      direction: TextDirection.rtl,
    );
    await tester.tap(find.text('Alerts'));
    await tester.pumpAndSettle();
    expect(
      tester.getSemantics(find.byType(CListItem).first),
      isSemantics(label: 'Alerts', isToggled: true, hasTapAction: true),
    );
    await tester.tapAt(tester.getCenter(find.byType(CSwitch)));
    await tester.pumpAndSettle();
    expect(alerts, isFalse);
    await tester.tap(find.text('Digest'));
    expect(calls, 2);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pumpAndSettle();
    expect(calls, 3);
  });

  testWidgets('a short value leaves the title its room', (tester) async {
    for (final direction in TextDirection.values) {
      await pumpPage(
        tester,
        Center(
          child: CList(
            children: [
              CListItem(
                title: const Text('A longer title'),
                trailing: const Text('On'),
                onPressed: () {},
              ),
              CSwipeActions(
                end: [
                  CSwipeAction(
                    icon: const SizedBox(),
                    label: 'Delete',
                    onPressed: () {},
                  ),
                ],
                child: CListItem(title: const Text('Mail'), onPressed: () {}),
              ),
            ],
          ),
        ),
        direction: direction,
      );
      final title = tester.getRect(find.text('A longer title'));
      final value = tester.getRect(find.text('On'));
      expect(title.height, 24);
      expect(title.overlaps(value), isFalse);
      expect(value.center.dx > title.center.dx, direction == TextDirection.ltr);
    }
    await tester.drag(find.text('Mail'), const Offset(-120, 0));
    await tester.pumpAndSettle();
    expect(find.text('Delete'), findsOneWidget);
  });

  testWidgets('a number field works with whole numbers', (tester) async {
    var guests = 4;
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => CNumberField(
            value: guests,
            max: 5,
            onChanged: (value) => setState(() => guests = value),
          ),
        ),
      ),
    );
    await tester.tap(find.byType(EditableText));
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(guests, 5);
  });

  testWidgets('the first tap selects the number, the next places the caret', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CNumberField<double>(value: 12.5, decimals: 2, onChanged: (_) {}),
    );
    final field = find.byType(EditableText);
    TextSelection selection() =>
        tester.widget<EditableText>(field).controller.selection;

    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(selection().textInside('12.50'), '12.50');

    await tester.pump(const Duration(seconds: 1));
    await tester.tap(field);
    await tester.pumpAndSettle();
    expect(selection().isCollapsed, isTrue);
  });
}
