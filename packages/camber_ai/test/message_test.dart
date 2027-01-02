import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('messages align by author and expose independent actions', (
    tester,
  ) async {
    var presses = 0;
    await tester.pumpWidget(
      CApp(
        home: Center(
          child: SizedBox(
            width: 240,
            child: Column(
              children: [
                const CMessage.user(
                  avatar: Text('A'),
                  attachments: Text('file.txt'),
                  child: Text('Hello'),
                ),
                CMessage.assistant(
                  header: const Text('Camber'),
                  actions: CMessageActions(
                    children: [
                      CButton('Retry', onPressed: () => presses++),
                      CButton('Copy response', onPressed: () {}),
                    ],
                  ),
                  child: const Text('Hi'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.bySemanticsLabel('You'), findsOneWidget);
    expect(find.bySemanticsLabel('Assistant'), findsOneWidget);
    expect(find.text('Camber'), findsOneWidget);
    expect(find.text('file.txt'), findsOneWidget);
    double x(String text) => tester.getCenter(find.text(text)).dx;
    expect(x('Hello'), greaterThan(x('Hi')));
    expect(x('A'), greaterThan(x('Hello')));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('suggestions invoke only enabled callbacks', (tester) async {
    var presses = 0;
    await tester.pumpWidget(
      CApp(
        home: Wrap(
          children: [
            CSuggestion('Explain', onPressed: () => presses++),
            const CSuggestion('Translate', onPressed: null),
          ],
        ),
      ),
    );
    await tester.tap(find.text('Explain'));
    await tester.pumpAndSettle();
    expect(presses, 1);
    await tester.tap(find.text('Translate'), warnIfMissed: false);
    await tester.pumpAndSettle();
    expect(presses, 1);
  });

  testWidgets('streaming exposes a single live status', (tester) async {
    await tester.pumpWidget(
      const CApp(home: Center(child: CStreamingIndicator())),
    );
    expect(
      tester.getSemantics(find.byType(CStreamingIndicator)),
      isSemantics(label: 'Generating response', isLiveRegion: true),
    );
    await tester.pumpWidget(
      const CApp(
        home: Center(child: CStreamingIndicator(label: 'Working')),
      ),
    );
    expect(find.text('Working'), findsOneWidget);
    expect(
      tester.getSemantics(find.byType(CStreamingIndicator)),
      isSemantics(label: 'Working', isLiveRegion: true),
    );
    await tester.pumpWidget(
      const CApp(
        home: Center(
          child: CStreamingIndicator(
            label: 'Working',
            semanticLabel: 'Searching',
          ),
        ),
      ),
    );
    expect(find.semantics.byLabel('Working'), findsNothing);
    expect(find.semantics.byLabel('Searching'), findsOne);
    expect(
      tester.getSemantics(find.byType(CStreamingIndicator)),
      isSemantics(label: 'Searching', isLiveRegion: true),
    );
  });

  Widget app(Widget child, {CMotion motion = .standard, bool still = false}) =>
      CApp(
        theme: CThemeData(motion: motion),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: child!,
        ),
        home: Center(child: child),
      );

  Widget reply(String text, {bool actions = false}) => CMessage.assistant(
    actions: actions
        ? CMessageActions(children: [CButton('Copy', onPressed: () {})])
        : null,
    child: Text(text),
  );

  testWidgets('actions open below a finished reply, and not in history', (
    tester,
  ) async {
    double height() => tester.getSize(find.byType(CMessage)).height;
    await tester.pumpWidget(app(reply('Hi', actions: true)));
    final full = height();
    await tester.pump(const Duration(milliseconds: 50));
    expect(height(), full);

    await tester.pumpWidget(app(reply('Hi')));
    await tester.pump(const Duration(milliseconds: 16));
    expect(find.semantics.byLabel('Copy'), findsNothing);
    expect(find.text('Copy').hitTestable(), findsNothing);
    await tester.pumpAndSettle();
    final short = height();
    expect(find.text('Copy'), findsNothing);

    await tester.pumpWidget(app(reply('Hi', actions: true)));
    await tester.pump(const Duration(milliseconds: 80));
    expect(height(), inExclusiveRange(short, full));
    await tester.pumpAndSettle();
    expect(height(), full);
    await tester.pumpWidget(app(reply('Hi there', actions: true)));
    await tester.pump(const Duration(milliseconds: 50));
    expect(height(), full);
  });

  testWidgets('the dots keep going while the label changes', (tester) async {
    await tester.pumpWidget(app(const CStreamingIndicator(label: 'Reading')));
    await tester.pump(const Duration(milliseconds: 600));
    final spinner = tester.state(find.byType(CSpinner));
    await tester.pumpWidget(app(const CStreamingIndicator(label: 'Writing')));
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.state(find.byType(CSpinner)), same(spinner));
    expect(find.text('Reading'), findsOneWidget);
    expect(find.semantics.byLabel('Reading'), findsNothing);
    expect(find.semantics.byLabel('Writing'), findsOne);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Reading'), findsNothing);
    await tester.pumpWidget(app(const CStreamingIndicator()));
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    expect(find.text('Writing'), findsNothing);
    expect(tester.state(find.byType(CSpinner)), same(spinner));
  });

  for (final (name, motion, still) in [
    ('reduced motion', CMotion.standard, true),
    ('no motion', CMotion.none, false),
  ]) {
    testWidgets('$name changes at once', (tester) async {
      Widget build(Widget child) => app(child, motion: motion, still: still);
      await tester.pumpWidget(build(reply('Hi', actions: true)));
      final full = tester.getSize(find.byType(CMessage));
      await tester.pumpWidget(build(reply('Hi')));
      await tester.pumpWidget(build(reply('Hi', actions: true)));
      expect(tester.getSize(find.byType(CMessage)), full);
      await tester.pumpWidget(build(const CStreamingIndicator(label: 'a')));
      await tester.pumpWidget(build(const CStreamingIndicator(label: 'b')));
      await tester.pump();
      expect(find.text('a'), findsNothing);
      expect(find.text('b'), findsOneWidget);
    });
  }
}
