import 'dart:convert';

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

final Uint8List _pixel = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGA'
  'WjR9awAAAABJRU5ErkJggg==',
);

void main() {
  Future<void> show(
    WidgetTester tester,
    Widget child, {
    double width = 500,
  }) async {
    await tester.pumpWidget(
      CApp(
        home: Center(
          child: SizedBox(width: width, child: child),
        ),
      ),
    );
    // Not pumpAndSettle, because unknown progress never settles.
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('opens and removes, each with its own button', (tester) async {
    final calls = <String>[];
    await show(
      tester,
      CAttachment(
        'report.pdf',
        description: '2.4 MB',
        onPressed: () => calls.add('open'),
        onRemove: () => calls.add('remove'),
        onRetry: () => calls.add('retry'),
      ),
    );
    expect(find.bySemanticsLabel('Retry report.pdf'), findsNothing);
    await tester.tap(find.text('report.pdf'));
    await tester.tap(find.bySemanticsLabel('Remove report.pdf'));
    expect(calls, ['open', 'remove']);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, ['open', 'remove', 'open', 'remove']);
  });

  testWidgets('shows and announces the progress', (tester) async {
    final handle = tester.ensureSemantics();
    for (final (progress, value) in [(.4, '40%'), (null, 'Loading')]) {
      await show(
        tester,
        CAttachment('video.mp4', status: .uploading, progress: progress),
      );
      expect(tester.widget<CProgress>(find.byType(CProgress)).value, progress);
      expect(
        tester.getSemantics(find.text('video.mp4')),
        isSemantics(label: 'video.mp4', value: value),
      );
    }
    await show(tester, const CAttachment('video.mp4', progress: 1));
    expect(find.byType(CProgress), findsNothing);
    handle.dispose();
  });

  testWidgets('says what went wrong and tries again', (tester) async {
    final handle = tester.ensureSemantics();
    var retries = 0;
    await show(
      tester,
      CAttachment(
        'notes.txt',
        description: '3 KB',
        status: .error,
        error: 'Too large',
        onRetry: () => retries++,
      ),
    );
    expect(find.text('3 KB'), findsNothing);
    expect(
      tester.getSemantics(find.text('notes.txt')),
      isSemantics(label: 'notes.txt\nToo large', isLiveRegion: true),
    );
    await tester.tap(find.bySemanticsLabel('Retry notes.txt'));
    expect(retries, 1);

    await show(tester, const CAttachment('notes.txt', status: .error));
    expect(find.text("Couldn't load"), findsOneWidget);
    handle.dispose();
  });

  testWidgets('shows a picture, also while it uploads', (tester) async {
    await show(
      tester,
      CAttachment(
        'photo.png',
        image: MemoryImage(_pixel),
        status: .uploading,
        progress: .5,
      ),
    );
    expect(find.byType(CImage), findsOneWidget);
    expect(find.byType(CProgress), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('wraps tiles and lists rows', (tester) async {
    final key = GlobalKey();
    for (final layout in CAttachmentLayout.values) {
      await show(
        tester,
        CAttachments(
          layout: layout,
          children: [
            CAttachment('a', key: key),
            const CAttachment('b', key: ValueKey('b')),
            const CAttachment('c'),
          ],
        ),
      );
      final a = tester.getRect(find.byType(CAttachment).at(0));
      final b = tester.getRect(find.byType(CAttachment).at(1));
      final c = tester.getRect(find.byType(CAttachment).at(2));
      if (layout == CAttachmentLayout.wrap) {
        expect(a.width, 220);
        expect((b.left, b.top), (a.right + 8, a.top));
        expect((c.left, c.top), (a.left, a.bottom + 8));
      } else {
        expect(a.width, 500);
        expect((b.left, b.top), (a.left, a.bottom + 8));
      }
    }
  });

  testWidgets('retrying with the keyboard keeps the place', (tester) async {
    final calls = <String>[];
    Widget page(CAttachmentStatus status) => CAttachment(
      'notes.txt',
      status: status,
      onRetry: () => calls.add('retry'),
      onRemove: () => calls.add('remove'),
    );
    await show(tester, page(.error));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await show(tester, page(.uploading));
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, ['retry']);
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'CAttachment');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(calls, ['retry', 'remove']);
  });

  testWidgets('fits a narrow space and a row', (tester) async {
    const name = 'a-very-long-file-name-that-does-not-fit-anywhere.pdf';
    await show(
      tester,
      CAttachments(
        children: [
          CAttachment(name, status: .error, onRetry: () {}, onRemove: () {}),
        ],
      ),
      width: 180,
    );
    expect(tester.takeException(), isNull);
    await show(tester, const Row(children: [CAttachment(name)]));
    expect(tester.getSize(find.byType(CAttachment)).width, 240);
  });

  Widget files(List<String> names, {void Function(String name)? onRemove}) =>
      CAttachments(
        children: [
          for (final name in names)
            CAttachment(
              name,
              key: ValueKey(name),
              onRemove: onRemove == null ? null : () => onRemove(name),
            ),
        ],
      );
  Future<void> put(WidgetTester tester, Widget child, {bool still = false}) =>
      tester.pumpWidget(
        CApp(
          home: MediaQuery(
            data: MediaQueryData(
              size: const Size(800, 600),
              disableAnimations: still,
            ),
            child: Center(child: SizedBox(width: 240, child: child)),
          ),
        ),
      );
  double height(WidgetTester tester) =>
      tester.getSize(find.byType(CAttachments)).height;
  double opacity(WidgetTester tester, String name) => tester
      .widget<FadeTransition>(
        find
            .ancestor(
              of: find.text(name),
              matching: find.descendant(
                of: find.byType(CAttachments),
                matching: find.byType(FadeTransition),
              ),
            )
            .first,
      )
      .opacity
      .value;

  testWidgets('the first attachments are just there', (tester) async {
    await put(tester, files(['a', 'b']));
    expect(opacity(tester, 'a'), 1);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('adding and removing springs, and the rest makes room', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await put(tester, files(['a', 'b']));
    final full = height(tester);
    // From the top, because the group stays in the middle of the page.
    double second() =>
        tester.getTopLeft(find.text('b')).dy -
        tester.getTopLeft(find.byType(CAttachments)).dy;
    final low = second();

    await put(tester, files(['a', 'b', 'c']));
    await tester.pump(const Duration(milliseconds: 60));
    expect(opacity(tester, 'a'), 1);
    expect(opacity(tester, 'c'), inExclusiveRange(0, 1));
    expect(height(tester), greaterThan(full));
    await tester.pumpAndSettle();
    final taller = height(tester);

    await put(tester, files(['b', 'c']));
    expect(second(), closeTo(low, .01));
    await tester.pump(const Duration(milliseconds: 60));
    expect(find.text('a'), findsOneWidget);
    expect(find.semantics.byLabel('a'), findsNothing);
    expect(second(), lessThan(low));
    expect(height(tester), inExclusiveRange(full, taller));

    // Back again, before it was gone.
    final faded = opacity(tester, 'a');
    await put(tester, files(['a', 'b', 'c']));
    expect(opacity(tester, 'a'), closeTo(faded, .01));
    await tester.pumpAndSettle();
    expect(height(tester), taller);

    await put(tester, files(['b', 'c']));
    await tester.pumpAndSettle();
    expect(find.text('a'), findsNothing);
    expect(height(tester), full);
    handle.dispose();
  });

  testWidgets('reduced motion changes at once', (tester) async {
    await put(tester, files(['a', 'b']), still: true);
    final full = height(tester);
    await put(tester, files(['b']), still: true);
    expect(tester.hasRunningAnimations, isFalse);
    await tester.pump();
    expect(find.text('a'), findsNothing);
    expect(height(tester), lessThan(full));

    // Also when it is turned on halfway.
    await put(tester, files(['a', 'b']));
    await tester.pump(const Duration(milliseconds: 60));
    await put(tester, files(['a', 'b']), still: true);
    await tester.pump();
    expect(height(tester), full);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('the keyboard can remove one after the other', (tester) async {
    var names = ['a', 'b', 'c'];
    await put(
      tester,
      StatefulBuilder(
        builder: (context, setState) => files(
          names,
          onRemove: (name) => setState(
            () => names = [
              for (final other in names)
                if (other != name) other,
            ],
          ),
        ),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    for (final left in [
      ['a', 'c'],
      ['a'],
      <String>[],
    ]) {
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(names, left);
    }
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('a global key can move elsewhere at once', (tester) async {
    final key = GlobalKey();
    Widget page({required bool sent}) => Column(
      children: [
        if (sent) CAttachment('a', key: key),
        CAttachments(children: [if (!sent) CAttachment('a', key: key)]),
      ],
    );
    await put(tester, page(sent: false));
    await put(tester, page(sent: true));
    expect(tester.takeException(), isNull);
    await tester.pumpAndSettle();
    expect(find.text('a'), findsOneWidget);
  });
}
