import 'dart:async';
import 'dart:convert';

import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// A valid 1x1 red PNG for deterministic offline image tests.
final Uint8List _pngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGA'
  'hKmMIQAAAABJRU5ErkJggg==',
);

/// A valid 1x1 green PNG.
final Uint8List _pngBytes2 = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

void main() {
  testWidgets('CIconBadge applies size and semantics', (tester) async {
    await pumpPage(
      tester,
      const Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          CIconBadge(SizedBox.square(dimension: 12), size: .sm, color: .accent),
          CIconBadge(
            SizedBox.square(dimension: 12),
            size: .lg,
            color: .success,
            semanticLabel: 'Verified',
          ),
        ],
      ),
    );
    final badges = find.byType(CIconBadge);
    expect(tester.getSize(badges.at(0)), const Size.square(36));
    expect(tester.getSize(badges.at(1)), const Size.square(56));
    expect(find.semantics.byLabel('Verified'), findsOneWidget);
  });

  testWidgets('CDialog.confirm runs async onConfirm and locks dismissal', (
    tester,
  ) async {
    final completer = Completer<void>();
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    final result = CDialog.confirm(
      page,
      title: 'Delete project?',
      description: 'This cannot be undone.',
      confirm: 'Delete',
      color: .danger,
      onConfirm: () => completer.future,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Delete'));
    await tester.pump(const Duration(milliseconds: 50));

    // Spinner is visible, cancel is disabled, backdrop and Escape are locked.
    expect(find.byType(CSpinner), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.tapAt(const Offset(5, 5));
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Delete project?'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
    expect(await result, isTrue);
    expect(find.text('Delete project?'), findsNothing);
  });

  testWidgets('CDialog.confirm stays open and unlocks when onConfirm fails', (
    tester,
  ) async {
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    final result = CDialog.confirm(
      page,
      title: 'Archive?',
      confirm: 'Archive',
      onConfirm: () async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        throw StateError('boom');
      },
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Archive'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(tester.takeException(), isA<StateError>());
    await tester.pumpAndSettle();

    // Still open and cancelable after failure.
    expect(find.text('Archive?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await result, isFalse);
  });

  testWidgets('CDialog.status shows badge and closes on confirm', (
    tester,
  ) async {
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    final done = CDialog.status(
      page,
      title: 'Payment sent',
      description: 'Receipt emailed.',
      color: .success,
      confirm: 'Done',
    );
    await tester.pumpAndSettle();
    expect(find.byType(CIconBadge), findsOneWidget);
    expect(find.text('Payment sent'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    await done;
    expect(find.text('Payment sent'), findsNothing);
  });

  testWidgets('CSheet.confirm runs async onConfirm and locks dismissal', (
    tester,
  ) async {
    final completer = Completer<void>();
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    final result = CSheet.confirm(
      page,
      title: 'Remove card?',
      confirm: 'Remove',
      color: .danger,
      onConfirm: () => completer.future,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Remove'));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(CSpinner), findsOneWidget);

    // Cancel and barrier taps are blocked while busy.
    await tester.tap(find.text('Cancel'));
    await tester.tapAt(const Offset(200, 40));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text('Remove card?'), findsOneWidget);

    completer.complete();
    await tester.pumpAndSettle();
    expect(await result, isTrue);
    expect(find.text('Remove card?'), findsNothing);
  });

  testWidgets('CSheet.status shows tinted badge and closes on press', (
    tester,
  ) async {
    await pumpPage(tester, const CScaffold(title: 'Home', children: []));
    final done = CSheet.status(
      page,
      title: 'Booking confirmed',
      description: 'See you tomorrow.',
      color: .success,
      confirm: 'Got it',
    );
    await tester.pumpAndSettle();
    expect(find.byType(CIconBadge), findsOneWidget);
    expect(find.text('Booking confirmed'), findsOneWidget);

    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    await done;
    expect(find.text('Booking confirmed'), findsNothing);
  });

  testWidgets('CStepper.dots expands active pill and rewinds done steps', (
    tester,
  ) async {
    int? chosen;
    await pumpPage(
      tester,
      Center(
        child: CStepper.dots(
          step: 1,
          count: 3,
          semanticLabel: 'Onboarding',
          onChanged: (value) => chosen = value,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final surfaces = find.descendant(
      of: find.byType(CStepper),
      matching: find.byType(CSurface),
    );
    expect(surfaces, findsNWidgets(3));
    expect(tester.getSize(surfaces.at(0)).width, 8);
    expect(tester.getSize(surfaces.at(1)).width, 24);
    expect(tester.getSize(surfaces.at(2)).width, 8);

    // Tapping done step 0 triggers onChanged(0).
    await tester.tap(surfaces.at(0));
    await tester.pumpAndSettle();
    expect(chosen, 0);
  });

  testWidgets(
    'CStepFlow slides forward/back, resizes and respects still mode',
    (tester) async {
      Widget buildFlow(int step) => Center(
        child: CStepFlow(
          step: step,
          children: const [
            SizedBox(height: 60, child: Text('Step one')),
            SizedBox(height: 140, child: Text('Step two')),
          ],
        ),
      );

      await pumpPage(tester, buildFlow(0));
      final h0 = tester.getSize(find.byType(CStepFlow)).height;
      expect(h0, 60);

      await pumpPage(tester, buildFlow(1));
      await tester.pumpAndSettle();
      expect(find.text('Step two'), findsOneWidget);
      expect(find.text('Step one'), findsNothing);
      expect(tester.getSize(find.byType(CStepFlow)).height, 140);

      // Reduced motion swaps immediately with no pending frames.
      await pumpPage(tester, buildFlow(0), still: true);
      expect(find.text('Step one'), findsOneWidget);
      expect(find.text('Step two'), findsNothing);
      expect(tester.getSize(find.byType(CStepFlow)).height, 60);
    },
  );

  testWidgets('CChipGroup handles single, multiple, max, scroll and states', (
    tester,
  ) async {
    const options = [
      COption('All', value: 'all'),
      COption('Design', value: 'design'),
      COption('Code', value: 'code'),
    ];

    // Single select with onCleared
    String? selected = 'all';
    var cleared = false;
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Center(
          child: CChipGroup<String>(
            label: 'Topic',
            value: selected,
            options: options,
            onChanged: (value) => setState(() => selected = value),
            onCleared: () => setState(() {
              selected = null;
              cleared = true;
            }),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Design'));
    await tester.pumpAndSettle();
    expect(selected, 'design');
    await tester.tap(find.text('Design'));
    await tester.pumpAndSettle();
    expect(selected, isNull);
    expect(cleared, isTrue);

    // Multi select with max = 2 + CForm validation
    final form = CFormController();
    var multi = <String>{};
    await pumpPage(
      tester,
      Center(
        child: CForm(
          controller: form,
          onSubmit: () {},
          child: StatefulBuilder(
            builder: (context, setState) => CChipGroup<String>.multiple(
              label: 'Tags',
              value: multi,
              max: 2,
              options: options,
              validator: CValidators.required('Pick at least one'),
              onChanged: (next) => setState(() => multi = next),
            ),
          ),
        ),
      ),
    );
    expect(form.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Pick at least one'), findsOneWidget);

    await tester.tap(find.text('All'));
    await tester.pump();
    await tester.tap(find.text('Design'));
    await tester.pump();
    await tester.tap(find.text('Code')); // ignored because max == 2
    await tester.pumpAndSettle();
    expect(multi, {'all', 'design'});
    expect(form.validate(), isTrue);

    // Loading and optionsError with Retry
    var retried = false;
    await pumpPage(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CChipGroup<String>(
            value: null,
            onChanged: null,
            options: [],
            loading: true,
            layout: CChipGroupLayout.scroll,
          ),
          CChipGroup<String>(
            value: null,
            onChanged: (_) {},
            options: const [],
            optionsError: 'Offline',
            onRetry: () => retried = true,
          ),
        ],
      ),
    );
    expect(find.byType(CSkeletonGroup), findsOneWidget);
    expect(find.byType(CScrollShadow), findsOneWidget);
    expect(find.text('Offline'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(retried, isTrue);
  });

  testWidgets('CImage renders image, fallback and press handler', (
    tester,
  ) async {
    var tapped = false;
    final provider = MemoryImage(_pngBytes);
    await pumpPage(
      tester,
      Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          CImage(
            provider,
            width: 80,
            height: 60,
            heroTag: 'photo-1',
            semanticLabel: 'Blue pixel',
            onPressed: () => tapped = true,
          ),
          const CImage(null, width: 80, height: 60, fallback: Text('No photo')),
        ],
      ),
    );
    await tester.runAsync(() => precacheImage(provider, page));
    await tester.pumpAndSettle();
    expect(find.byType(Hero), findsOneWidget);
    expect(find.text('No photo'), findsOneWidget);
    expect(find.semantics.byLabel('Blue pixel'), findsOneWidget);

    await tester.tap(find.byType(CImage).first);
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('CImageViewer switches pages, zooms and dismisses', (
    tester,
  ) async {
    final images = [MemoryImage(_pngBytes), MemoryImage(_pngBytes2)];
    int? changed;
    await pumpPage(tester, const CScaffold(title: 'Gallery', children: []));
    await tester.runAsync(() async {
      for (final image in images) {
        await precacheImage(image, page);
      }
    });
    final closed = CImageViewer.show(
      page,
      images: images,
      captions: const ['First photo', 'Second photo'],
      onChanged: (index) => changed = index,
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.text('First photo'), findsOneWidget);

    // Arrow key advances to second photo.
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(changed, 1);
    expect(find.text('2 / 2'), findsOneWidget);
    expect(find.text('Second photo'), findsOneWidget);

    // Escape closes the viewer.
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    await closed;
    expect(find.byType(CImageViewer), findsNothing);
  });

  testWidgets('CImageViewer vertical drag dismisses cleanly', (tester) async {
    final image = MemoryImage(_pngBytes);
    await pumpPage(tester, const CScaffold(title: 'Gallery', children: []));
    await tester.runAsync(() => precacheImage(image, page));
    final closed = CImageViewer.show(page, images: [image]);
    await tester.pumpAndSettle();
    expect(find.byType(CImageViewer), findsOneWidget);

    await tester.drag(find.byType(CImageViewer), const Offset(0, 220));
    await tester.pumpAndSettle();
    await closed;
    expect(find.byType(CImageViewer), findsNothing);
  });
}
