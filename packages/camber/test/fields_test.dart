import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('accordion', () {
    Widget accordion({
      bool multiple = false,
      Set<int> open = const {},
      ValueChanged<Set<int>>? onChanged,
    }) => Align(
      alignment: Alignment.topCenter,
      child: CAccordion(
        multiple: multiple,
        initiallyOpen: open,
        onChanged: onChanged,
        items: [
          for (final name in ['A', 'B', 'C'])
            CAccordionItem(
              title: Text(name),
              enabled: name != 'C',
              child: Text('Content $name'),
            ),
        ],
      ),
    );

    testWidgets('opens one at a time', (tester) async {
      Set<int>? open;
      await pumpPage(
        tester,
        accordion(open: {0}, onChanged: (value) => open = value),
      );
      expect(find.text('Content A').hitTestable(), findsOneWidget);
      expect(find.text('Content B').hitTestable(), findsNothing);
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(open, {1});
      expect(find.text('Content A').hitTestable(), findsNothing);
      expect(find.text('Content B').hitTestable(), findsOneWidget);
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(open, isEmpty);
      await tester.tap(find.text('C'));
      expect(open, isEmpty);
    });

    testWidgets('can open several', (tester) async {
      Set<int>? open;
      await pumpPage(
        tester,
        accordion(multiple: true, onChanged: (value) => open = value),
      );
      await tester.tap(find.text('A'));
      await tester.tap(find.text('B'));
      await tester.pumpAndSettle();
      expect(open, {0, 1});
    });

    testWidgets('hides closed content from screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester, accordion(open: {0}));
      expect(
        tester.getSemantics(find.text('A')),
        isSemantics(
          label: 'A',
          isButton: true,
          hasExpandedState: true,
          isExpanded: true,
        ),
      );
      expect(find.semantics.byLabel('Content A'), findsOne);
      expect(find.semantics.byLabel('Content B'), findsNothing);
      semantics.dispose();
    });
  });

  group('code field', () {
    testWidgets('takes a code and reports when it is complete', (tester) async {
      final changes = <String>[];
      String? done;
      await pumpPage(
        tester,
        Center(
          child: COtpField(
            length: 4,
            groupLength: 2,
            onChanged: changes.add,
            onCompleted: (code) => done = code,
          ),
        ),
      );
      await tester.tap(find.byType(COtpField));
      await tester.pump();
      expect(tester.testTextInput.isVisible, isTrue);
      await tester.enterText(find.byType(EditableText), '1a2');
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('1'), findsOneWidget);
      expect(done, isNull);
      // Pasted, with too much in it.
      await tester.enterText(find.byType(EditableText), '98-76 54');
      expect(done, '9876');
      expect(changes, ['12', '9876']);
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('fits on a small screen and obscures', (tester) async {
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      await pumpPage(
        tester,
        Center(
          child: COtpField(
            groupLength: 3,
            obscureText: true,
            controller: controller,
          ),
        ),
        size: const Size(280, 500),
      );
      expect(tester.takeException(), isNull);
      expect(find.text('•'), findsNWidgets(2));
      controller.clear();
      await tester.pumpAndSettle();
      expect(find.text('•'), findsNothing);
    });

    testWidgets('has one field for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      final controller = TextEditingController(text: '12');
      addTearDown(controller.dispose);
      await pumpPage(
        tester,
        Center(
          child: COtpField(label: 'Code', controller: controller),
        ),
      );
      expect(find.semantics.byLabel('Code'), findsOne);
      expect(find.semantics.byValue('12'), findsOne);
      expect(find.semantics.byLabel('1'), findsNothing);
      semantics.dispose();
    });
  });

  group('text area', () {
    testWidgets('grows with the text, up to a limit', (tester) async {
      await pumpPage(
        tester,
        const Center(child: CTextField(minLines: 2, maxLines: 4)),
      );
      double height() => tester.getSize(find.byType(EditableText)).height;
      expect(height(), 48);
      await tester.enterText(find.byType(EditableText), 'a\nb\nc');
      await tester.pump();
      expect(height(), 72);
      await tester.enterText(find.byType(EditableText), 'a\nb\nc\nd\ne\nf');
      await tester.pump();
      expect(height(), 96);
    });

    testWidgets('counts and limits characters', (tester) async {
      await pumpPage(
        tester,
        const Center(child: CTextField(maxLength: 5, maxLines: null)),
      );
      expect(find.text('0/5'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'héllo wörld');
      await tester.pump();
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('héllo'), findsOneWidget);
    });
  });

  testWidgets(
    'dragging in text shows a magnifier',
    (tester) async {
      final controller = TextEditingController(text: 'Some text to select');
      addTearDown(controller.dispose);
      await pumpPage(tester, Center(child: CTextField(controller: controller)));
      final gesture = await tester.startGesture(
        tester.getTopLeft(find.byType(EditableText)) + const Offset(40, 10),
      );
      await tester.pump(const Duration(milliseconds: 600));
      await gesture.moveBy(const Offset(30, 0));
      await tester.pumpAndSettle();
      expect(find.byType(RawMagnifier), findsOneWidget);
      final lens = tester.getRect(find.byType(RawMagnifier));
      final line = tester.getRect(find.byType(EditableText));
      expect(lens.bottom, lessThan(line.center.dy));
      expect(lens.left, greaterThanOrEqualTo(8));
      await gesture.up();
      await tester.pumpAndSettle();
      expect(find.byType(RawMagnifier), findsNothing);
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets('a mouse needs no magnifier', (tester) async {
    await pumpPage(tester, const Center(child: CTextField()));
    await tester.enterText(find.byType(EditableText), 'Some text');
    await tester.longPress(find.byType(EditableText));
    await tester.pumpAndSettle();
    expect(find.byType(RawMagnifier), findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}
