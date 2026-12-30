import 'package:camber/camber.dart';
import 'package:camber_gallery/main.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const GalleryApp());
  }

  // Some pages have endless animations, so this can't wait for them to settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  BuildContext shell(WidgetTester tester) =>
      tester.element(find.byType(GalleryShell));

  testWidgets('the panel changes the theme, direction and text size', (
    tester,
  ) async {
    await open(tester, const Size(1280, 1000));
    await tester.tap(find.text('Dark'));
    await settle(tester);
    expect(CTheme.of(shell(tester)).brightness, Brightness.dark);

    await tester.tap(find.text('Mono'));
    await settle(tester);
    expect(CTheme.of(shell(tester)).colors.accent, const Color(0xFFFCFCFC));

    await tester.tap(find.text('Large text'));
    await settle(tester);
    expect(MediaQuery.textScalerOf(shell(tester)).scale(10), 16);

    await tester.tap(find.text('Right to left'));
    await settle(tester);
    expect(Directionality.of(shell(tester)), TextDirection.rtl);
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, options) in [
    ('desktop', const Size(1280, 1000), <String>[]),
    ('desktop, right to left', const Size(1280, 1000), ['Right to left']),
    ('phone', const Size(375, 800), <String>[]),
  ]) {
    testWidgets('every page fits on $name', (tester) async {
      await open(tester, size);
      for (final option in options) {
        await tester.tap(find.text(option));
      }
      for (final page in galleryPages) {
        final item = find.text(page.title).first;
        await tester.ensureVisible(item);
        await tester.tap(item);
        await settle(tester);
        expect(find.text(page.summary), findsOneWidget, reason: page.id);
        expect(tester.takeException(), isNull, reason: page.id);
      }
    });
  }

  testWidgets('every page fits on a phone with large text', (tester) async {
    await open(tester, const Size(375, 800));
    await tester.tap(find.bySemanticsLabel('Theme'));
    await settle(tester);
    await tester.ensureVisible(find.text('Large text'));
    await tester.tap(find.text('Large text'));
    await settle(tester);
    await tester.tap(find.text('Done'));
    await settle(tester);
    for (final page in galleryPages) {
      final item = find.text(page.title).first;
      await tester.ensureVisible(item);
      await tester.tap(item);
      await settle(tester);
      expect(tester.takeException(), isNull, reason: page.id);
    }
  });
}
