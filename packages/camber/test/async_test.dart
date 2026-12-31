import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('CSkeletonGroup', () {
    testWidgets('shares one shimmer ticker and loading state across children', (
      tester,
    ) async {
      var loading = true;
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CSkeletonGroup(
                  loading: loading,
                  semanticLabel: 'Loading profile',
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CSkeleton(child: Text('Lina Haddad')),
                      CSkeleton(child: Text('Beirut')),
                      CSkeleton(loading: false, child: Text('Always visible')),
                    ],
                  ),
                ),
                CButton(
                  'Toggle',
                  onPressed: () => setState(() => loading = !loading),
                ),
              ],
            ),
          ),
        ),
      );

      final builders = tester
          .widgetList<AnimatedBuilder>(
            find.descendant(
              of: find.byType(CSkeletonGroup),
              matching: find.byType(AnimatedBuilder),
            ),
          )
          .toList();
      expect(builders, hasLength(2));
      expect(identical(builders[0].listenable, builders[1].listenable), isTrue);

      final animation = builders[0].listenable as Animation<double>;
      await tester.pump(const Duration(milliseconds: 300));
      expect(animation.value, greaterThan(0));
      expect(find.semantics.byLabel('Loading profile'), findsOne);
      expect(find.semantics.byLabel('Lina Haddad'), findsNothing);
      expect(find.semantics.byLabel('Always visible'), findsOne);

      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.semantics.byLabel('Loading profile'), findsNothing);
      expect(find.semantics.byLabel('Lina Haddad'), findsOne);
      expect(find.semantics.byLabel('Beirut'), findsOne);
    });

    testWidgets('stops shimmer under reduced motion', (tester) async {
      await pumpPage(
        tester,
        const Center(
          child: CSkeletonGroup(child: CSkeleton(width: 120, height: 16)),
        ),
        still: true,
      );
      await tester.pumpAndSettle();
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(CSkeleton),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = box.decoration as ShapeDecoration;
      expect(decoration.gradient, isNull);
      expect(decoration.color, isNotNull);
    });
  });

  group('CAsyncView', () {
    testWidgets('transitions through loading, error, empty and content', (
      tester,
    ) async {
      var loading = true;
      String? error;
      Widget? empty;
      var retries = 0;

      late StateSetter update;
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return CAsyncView(
              loading: loading,
              error: error,
              onRetry: () => retries++,
              empty: empty,
              skeleton: const Column(
                mainAxisSize: MainAxisSize.min,
                children: [CSkeleton(width: 140, height: 16)],
              ),
              child: const Text('Loaded orders'),
            );
          },
        ),
      );

      expect(find.byType(CSkeletonGroup), findsOneWidget);
      expect(find.text('Loaded orders'), findsNothing);

      update(() {
        loading = false;
        error = 'Offline';
      });
      await tester.pumpAndSettle();
      expect(find.text('Offline'), findsOneWidget);
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(retries, 1);

      update(() {
        error = null;
        empty = const CEmpty('No orders yet');
      });
      await tester.pumpAndSettle();
      expect(find.text('No orders yet'), findsOneWidget);

      update(() => empty = null);
      await tester.pumpAndSettle();
      expect(find.text('Loaded orders'), findsOneWidget);
    });

    testWidgets('uses localized fallback and custom errorBuilder', (
      tester,
    ) async {
      var retries = 0;
      await pumpPage(
        tester,
        CAsyncView(
          error: '   ',
          onRetry: () => retries++,
          child: const Text('Content'),
        ),
        theme: const CThemeData(
          extensions: [CLabels(loadFailed: 'Load error', retry: 'Try again')],
        ),
      );
      expect(find.text('Load error'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(retries, 1);

      await pumpPage(
        tester,
        CAsyncView(
          error: 'Boom',
          onRetry: () => retries++,
          errorBuilder: (context, error, retry) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Custom: $error'),
              CButton('Reload', onPressed: retry),
            ],
          ),
          child: const Text('Content'),
        ),
      );
      expect(find.text('Custom: Boom'), findsOneWidget);
      await tester.tap(find.text('Reload'));
      await tester.pumpAndSettle();
      expect(retries, 2);
    });

    testWidgets('stops outgoing state from catching taps during switch', (
      tester,
    ) async {
      var oldTaps = 0;
      var newTaps = 0;
      var showError = true;
      late StateSetter update;

      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Center(
              child: CAsyncView(
                error: showError ? 'Failed' : null,
                onRetry: () => oldTaps++,
                child: CButton('Open', onPressed: () => newTaps++),
              ),
            );
          },
        ),
      );

      update(() => showError = false);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.tap(find.text('Retry'), warnIfMissed: false);
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(oldTaps, 0);
      expect(newTaps, 1);
    });

    testWidgets('respects reduced motion', (tester) async {
      var loading = true;
      late StateSetter update;
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return CAsyncView(loading: loading, child: const Text('Ready'));
          },
        ),
        still: true,
      );
      expect(find.byType(CSpinner), findsOneWidget);
      update(() => loading = false);
      await tester.pump();
      expect(find.text('Ready'), findsOneWidget);
      expect(find.byType(CSpinner), findsNothing);
    });
  });

  group('CLoadingOverlay', () {
    testWidgets('blocks taps, focus and semantics while loading', (
      tester,
    ) async {
      var taps = 0;
      var loading = false;
      final focus = FocusNode();
      addTearDown(focus.dispose);
      late StateSetter update;

      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Center(
              child: CLoadingOverlay(
                loading: loading,
                label: 'Saving changes',
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 12,
                  children: [
                    CTextField(focusNode: focus, label: 'Name'),
                    CButton('Save', onPressed: () => taps++),
                  ],
                ),
              ),
            );
          },
        ),
      );

      focus.requestFocus();
      await tester.pumpAndSettle();
      expect(focus.hasFocus, isTrue);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(taps, 1);

      update(() => loading = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(focus.hasFocus, isFalse);
      expect(find.text('Saving changes'), findsOneWidget);
      expect(find.semantics.byLabel('Saving changes'), findsOne);
      expect(find.semantics.byLabel('Save'), findsNothing);

      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 50));
      expect(taps, 1);

      update(() => loading = false);
      await tester.pumpAndSettle();
      expect(find.byType(CSpinner), findsNothing);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(taps, 2);
    });

    testWidgets('supports custom indicator and style', (tester) async {
      await pumpPage(
        tester,
        const Center(
          child: CLoadingOverlay(
            loading: true,
            semanticLabel: 'Uploading',
            indicator: Text('Custom loader'),
            style: CLoadingOverlayStyle(blur: 0),
            child: SizedBox(width: 200, height: 120),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Custom loader'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNothing);
      expect(find.bySemanticsLabel('Uploading'), findsOneWidget);
    });
  });

  group('CSelect async error and retry', () {
    testWidgets('recovers from onSearch failure with Retry in menu and sheet', (
      tester,
    ) async {
      for (final presentation in [CPresentation.menu, CPresentation.sheet]) {
        var attempts = 0;
        String? chosen;
        await pumpPage(
          tester,
          StatefulBuilder(
            builder: (context, setState) => Align(
              alignment: Alignment.topCenter,
              child: CSelect<String>(
                placeholder: 'City',
                presentation: presentation,
                value: chosen,
                options: const [],
                onSearch: (query) async {
                  attempts++;
                  if (attempts == 1) throw StateError('network down');
                  return const [COption('Lisbon', value: 'lisbon')];
                },
                onChanged: (value) => setState(() => chosen = value),
              ),
            ),
          ),
          size: const Size(800, 800),
        );

        await tester.tap(find.text('City'));
        await tester.pumpAndSettle();
        expect(find.text("Couldn't load"), findsOneWidget);
        expect(find.text('No results'), findsNothing);

        await tester.tap(find.text('Retry'));
        await tester.pumpAndSettle();
        expect(attempts, 2);
        expect(find.text('Lisbon'), findsOneWidget);

        await tester.tap(find.text('Lisbon'));
        await tester.pumpAndSettle();
        expect(chosen, 'lisbon');
      }
    });

    testWidgets('shows loading, optionsError and live updates in sheet', (
      tester,
    ) async {
      var loading = true;
      String? optionsError;
      var options = const <COption<String>>[];
      String? chosen;
      final pending = Completer<void>();

      late StateSetter update;
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Align(
              alignment: Alignment.topCenter,
              child: CSelect<String>(
                placeholder: 'Country',
                presentation: CPresentation.sheet,
                value: chosen,
                options: options,
                loading: loading,
                optionsError: optionsError,
                onRetry: () async {
                  setState(() {
                    loading = true;
                    optionsError = null;
                  });
                  await pending.future;
                  setState(() {
                    loading = false;
                    options = const [COption('Morocco', value: 'ma')];
                  });
                },
                onChanged: (value) => setState(() => chosen = value),
              ),
            );
          },
        ),
      );

      expect(find.byType(CSpinner), findsOneWidget);
      await tester.tap(find.text('Country'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Loading'), findsOneWidget);

      update(() {
        loading = false;
        optionsError = 'Server unavailable';
      });
      await tester.pumpAndSettle();
      expect(find.text('Server unavailable'), findsOneWidget);

      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.text('Loading'), findsOneWidget);

      pending.complete();
      await tester.pumpAndSettle();
      expect(find.text('Morocco'), findsOneWidget);

      await tester.tap(find.text('Morocco'));
      await tester.pumpAndSettle();
      expect(chosen, 'ma');
    });
  });

  testWidgets('skeleton shapes have their size', (tester) async {
    await pumpPage(
      tester,
      const SingleChildScrollView(
        child: Column(
          children: [
            CSkeleton.circle(diameter: 48),
            CSkeleton.text(key: ValueKey('text'), lineHeight: 10),
            CSkeleton.listTile(action: true),
            CSkeleton.card(),
          ],
        ),
      ),
    );
    expect(tester.getSize(find.byType(CSkeleton).first), const Size(48, 48));
    // Three lines and two gaps.
    expect(tester.getSize(find.byKey(const ValueKey('text'))).height, 46);
  });

  testWidgets('an overlay waits, and its button can be pressed', (
    tester,
  ) async {
    var cancelled = 0;
    var behind = 0;
    Widget build({required bool loading}) => Center(
      child: CLoadingOverlay(
        loading: loading,
        delay: const Duration(milliseconds: 200),
        indicator: CButton('Cancel', onPressed: () => cancelled++),
        child: SizedBox.square(
          dimension: 300,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => behind++,
          ),
        ),
      ),
    );
    await pumpPage(tester, build(loading: false));
    await pumpPage(tester, build(loading: true));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Cancel'), findsNothing);
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getTopLeft(find.byType(CLoadingOverlay)) + const Offset(9, 9),
    );
    expect((cancelled, behind), (1, 0));
  });

  testWidgets('a linear progress fits a row', (tester) async {
    await pumpPage(tester, const Row(children: [CProgress(value: .5)]));
    expect(tester.getSize(find.byType(CProgress)).width, 200);
  });

  testWidgets('refreshing keeps the content', (tester) async {
    await pumpPage(
      tester,
      const CAsyncView(refreshing: true, child: Text('Mail')),
    );
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mail'), findsOne);
    expect(find.byType(CProgress), findsOne);
  });
}
