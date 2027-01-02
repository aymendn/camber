import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('references wrap, expose names and invoke the app', (
    tester,
  ) async {
    var opened = 0;
    await tester.pumpWidget(
      CApp(
        home: Center(
          child: SizedBox(
            width: 160,
            child: CSources(
              children: [
                CCitation(
                  '1',
                  semanticLabel: 'First reference',
                  onPressed: () => opened++,
                ),
                const CCitation(
                  'A long reference title that exceeds the available width',
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.semantics.byLabel('First reference'), findsNothing);
    await tester.tap(find.text('Sources (2)'));
    await tester.pumpAndSettle();
    expect(find.semantics.byLabel('First reference'), findsOne);
    await tester.tap(find.text('1'));
    await tester.pumpAndSettle();
    expect(opened, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('empty sources omit the disclosure', (tester) async {
    await tester.pumpWidget(const CApp(home: CSources(children: [])));
    expect(find.byType(CAccordion), findsNothing);
  });

  Widget sources({
    bool open = false,
    bool still = false,
    CMotion? motion,
    int count = 3,
  }) => CApp(
    theme: motion == null ? null : CThemeData(motion: motion),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: Center(
          child: CSources(
            initiallyOpen: open,
            children: [for (var i = 0; i < count; i++) CCitation('Source $i')],
          ),
        ),
      ),
    ),
  );
  double opacity(WidgetTester tester, int i) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text('Source $i'),
              matching: find.byType(FadeTransition),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('references arrive one after another when expanded', (
    tester,
  ) async {
    await tester.pumpWidget(sources());
    await tester.tap(find.text('Sources (3)'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(opacity(tester, 0), greaterThan(opacity(tester, 1)));
    expect(opacity(tester, 1), greaterThan(opacity(tester, 2)));
    await tester.pumpAndSettle();
    for (var i = 0; i < 3; i++) {
      expect(opacity(tester, i), 1);
    }
  });

  testWidgets('references that start expanded are just there', (tester) async {
    await tester.pumpWidget(sources(open: true));
    expect(opacity(tester, 2), 1);
    expect(tester.hasRunningAnimations, isFalse);

    // An empty group starts over.
    await tester.tap(find.text('Sources (3)'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(sources(open: true, count: 0));
    await tester.pumpWidget(sources(open: true));
    expect(find.semantics.byLabel('Source 0'), findsOne);
  });

  for (final (name, still, motion) in [
    ('reduced motion', true, null),
    ('a theme without motion', false, CMotion.none),
  ]) {
    testWidgets('$name expands references at once', (tester) async {
      await tester.pumpWidget(sources(still: still, motion: motion));
      await tester.tap(find.text('Sources (3)'));
      await tester.pump();
      await tester.pump();
      expect(opacity(tester, 2), 1);
      expect(tester.hasRunningAnimations, isFalse);
    });
  }

  testWidgets('a citation responds to a mouse and a press', (tester) async {
    await tester.pumpWidget(
      CApp(
        home: Center(child: CCitation('1', onPressed: () {})),
      ),
    );
    CPressState state() => tester
        .widget<CSurface>(
          find.descendant(
            of: find.byType(CCitation),
            matching: find.byType(CSurface),
          ),
        )
        .state;
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: .zero);
    await mouse.moveTo(tester.getCenter(find.text('1')));
    await tester.pumpAndSettle();
    expect(state().hover, 1);
    await mouse.down(tester.getCenter(find.text('1')));
    await tester.pumpAndSettle();
    expect(state().press, 1);
    await mouse.up();
    await tester.pumpAndSettle();
    expect(state().press, 0);
  }, variant: TargetPlatformVariant.only(.macOS));
}
