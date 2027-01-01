import 'dart:io';

import 'package:camber/camber.dart';
import 'package:camber_gallery/main.dart';
import 'package:camber_gallery/navigation.g.dart';
import 'package:camber_gallery/pages/components.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../site/test/snippets.dart';

/// Other values for a control, to try each of them.
List<Object?> _others(PlaygroundControl<Object?> control) => switch (control) {
  PlaygroundToggle(:final initial) => [!initial],
  PlaygroundSlider(:final min, :final max) => [min, max],
  PlaygroundColor() => [CColor.danger],
  PlaygroundChoice(:final options) => options.values.toList(),
  PlaygroundState() => const [],
};

void main() {
  Future<PlaygroundWidgetState> open(WidgetTester tester, String page) async {
    await tester.pumpWidget(
      GalleryApp(key: ValueKey(page), parameters: {'c': page}),
    );
    await tester.pump(const Duration(milliseconds: 100));
    return tester.state(find.byType(Playground));
  }

  test('every component has a playground', () {
    for (final page in componentPages) {
      expect(page.playground, isNotNull, reason: page.id);
    }
  });

  for (final (name, size) in [
    ('desktop', const Size(1280, 1000)),
    ('small phone', const Size(320, 700)),
  ]) {
    testWidgets('every setting works on a $name', (tester) async {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      for (final page in componentPages) {
        final state = await open(tester, page.id);
        expect(tester.takeException(), isNull, reason: page.id);
        final values = state.values;
        for (final control in values.controls) {
          for (final other in _others(control)) {
            values.set(control, other);
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 700));
            expect(
              tester.takeException(),
              isNull,
              reason: '${page.id}, ${control.label}: $other',
            );
          }
          // One at a time first, then all of them together below.
          values.set(control, control.initial);
        }
        for (final control in values.controls) {
          values.set(control, _others(control).lastOrNull ?? values(control));
        }
        await tester.pump(const Duration(milliseconds: 700));
        expect(tester.takeException(), isNull, reason: '${page.id}, all');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  testWidgets('the code of every setting compiles', (tester) async {
    final samples = <Sample>[];
    for (final page in componentPages) {
      final state = await open(tester, page.id);
      final playground = state.widget;
      void add(String where, PlaygroundValues values) =>
          samples.add((where: where, code: playground.code(values)));
      final all = PlaygroundValues(playground.controls);
      add(page.id, all);
      for (final control in playground.controls) {
        for (final other in _others(control)) {
          final values = PlaygroundValues(playground.controls)
            ..set(control, other);
          add('${page.id}, ${control.label}: $other', values);
          all.set(control, other);
        }
      }
      add('${page.id}, all', all);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    final root = Directory('../..').resolveSymbolicLinksSync();
    final problems = await tester.runAsync(() => findProblems(samples, root));
    expect(problems, isEmpty, reason: problems!.join('\n'));
  }, timeout: const Timeout(Duration(minutes: 5)));

  testWidgets('the code follows the controls, and reset undoes them', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(1280, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, 'button');
    const plain = "CButton('New project', onPressed: create)";
    expect(find.text(plain), findsOneWidget);
    await tester.tap(
      find.descendant(
        of: find.byType(Playground),
        matching: find.text('Loading'),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(plain), findsNothing);
    expect(find.textContaining('loading: true'), findsOneWidget);
    await tester.tap(find.text('Reset'));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text(plain), findsOneWidget);
  });

  testWidgets('input formatting keeps what was typed in each format', (
    tester,
  ) async {
    final values = (await open(tester, 'input-formatting')).values;
    final format = values.controls
        .whereType<PlaygroundChoice<Object?>>()
        .firstWhere((control) => control.label == 'Format');
    Finder field() => find
        .descendant(
          of: find.byType(Playground),
          matching: find.byType(EditableText),
        )
        .first;
    await tester.enterText(field(), '2125550100');
    await tester.pump();
    expect(find.text('(212) 555-0100'), findsOneWidget);
    expect(find.text("unmask: '2125550100', isComplete: true"), findsOneWidget);
    values.set(format, format.options['Money']);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('parse: null'), findsOneWidget);
    await tester.enterText(field(), '1234.5');
    await tester.pump();
    expect(find.text('parse: 1234.5'), findsOneWidget);
    values.set(format, format.initial);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('(212) 555-0100'), findsOneWidget);
  });

  testWidgets('code can be copied', (tester) async {
    tester.view
      ..physicalSize = const Size(1280, 1600)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    await open(tester, 'button');
    await tester.tap(find.bySemanticsLabel('Copy code').first);
    await tester.pump();
    expect(copied, "CButton('New project', onPressed: create)");
    expect(find.bySemanticsLabel('Copied'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(find.bySemanticsLabel('Copied'), findsNothing);
  });

  test('pages are found by their keywords', () {
    final pages = {for (final page in galleryPages) page.id: page};
    expect(navigation.expand((group) => group.ids), contains('separator'));
    for (final (query, id) in [
      ('otp', 'code-field'),
      ('spinner', 'loading'),
      ('skeleton', 'loading'),
      ('overlay', 'loading'),
      ('viewer', 'image'),
      ('range', 'slider'),
    ]) {
      expect(pages[id]!.matches(query), isTrue, reason: query);
    }
  });
}
