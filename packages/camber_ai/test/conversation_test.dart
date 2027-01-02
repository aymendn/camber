import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late final jump = find.bySemanticsLabel('Jump to latest');
  final view = find.byType(SingleChildScrollView);
  ScrollPosition position(WidgetTester tester) =>
      tester.state<ScrollableState>(find.byType(Scrollable)).position;
  // Everything in the jump button that the keyboard can reach.
  Iterable<FocusNode> jumpFocus(WidgetTester tester) =>
      tester.binding.focusManager.rootScope.traversalDescendants.where(
        (node) =>
            node.context?.findAncestorWidgetOfExactType<CButton>() != null,
      );
  // The hidden button keeps its place, but nobody can get to it.
  void expectNoJump(WidgetTester tester) {
    expect(find.semantics.byLabel('Jump to latest'), findsNothing);
    expect(jump.hitTestable(), findsNothing);
    expect(jumpFocus(tester), isEmpty);
  }

  double opacity(WidgetTester tester, String text) => tester
      .widgetList<FadeTransition>(
        find.ancestor(
          of: find.text(text),
          matching: find.descendant(
            of: find.byType(CConversation),
            matching: find.byType(FadeTransition),
          ),
        ),
      )
      .fold(1, (value, fade) => value * fade.opacity.value);

  testWidgets('centers the empty state and opens history at the end', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CApp(
        home: CConversation(empty: Text('Welcome'), children: []),
      ),
    );
    expect(tester.getCenter(find.text('Welcome')), tester.getCenter(view));
    await tester.pumpWidget(
      const CApp(home: CConversation(children: [SizedBox(height: 1500)])),
    );
    await tester.pumpAndSettle();
    expect(find.text('Welcome'), findsNothing);
    expect(position(tester).extentBefore, greaterThan(0));
    expect(position(tester).extentAfter, 0);
    expectNoJump(tester);
  });

  testWidgets('follows descendant growth, pauses, then jumps and resumes', (
    tester,
  ) async {
    final height = ValueNotifier<double>(900);
    addTearDown(height.dispose);
    await tester.pumpWidget(
      CApp(
        home: CConversation(
          children: [
            ValueListenableBuilder(
              valueListenable: height,
              builder: (_, value, _) => SizedBox(height: value),
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scroll = position(tester);
    final initial = scroll.pixels;
    height.value += 200;
    await tester.pumpAndSettle();
    expect(scroll.pixels, initial + 200);
    await tester.drag(view, const Offset(0, 150));
    await tester.pumpAndSettle();
    final paused = scroll.pixels;
    expect(jump.hitTestable(), findsOneWidget);
    height.value += 300;
    await tester.pumpAndSettle();
    expect(scroll.pixels, paused);
    await tester.tap(jump);
    await tester.pump(const Duration(milliseconds: 30));
    expect(find.byType(CSpinner), findsNothing);
    height.value += 100;
    await tester.pumpAndSettle();
    expect(scroll.extentAfter, 0);
    expectNoJump(tester);
    height.value += 100;
    await tester.pumpAndSettle();
    expect(scroll.extentAfter, 0);
  });

  testWidgets('growth at the bottom does not interrupt a drag', (tester) async {
    Widget chat(double height) => CApp(
      home: CConversation(children: [SizedBox(height: height)]),
    );
    await tester.pumpWidget(chat(1200));
    await tester.pumpAndSettle();
    final scroll = position(tester);
    final gesture = await tester.startGesture(tester.getCenter(view));
    await gesture.moveBy(const Offset(0, -60));
    await tester.pump();
    final before = scroll.pixels;
    await tester.pumpWidget(chat(1600));
    await tester.pump();
    expect(scroll.pixels, before);
    await gesture.moveBy(const Offset(0, 100));
    await tester.pump();
    expect(scroll.pixels, lessThan(before));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(jump.hitTestable(), findsOneWidget);
  });

  testWidgets('returning manually resumes following new messages', (
    tester,
  ) async {
    Widget chat(int count) => CApp(
      home: CConversation(
        children: List.filled(count, const SizedBox(height: 250)),
      ),
    );
    await tester.pumpWidget(chat(4));
    await tester.pumpAndSettle();
    await tester.drag(view, const Offset(0, 100));
    await tester.pumpAndSettle();
    expect(jump.hitTestable(), findsOneWidget);
    await tester.drag(view, const Offset(0, -300));
    await tester.pumpAndSettle();
    expectNoJump(tester);
    await tester.pumpWidget(chat(5));
    await tester.pumpAndSettle();
    expect(position(tester).extentAfter, 0);
  });

  testWidgets('dragging during a jump leaves the reader in control', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CApp(home: CConversation(children: [SizedBox(height: 2400)])),
    );
    await tester.pumpAndSettle();
    await tester.drag(view, const Offset(0, 400));
    await tester.pumpAndSettle();
    await tester.tap(jump);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    await tester.drag(view, const Offset(0, 120));
    await tester.pumpAndSettle();
    expect(position(tester).extentAfter, greaterThan(100));
    expect(jump.hitTestable(), findsOneWidget);
  });

  testWidgets('an oversized empty state starts at the top', (tester) async {
    await tester.pumpWidget(
      const CApp(
        home: CConversation(empty: SizedBox(height: 1400), children: []),
      ),
    );
    await tester.pumpAndSettle();
    expect(position(tester).pixels, 0);
    await tester.drag(view, const Offset(0, -150));
    await tester.pumpAndSettle();
    expectNoJump(tester);
    await tester.pumpWidget(
      const CApp(home: CConversation(children: [SizedBox(height: 1400)])),
    );
    await tester.pumpAndSettle();
    expect(position(tester).extentAfter, 0);
  });

  Widget chat(
    List<Widget> children, {
    CMotion motion = .standard,
    bool still = false,
  }) => CApp(
    theme: CThemeData(motion: motion),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(disableAnimations: still),
      child: child!,
    ),
    home: CConversation(children: children),
  );

  testWidgets('history is there at once', (tester) async {
    await tester.pumpWidget(
      chat(const [CMessage.user(child: Text('a')), Text('b')]),
    );
    expect(opacity(tester, 'a'), 1);
    expect(opacity(tester, 'b'), 1);
    final before = tester.getRect(find.text('b'));
    await tester.pump(const Duration(milliseconds: 60));
    expect(tester.getRect(find.text('b')), before);
  });

  testWidgets('everything that is new springs in, and only once', (
    tester,
  ) async {
    final messages = <Widget>[const Text('a')];
    await tester.pumpWidget(chat(messages));
    final before = tester.getRect(find.text('a'));
    // The same list, as an app might do.
    messages.addAll(const [CMessage.user(child: Text('b')), Text('c')]);
    await tester.pumpWidget(chat(messages));
    expect(opacity(tester, 'b'), 0);
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.getRect(find.text('a')), before);
    expect(opacity(tester, 'a'), 1);
    for (final text in ['b', 'c']) {
      expect(opacity(tester, text), inExclusiveRange(0, 1));
    }
    await tester.pumpAndSettle();
    final rest = tester.getTopLeft(find.text('c'));
    for (final text in ['c d', 'c d e']) {
      await tester.pumpWidget(chat([...messages.take(2), Text(text)]));
      await tester.pump(const Duration(milliseconds: 30));
      expect(opacity(tester, text), 1);
      expect(opacity(tester, 'b'), 1);
      expect(tester.getTopLeft(find.text(text)), rest);
    }
  });

  testWidgets('a stream does not restart an entrance', (tester) async {
    await tester.pumpWidget(chat(const [Text('a')]));
    var last = -1.0;
    for (var i = 0; i < 12; i++) {
      await tester.pumpWidget(chat([const Text('a'), Text('b$i')]));
      await tester.pump(const Duration(milliseconds: 16));
      expect(opacity(tester, 'b$i'), greaterThan(last));
      last = opacity(tester, 'b$i');
    }
    await tester.pumpAndSettle();
  });

  testWidgets('older messages and another thread do not animate', (
    tester,
  ) async {
    Widget keyed(List<String> texts) =>
        chat([for (final text in texts) Text(text, key: ValueKey(text))]);
    await tester.pumpWidget(keyed(['c', 'd']));
    await tester.pumpWidget(keyed(['a', 'b', 'c', 'd', 'e']));
    await tester.pump(const Duration(milliseconds: 30));
    for (final text in ['a', 'b', 'c', 'd']) {
      expect(opacity(tester, text), 1);
    }
    expect(opacity(tester, 'e'), lessThan(1));
    await tester.pumpWidget(keyed(['x', 'y']));
    expect(opacity(tester, 'x'), 1);
    expect(opacity(tester, 'y'), 1);
    await tester.pumpWidget(keyed([]));
    await tester.pumpWidget(keyed(['a', 'b', 'c']));
    expect(opacity(tester, 'c'), 1);
    await tester.pumpWidget(keyed([]));
    await tester.pumpWidget(keyed(['a', 'b']));
    expect(opacity(tester, 'a'), 0);
    await tester.pumpAndSettle();
  });

  testWidgets('the end stays in view while messages arrive', (tester) async {
    const tall = SizedBox(height: 900);
    await tester.pumpWidget(chat(const [tall]));
    await tester.pumpAndSettle();
    final scroll = position(tester);
    final start = scroll.pixels;
    await tester.pumpWidget(
      chat(const [tall, SizedBox(height: 300), SizedBox(height: 50)]),
    );
    expect(scroll.pixels, start);
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expectNoJump(tester);
    }
    expect(scroll.pixels, greaterThan(start));
    await tester.pumpAndSettle();
    expect(scroll.pixels, start + 300 + 50 + 2 * 24);
    expect(scroll.extentAfter, 0);

    // The reader can still leave in the middle of it.
    await tester.pumpWidget(
      chat(const [
        tall,
        SizedBox(height: 300),
        SizedBox(height: 50),
        SizedBox(height: 400),
      ]),
    );
    await tester.pump(const Duration(milliseconds: 48));
    await tester.drag(view, const Offset(0, 200));
    await tester.pump();
    final paused = scroll.pixels;
    await tester.pumpAndSettle();
    expect(scroll.pixels, paused);
    expect(jump.hitTestable(), findsOneWidget);
  });

  testWidgets('the jump button is gone as soon as it starts to leave', (
    tester,
  ) async {
    await tester.pumpWidget(chat(const [SizedBox(height: 1500)]));
    await tester.pumpAndSettle();
    await tester.drag(view, const Offset(0, 200));
    await tester.pumpAndSettle();
    expect(jump.hitTestable(), findsOneWidget);
    expect(jumpFocus(tester), isNotEmpty);
    position(tester).jumpTo(position(tester).maxScrollExtent);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 16));
    expect(tester.hasRunningAnimations, isTrue);
    expectNoJump(tester);
    await tester.pumpAndSettle();
  });

  for (final (name, motion, still) in [
    ('reduced motion', CMotion.standard, true),
    ('no motion', CMotion.none, false),
  ]) {
    testWidgets('$name adds messages at once', (tester) async {
      Widget build(List<Widget> children) =>
          chat(children, motion: motion, still: still);
      await tester.pumpWidget(build(const [SizedBox(height: 900)]));
      await tester.pumpAndSettle();
      await tester.pumpWidget(
        build(const [
          SizedBox(height: 900),
          CMessage.user(child: Text('a')),
          Text('b'),
        ]),
      );
      expect(opacity(tester, 'a'), 1);
      expect(opacity(tester, 'b'), 1);
      await tester.pump();
      await tester.pump();
      expect(position(tester).extentAfter, 0);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }
}
