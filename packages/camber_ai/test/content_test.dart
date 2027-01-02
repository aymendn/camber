import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 400,
    CThemeMode mode = CThemeMode.light,
    TextDirection direction = TextDirection.ltr,
  }) => tester.pumpWidget(
    CApp(
      mode: mode,
      home: Directionality(
        textDirection: direction,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: width,
            child: SingleChildScrollView(child: child),
          ),
        ),
      ),
    ),
  );

  Finder text(String value) => find.text(value, findRichText: true);

  /// The style of the span that says exactly [value].
  TextStyle styleOf(WidgetTester tester, String value) {
    TextStyle? found;
    for (final rich in tester.widgetList<RichText>(find.byType(RichText))) {
      rich.text.visitChildren((span) {
        if (span is TextSpan && span.text == value) found = span.style;
        return true;
      });
    }
    return found!;
  }

  /// Stores what is copied, or fails like a browser that refuses.
  List<String> clipboard(WidgetTester tester, {bool fails = false}) {
    final copied = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          if (fails) throw PlatformException(code: 'denied');
          copied.add((call.arguments as Map)['text'] as String);
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    return copied;
  }

  group('CMarkdown', () {
    testWidgets('renders blocks and inline formatting', (tester) async {
      await show(
        tester,
        const CMarkdown('''
# Title

Some **bold**, *italic*, ~~gone~~ and `code`
on one line.

3. three
4. four
   - nested

> quoted

| A | B |
|---|---|
| 1 | 2 |
'''),
      );
      expect(text('Title'), findsOneWidget);
      expect(
        text('Some bold, italic, gone and code on one line.'),
        findsOneWidget,
      );
      expect(styleOf(tester, 'bold').fontWeight, FontWeight.w600);
      expect(styleOf(tester, 'italic').fontStyle, FontStyle.italic);
      expect(
        styleOf(tester, 'gone').decoration,
        TextDecoration.combine([
          TextDecoration.none,
          TextDecoration.lineThrough,
        ]),
      );
      for (final value in ['3.', '4.', '•', 'nested', 'quoted', 'A', '2']) {
        expect(text(value), findsOneWidget, reason: value);
      }
    });

    testWidgets('keeps up with a growing reply at every step', (tester) async {
      const reply =
          'Steps:\n- **one**\n- two\n\n```dart\nfinal a = 1;\n```\n'
          'See [docs](https://a.dev).\n\n| A | B |\n|---|---|\n| 1 | 2 |\n';
      for (var end = 0; end <= reply.length; end++) {
        await show(tester, CMarkdown(reply.substring(0, end)));
        expect(tester.takeException(), isNull, reason: 'at $end');
      }
      expect(text('Steps:'), findsOneWidget);
      expect(text('See docs.'), findsOneWidget);
      expect(
        tester.widget<CCodeBlock>(find.byType(CCodeBlock)).language,
        'dart',
      );
    });

    testWidgets('only what arrives fades in, once', (tester) async {
      double alpha(String value) => styleOf(tester, value).color?.a ?? 1;
      await show(tester, const CMarkdown('One'));
      expect(tester.hasRunningAnimations, isFalse);
      await show(tester, const CMarkdown('One two\n\nNext'));
      expect(alpha('One'), 1);
      expect(alpha(' two'), 0);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 80));
      final halfway = alpha(' two');
      expect(halfway, inExclusiveRange(0, 1));
      final next = find.ancestor(
        of: text('Next'),
        matching: find.byType(CReveal),
      );
      expect(next, findsOneWidget);
      // More text does not start the rest over.
      await show(tester, const CMarkdown('One two\n\nNext one'));
      expect(alpha(' two'), halfway);
      await tester.pumpAndSettle();
      expect(styleOf(tester, 'One two').color, isNull);
      await show(tester, const CMarkdown('One two\n\nNext one'));
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a long stream only splits text that still fades', (
      tester,
    ) async {
      for (var words = 0; words <= 40; words++) {
        await show(tester, CMarkdown('Start${' word' * words}'));
        await tester.pump(const Duration(milliseconds: 50));
      }
      var spans = 0;
      tester.widget<RichText>(find.byType(RichText).first).text.visitChildren((
        span,
      ) {
        if (span is TextSpan && span.text != null) spans++;
        return true;
      });
      expect(spans, lessThan(14));
      await tester.pumpAndSettle();
    });

    testWidgets('closing a mark keeps the text before it fading', (
      tester,
    ) async {
      await show(tester, const CMarkdown('Hello'));
      await show(tester, const CMarkdown('Hello world **bold'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 60));
      final before = styleOf(tester, ' world **bold').color!.a;
      await show(tester, const CMarkdown('Hello world **bold**'));
      expect(styleOf(tester, ' world ').color!.a, before);
      expect(styleOf(tester, 'bold').color!.a, before);
      await tester.pumpAndSettle();
    });

    testWidgets('text that arrived while folded away is there at once', (
      tester,
    ) async {
      Widget page(String data, {bool open = false}) =>
          CReasoning(open: open, child: CMarkdown(data));
      await show(tester, page('One'));
      await show(tester, page('One two'));
      await tester.pumpAndSettle();
      await show(tester, page('One two', open: true));
      expect(styleOf(tester, 'One two').color, isNull);
    });

    testWidgets('a different text or reduced motion shows at once', (
      tester,
    ) async {
      await show(tester, const CMarkdown('One'));
      await show(tester, const CMarkdown('Another\n\nBlock'));
      expect(tester.hasRunningAnimations, isFalse);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await show(tester, const CMarkdown('Another one\n\nBlock\n\nEnd'));
      await show(tester, const CMarkdown('Another one\n\nBlock\n\nEnd here'));
      await tester.pump();
      expect(styleOf(tester, 'End here').color, isNull);
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('a list that starts to arrive is not a heading', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await show(tester, const CMarkdown('Steps:\n-'));
      expect(
        tester.getSemantics(find.textContaining('Steps:')),
        isNot(isSemantics(isHeader: true)),
      );
      await show(tester, const CMarkdown('Steps\n---'));
      expect(tester.getSemantics(text('Steps')), isSemantics(isHeader: true));
      semantics.dispose();
    });

    testWidgets('shows an unfinished fence and keeps its state', (
      tester,
    ) async {
      await show(tester, const CMarkdown('Hi\n\n```dart\nvoid main() {'));
      final state = tester.state(find.byType(CCodeBlock));
      expect(text('void main() {'), findsOneWidget);
      await show(
        tester,
        const CMarkdown('Hi\n\n```dart\nvoid main() {\n}\n```\n\nBye'),
      );
      expect(tester.state(find.byType(CCodeBlock)), same(state));
      expect(text('void main() {\n}'), findsOneWidget);
      expect(text('Bye'), findsOneWidget);
    });

    testWidgets('opens links, also when text arrives during the press', (
      tester,
    ) async {
      final opened = <String>[];
      await show(
        tester,
        CMarkdown('[**docs**](https://a.dev/x)', onLinkTap: opened.add),
      );
      await tester.tap(text('docs'));
      await tester.pump(kDoubleTapTimeout);
      expect(opened, ['https://a.dev/x']);

      final press = await tester.startGesture(
        tester.getTopLeft(text('docs')) + const Offset(8, 8),
      );
      await show(
        tester,
        CMarkdown('[**docs**](https://a.dev/x) more', onLinkTap: opened.add),
      );
      await press.up();
      await tester.pump(kDoubleTapTimeout);
      expect(opened, hasLength(2));
    });

    testWidgets('links do nothing without a callback', (tester) async {
      await show(tester, const CMarkdown('[docs](https://a.dev)'));
      await tester.tap(text('docs'));
      await tester.pump(kDoubleTapTimeout);
      expect(tester.takeException(), isNull);
    });

    Future<void> tab(WidgetTester tester, {bool back = false}) async {
      if (back) await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      if (back) await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump();
    }

    Future<void> enter(WidgetTester tester) async {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
    }

    /// Paints a ring around a focused link.
    Finder ring() => find.descendant(
      of: find.byType(CMarkdown),
      matching: find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.foregroundPainter != null,
      ),
    );

    testWidgets('Tab moves between links and Enter opens them', (tester) async {
      final opened = <String>[];
      await show(
        tester,
        CMarkdown(
          'See [**one** more](https://a.dev/1) and [two](https://a.dev/2).'
          '\n\n- [three](https://a.dev/3)',
          selectable: false,
          onLinkTap: opened.add,
        ),
      );
      final size = tester.getSize(find.byType(CMarkdown));
      expect(ring(), findsNothing);
      for (var i = 0; i < 3; i++) {
        await tab(tester);
        expect(ring(), findsOneWidget);
        expect(ring(), paints..rrect(style: PaintingStyle.stroke));
        await enter(tester);
      }
      await tab(tester, back: true);
      await enter(tester);
      await tab(tester, back: true);
      await enter(tester);
      expect(opened, [
        for (final i in [1, 2, 3, 2, 1]) 'https://a.dev/$i',
      ]);
      expect(tester.getSize(find.byType(CMarkdown)), size);
    });

    testWidgets('links follow the text when it mixes directions', (
      tester,
    ) async {
      final opened = <String>[];
      await show(
        tester,
        CMarkdown(
          '[אחת](https://a.dev/1) ו [שתיים](https://a.dev/2)',
          selectable: false,
          onLinkTap: opened.add,
        ),
      );
      await tab(tester);
      await enter(tester);
      await tab(tester);
      await enter(tester);
      expect(opened, ['https://a.dev/1', 'https://a.dev/2']);
    });

    testWidgets('a focused link survives updates until it is gone', (
      tester,
    ) async {
      final opened = <String>[];
      Future<void> update(String data, {bool inert = false}) async {
        await show(
          tester,
          CMarkdown(
            data,
            selectable: false,
            onLinkTap: inert ? null : opened.add,
          ),
        );
        await tester.pump();
      }

      await update('[one](https://a.dev/1)');
      await tab(tester);
      final focus = FocusManager.instance.primaryFocus;
      await update('[one](https://a.dev/new) and [two](https://a.dev/2)');
      expect(FocusManager.instance.primaryFocus, same(focus));
      await enter(tester);
      await tab(tester);
      await enter(tester);
      expect(opened, ['https://a.dev/new', 'https://a.dev/2']);

      // Like any removed control, it gives the focus back to the one before.
      await update('[one](https://a.dev/new)');
      expect(FocusManager.instance.primaryFocus, same(focus));
      expect(ring(), findsOneWidget);
      await update('[one](https://a.dev/new)', inert: true);
      expect(ring(), findsNothing);
      await enter(tester);
      expect(opened, hasLength(2));
      await show(tester, const SizedBox());
      expect(tester.takeException(), isNull);
    });

    testWidgets('inert and empty links are not focus stops', (tester) async {
      for (final markdown in [
        const CMarkdown('[a](https://a.dev)', selectable: false),
        CMarkdown('x [](https://a.dev)', selectable: false, onLinkTap: (_) {}),
      ]) {
        await show(tester, markdown);
        await tab(tester);
        expect(ring(), findsNothing);
        final focus = FocusManager.instance.primaryFocus!;
        expect(
          find.descendant(
            of: find.byType(CMarkdown),
            matching: find.byElementPredicate((e) => e == focus.context),
          ),
          findsNothing,
        );
      }
    });

    testWidgets('scrolls to a focused link in a long paragraph', (
      tester,
    ) async {
      await show(
        tester,
        CMarkdown(
          '[one](https://a.dev/1) ${'word ' * 1000}[two](https://a.dev/2) '
          '${'word ' * 1000}',
          selectable: false,
          onLinkTap: (_) {},
        ),
      );
      final view = tester.getRect(find.byType(SingleChildScrollView));
      for (var i = 0; i < 2; i++) {
        await tab(tester);
        await tester.pump();
        final link = FocusManager.instance.primaryFocus!.rect;
        expect(link.top, greaterThanOrEqualTo(view.top));
        expect(link.bottom, lessThanOrEqualTo(view.bottom));
      }
    });

    testWidgets('focusing a link keeps the selection', (tester) async {
      final copied = clipboard(tester);
      final opened = <String>[];
      await show(
        tester,
        CMarkdown(
          'First\n\n[one](https://a.dev/1) [two](https://a.dev/2)',
          onLinkTap: opened.add,
        ),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.startGesture(
        tester.getTopLeft(text('First')) + const Offset(1, 5),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(tester.getBottomRight(text('First')));
      await tester.pump();
      await mouse.up();
      await tester.pump();
      await tab(tester);
      await enter(tester);
      await tab(tester);
      await enter(tester);
      expect(opened, ['https://a.dev/1', 'https://a.dev/2']);
      Actions.invoke(
        FocusManager.instance.primaryFocus!.context!,
        CopySelectionTextIntent.copy,
      );
      await tester.pump();
      expect(copied, ['First']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('never interprets HTML or loads images', (tester) async {
      await show(
        tester,
        const CMarkdown(
          '<script>alert(1)</script>\n\n'
          'a <b>tag</b> &amp; ![a "cat"](https://a.dev/cat.png)',
        ),
      );
      expect(text('<script>alert(1)</script>'), findsOneWidget);
      expect(text('a <b>tag</b> & a "cat"'), findsOneWidget);
      expect(find.byType(Image), findsNothing);
      expect(find.byType(RawImage), findsNothing);
    });

    testWidgets('fits narrow screens, deep nesting and right to left', (
      tester,
    ) async {
      final long = 'word' * 40;
      final data =
          '# $long\n\n- a\n  - b\n    - c $long\n\n'
          '${'> ' * 40}deep\n\n```$long\n$long\n```\n\n'
          '| $long | B |\n|---|---|\n| 1 |\n\n1000000. x';
      for (final direction in TextDirection.values) {
        await show(tester, CMarkdown(data), width: 240, direction: direction);
        expect(tester.takeException(), isNull);
      }
      await show(tester, CMarkdown(data), width: 240, mode: CThemeMode.dark);
      expect(tester.takeException(), isNull);
    });

    testWidgets('copies a selection with one line for each block', (
      tester,
    ) async {
      final copied = clipboard(tester);
      await show(tester, const CMarkdown('First\n\nSecond\n\n```\ncode\n```'));
      final mouse = await tester.startGesture(
        tester.getTopLeft(text('First')) + const Offset(1, 5),
        kind: PointerDeviceKind.mouse,
      );
      await tester.pump();
      await mouse.moveTo(tester.getBottomRight(text('code')));
      await tester.pump();
      await mouse.up();
      await tester.pump();
      Actions.invoke(
        tester.element(text('First')),
        CopySelectionTextIntent.copy,
      );
      await tester.pump();
      expect(copied, ['First\nSecond\ncode']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));

    testWidgets('a long press offers to copy', (tester) async {
      final copied = clipboard(tester);
      await show(tester, const CMarkdown('\n\nHello'));
      // Nested selection containers register over a few frames.
      await tester.pumpAndSettle();
      await tester.longPress(text('Hello'));
      await tester.pumpAndSettle();
      await tester.tap(text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, ['Hello']);
    }, variant: TargetPlatformVariant.only(TargetPlatform.android));

    testWidgets('selection can be off or shared', (tester) async {
      const data = 'Hi\n\n```\ncode\n```';
      await show(tester, const CMarkdown(data));
      expect(find.byType(SelectableRegion), findsOneWidget);
      await show(tester, const CMarkdown(data, selectable: false));
      expect(find.byType(SelectableRegion), findsNothing);
      await show(
        tester,
        SelectableRegion(
          selectionControls: emptyTextSelectionControls,
          child: const Column(children: [CMarkdown(data), CMarkdown(data)]),
        ),
      );
      expect(find.byType(SelectableRegion), findsOneWidget);
    });

    testWidgets('custom code can opt into selection independently', (
      tester,
    ) async {
      await show(
        tester,
        CMarkdown(
          '    code',
          selectable: false,
          codeBuilder: (_, code, _) => CCodeBlock(code),
        ),
      );
      expect(find.byType(SelectableRegion), findsOneWidget);
    });

    testWidgets('codeBuilder replaces the code block', (tester) async {
      await show(
        tester,
        CMarkdown(
          '```js\nx\n```',
          codeBuilder: (_, code, language) => Text('$language:$code'),
        ),
      );
      expect(text('js:x'), findsOneWidget);
    });
  });

  group('CCodeBlock', () {
    testWidgets('copies the exact code and says so for a while', (
      tester,
    ) async {
      final copied = clipboard(tester);
      var calls = 0;
      await show(
        tester,
        CCodeBlock('  a\n', language: 'dart', onCopied: () => calls++),
      );
      expect(text('dart'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Copy code'));
      await tester.pump();
      expect(copied, ['  a\n']);
      expect(calls, 1);
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Copied'))
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      await tester.pump(const Duration(seconds: 2));
      expect(find.bySemanticsLabel('Copy code'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('new code resets the feedback', (tester) async {
      clipboard(tester);
      await show(tester, const CCodeBlock('a'));
      await tester.tap(find.bySemanticsLabel('Copy code'));
      await tester.pump();
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Copied'))
            .flagsCollection
            .isLiveRegion,
        isTrue,
      );
      await show(tester, const CCodeBlock('ab'));
      expect(find.bySemanticsLabel('Copy code'), findsOneWidget);
      await tester.pumpAndSettle();
    });

    testWidgets('says when copying fails', (tester) async {
      clipboard(tester, fails: true);
      await show(tester, const CCodeBlock('a'));
      await tester.tap(find.bySemanticsLabel('Copy code'));
      await tester.pump();
      expect(find.bySemanticsLabel("Couldn't copy"), findsOneWidget);
      await show(tester, const SizedBox());
      await tester.pumpAndSettle();
    });

    testWidgets('long lines scroll on a narrow screen', (tester) async {
      await show(tester, CCodeBlock('x' * 200, language: 'text'), width: 200);
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(CCodeBlock)).width, 200);
      final code = text('x' * 200);
      final before = tester.getTopLeft(code).dx;
      await tester.drag(
        find.descendant(
          of: find.byType(CCodeBlock),
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(-100, 0),
      );
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(code).dx, lessThan(before));
    });
  });
}
