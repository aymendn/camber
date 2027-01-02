import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('artifact switches app widgets on a narrow screen', (
    tester,
  ) async {
    await tester.pumpWidget(
      const CApp(
        home: Center(
          child: SizedBox(
            width: 220,
            child: CArtifact(
              'Quarterly revenue by region',
              preview: Text('Chart'),
              source: Text('Code'),
            ),
          ),
        ),
      ),
    );
    expect(find.text('Chart'), findsOneWidget);
    expect(find.text('Code'), findsNothing);
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    expect(find.text('Chart'), findsNothing);
    expect(find.text('Code'), findsOneWidget);
    await tester.tap(find.text('Preview'));
    await tester.pumpAndSettle();
    expect(find.text('Chart'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('controlled selection and preview-only fallback', (tester) async {
    final changes = <CArtifactView>[];
    Widget page(CArtifactView view, {bool source = true}) => CApp(
      home: Center(
        child: CArtifact(
          'Example',
          preview: const Text('Result'),
          source: source ? const Text('Code') : null,
          value: view,
          onChanged: changes.add,
        ),
      ),
    );
    await tester.pumpWidget(page(.preview));
    await tester.tap(find.text('Source'));
    await tester.pumpAndSettle();
    expect(changes, [CArtifactView.source]);
    expect(find.text('Result'), findsOneWidget);
    await tester.pumpWidget(page(.source));
    expect(find.text('Code'), findsOneWidget);
    await tester.pumpWidget(page(.source, source: false));
    expect(find.text('Result'), findsOneWidget);
    expect(find.text('Source'), findsNothing);
  });

  group('switching', () {
    final preview = GlobalKey();
    var taps = 0;
    Widget page(
      CArtifactView view, {
      bool still = false,
      CMotion? motion,
      String title = 'Example',
    }) => CApp(
      theme: motion == null ? null : CThemeData(motion: motion),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: still),
          child: Center(
            child: CArtifact(
              title,
              value: view,
              preview: SizedBox(
                key: preview,
                height: 200,
                child: Align(
                  alignment: .topCenter,
                  child: CButton('Run', onPressed: () => taps++),
                ),
              ),
              source: const SizedBox(height: 60, child: Text('Code')),
            ),
          ),
        ),
      ),
    );
    double height(WidgetTester tester) =>
        tester.getSize(find.byType(CArtifact)).height;

    testWidgets('moves from one view to the other and back', (tester) async {
      taps = 0;
      await tester.pumpWidget(page(.preview));
      expect(tester.hasRunningAnimations, isFalse);
      final tall = height(tester);
      await tester.pumpWidget(page(.preview, title: 'Renamed'));
      expect(tester.hasRunningAnimations, isFalse);

      await tester.pumpWidget(page(.source));
      await tester.pump(const Duration(milliseconds: 60));
      expect(find.text('Run'), findsOneWidget);
      expect(find.text('Code'), findsOneWidget);
      expect(height(tester), inExclusiveRange(tall - 140, tall));
      expect(find.semantics.byLabel('Run'), findsNothing);
      expect(find.semantics.byLabel('Code'), findsOne);
      await tester.tap(find.text('Run'), warnIfMissed: false);
      expect(taps, 0);

      // Turning back uses the same view, also with a global key.
      await tester.pumpWidget(page(.preview));
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('Code'), findsNothing);
      expect(height(tester), tall);
      await tester.tap(find.text('Run'));
      expect(taps, 1);

      await tester.pumpWidget(page(.source));
      await tester.pumpAndSettle();
      expect(find.text('Run'), findsNothing);
      expect(height(tester), closeTo(tall - 140, .01));
    });

    for (final (name, still, motion) in [
      ('reduced motion', true, null),
      ('a theme without motion', false, CMotion.none),
    ]) {
      testWidgets('$name switches at once', (tester) async {
        await tester.pumpWidget(page(.preview, still: still, motion: motion));
        final tall = height(tester);
        await tester.pumpWidget(page(.source, still: still, motion: motion));
        await tester.pump();
        expect(find.text('Run'), findsNothing);
        expect(height(tester), closeTo(tall - 140, .01));
        expect(tester.hasRunningAnimations, isFalse);
      });
    }
  });

  testWidgets('losing the source shows the preview at once', (tester) async {
    Widget page(Widget? source) => CApp(
      home: CArtifact(
        'Result',
        value: .source,
        preview: const Text('Preview'),
        source: source,
      ),
    );
    await tester.pumpWidget(page(const Text('Code')));
    await tester.pumpWidget(page(null));
    await tester.pump(const Duration(milliseconds: 30));
    final opacity = tester.widget<Opacity>(
      find
          .ancestor(of: find.text('Preview'), matching: find.byType(Opacity))
          .first,
    );
    expect(opacity.opacity, 1);
  });
}
