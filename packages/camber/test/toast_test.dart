import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  CToastEntry show(
    String title, {
    Duration? duration = const Duration(seconds: 4),
    CToastPosition position = CToastPosition.top,
    bool dismissible = true,
    Widget? description,
  }) => showCToast(
    context: page,
    duration: duration,
    position: position,
    dismissible: dismissible,
    toast: CToast(title: Text(title), description: description),
  );

  Rect box(WidgetTester tester, String title) => tester.getRect(
    find.ancestor(of: find.text(title), matching: find.byType(CToast)),
  );

  double opacity(WidgetTester tester, String title) => tester
      .widgetList<Opacity>(
        find.ancestor(of: find.text(title), matching: find.byType(Opacity)),
      )
      .fold(1, (total, widget) => total * widget.opacity);

  testWidgets('comes in, waits and leaves', (tester) async {
    await pumpPage(
      tester,
      const SizedBox(),
      padding: const EdgeInsets.only(top: 50),
    );
    final toast = show('Saved');
    await tester.pump();
    expect(box(tester, 'Saved').bottom, lessThan(0));
    await tester.pumpAndSettle();
    expect(box(tester, 'Saved'), const Rect.fromLTWH(12, 58, 376, 56));
    expect(toast.isOpen, isTrue);
    await tester.pump(const Duration(seconds: 4));
    expect(toast.isOpen, isFalse);
    await toast.closed;
    await tester.pumpAndSettle();
    expect(find.text('Saved'), findsNothing);
    // And the next one starts over.
    show('Again', position: CToastPosition.bottom);
    await tester.pumpAndSettle();
    expect(box(tester, 'Again').bottom, 788);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Again'), findsNothing);
  });

  testWidgets('stacks, and brings back the ones behind', (tester) async {
    await pumpPage(tester, const SizedBox());
    show('One', duration: null, description: const Text('With more\nlines'));
    show('Two', duration: null);
    final three = show('Three', duration: null);
    final four = show('Four', duration: null);
    await tester.pumpAndSettle();
    expect(box(tester, 'Four'), const Rect.fromLTWH(12, 8, 376, 56));
    // The others are as tall as the one in front, and peek out below it.
    final behind = box(tester, 'Three');
    expect(behind.bottom, moreOrLessEquals(74));
    expect(behind.width, moreOrLessEquals(376 * .96));
    expect(opacity(tester, 'Four'), 1);
    expect(opacity(tester, 'Three'), 0);
    expect(opacity(tester, 'One'), 0);

    four.close();
    three.close();
    await tester.pumpAndSettle();
    expect(box(tester, 'Two').top, 8);
    expect(opacity(tester, 'Two'), 1);
    expect(box(tester, 'One').bottom, moreOrLessEquals(74));
  });

  testWidgets('spreads out under the mouse, and waits', (tester) async {
    await pumpPage(tester, const SizedBox());
    show('One');
    show('Two');
    await tester.pumpAndSettle();
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: const Offset(200, 30));
    await tester.pumpAndSettle();
    expect(box(tester, 'One').top, moreOrLessEquals(74));
    expect(opacity(tester, 'One'), 1);
    await tester.pump(const Duration(seconds: 10));
    expect(find.text('One'), findsOneWidget);
    await mouse.moveTo(const Offset(200, 600));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(opacity(tester, 'One'), 0);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.byType(CToast), findsNothing);
  });

  testWidgets('can be swiped away, but only towards the edge', (tester) async {
    await pumpPage(tester, const SizedBox());
    final toast = show('Bye', duration: null);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Bye'), const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(toast.isOpen, isTrue);
    expect(box(tester, 'Bye').top, 8);
    await tester.drag(find.text('Bye'), const Offset(0, -80));
    expect(toast.isOpen, isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Bye'), findsNothing);

    final fixed = show('Stay', duration: null, dismissible: false);
    await tester.pumpAndSettle();
    await tester.drag(find.text('Stay'), const Offset(0, -80));
    await tester.pumpAndSettle();
    expect(fixed.isOpen, isTrue);
  });

  testWidgets('changes in place', (tester) async {
    await pumpPage(tester, const SizedBox());
    final toast = showCToast(
      context: page,
      duration: null,
      toast: const CToast(loading: true, title: Text('Uploading')),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(CSpinner), findsOneWidget);
    toast.update(const CToast(color: CColor.success, title: Text('Done')));
    await tester.pumpAndSettle();
    expect(find.byType(CSpinner), findsNothing);
    expect(find.text('Done'), findsOneWidget);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Done'), findsNothing);
    // Too late, but harmless.
    toast
      ..update(const SizedBox())
      ..close();
  });

  testWidgets('stays on top when pages come and go', (tester) async {
    await pumpPage(tester, const SizedBox());
    show('Hello', duration: null);
    Navigator.push(
      page,
      CPageRoute<void>(
        builder: (_) => const ColoredBox(color: red, child: SizedBox.expand()),
      ),
    ).ignore();
    await tester.pumpAndSettle();
    expect(find.text('Hello').hitTestable(), findsOneWidget);
    // The rest of the page can still be used.
    expect(find.byType(ColoredBox).hitTestable(), findsWidgets);
  });

  testWidgets('works with the context of the navigator', (tester) async {
    await pumpPage(tester, const SizedBox());
    showCToast(
      context: tester.element(find.byType(Navigator)),
      toast: Builder(
        builder: (context) => CButton(
          onPressed: CToastEntry.of(context).close,
          child: const Text('Undo'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('keeps the theme it was shown with', (tester) async {
    await pumpPage(
      tester,
      CTheme.override(
        (theme) => theme.withStyle(const CToastStyle(background: red)),
        child: Builder(
          builder: (context) {
            page = context;
            return const SizedBox();
          },
        ),
      ),
    );
    show('Red', duration: null);
    await tester.pumpAndSettle();
    final surface = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(CToast),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect((surface.decoration as ShapeDecoration).color, red);
  });
}
