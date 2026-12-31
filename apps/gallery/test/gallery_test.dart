import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/main.dart';
import 'package:camber_gallery/navigation.g.dart';
import 'package:camber_gallery/settings.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> open(WidgetTester tester, Size size, {String? page}) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(GalleryApp(parameters: {'c': ?page}));
  }

  // Some pages have endless animations, so this can't wait for them to settle.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> choose(WidgetTester tester, String title) async {
    final browse = find.bySemanticsLabel('Browse components');
    final mobile = browse.evaluate().isNotEmpty;
    if (mobile) {
      await tester.tap(browse);
      await settle(tester);
    }
    final item = mobile
        ? find
              .descendant(of: find.byType(CDrawer), matching: find.text(title))
              .first
        : find.text(title).first;
    await tester.ensureVisible(item);
    await tester.tap(item);
    await settle(tester);
  }

  testWidgets(
    'palette commands have icons and match the search field corners',
    (tester) async {
      await open(tester, const Size(1280, 900), page: 'command-palette');
      await settle(tester);
      await tester.ensureVisible(find.text('Choose an action'));
      await tester.tap(find.text('Choose an action'));
      await settle(tester);

      expect(find.byType(CCommandPalette<String>), findsNWidgets(2));
      final rows = find.descendant(
        // The one in the dialog. Another one is part of the page.
        of: find.byType(CCommandPalette<String>).last,
        matching: find.byType(CListItem),
      );
      expect(rows, findsNWidgets(3));
      for (final row in tester.widgetList<CListItem>(rows)) {
        expect(row.leading, isNotNull);
        expect(row.style?.item?.radius, CRadius.md);
      }
    },
  );

  test('every page has exactly one navigation entry', () {
    expect(
      navigation.expand((group) => group.ids),
      unorderedEquals(galleryPages.map((page) => page.id)),
    );
  });

  testWidgets('search matches components and group names', (tester) async {
    await open(tester, const Size(1280, 900));
    final input = find.byType(EditableText).first;
    await tester.enterText(input, 'avatar');
    await tester.pump();
    expect(find.text('Avatar group'), findsOneWidget);
    expect(find.text('Gestures'), findsNothing);
    await tester.enterText(input, 'gestures');
    await tester.pump();
    expect(find.text('Sortable list'), findsOneWidget);
    expect(find.text('Avatar group'), findsNothing);
  });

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

  test('the theme is written as code', () {
    final settings = GallerySettings(parameters: const {});
    addTearDown(settings.dispose);
    expect(settings.code, 'const theme = CThemeData();');
    settings
      ..accent = GalleryAccent.pink
      ..radius = 8
      ..density = CDensity.compact
      ..motion = GalleryMotion.lively;
    expect(settings.code, '''
const theme = CThemeData(
  accent: .new(0xFFEC4899),
  radius: 8,
  density: .compact,
  motion: .lively,
);''');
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
        await choose(tester, page.title);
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
      await choose(tester, page.title);
      expect(tester.takeException(), isNull, reason: page.id);
    }
  });

  for (final (name, size, large) in [
    ('a desktop', const Size(1280, 900), false),
    ('a small phone', const Size(320, 568), false),
    ('a phone on its side', const Size(740, 360), false),
    ('a phone with large text', const Size(375, 800), true),
  ]) {
    testWidgets('every sheet fits on $name', (tester) async {
      await open(tester, size, page: 'sheet');
      if (large) tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await settle(tester);
      final buttons = find.text('Open sheet');
      final count = tester.widgetList(buttons).length;
      expect(count, 12);
      for (var i = 0; i < count; i++) {
        await tester.ensureVisible(buttons.at(i));
        await tester.tap(buttons.at(i));
        await settle(tester);
        expect(find.byType(CSheet), findsOneWidget, reason: '$i');
        expect(tester.takeException(), isNull, reason: '$i');
        Navigator.pop(tester.element(find.byType(CSheet)));
        await settle(tester);
        expect(find.byType(CSheet), findsNothing, reason: '$i');
      }
    });
  }

  for (final (name, size, scale) in [
    ('a desktop', const Size(1280, 900), 1.0),
    ('a small phone', const Size(320, 568), 1.0),
    ('a phone with large text', const Size(375, 800), 1.6),
  ]) {
    testWidgets('selects, menus, popovers and toasts fit on $name', (
      tester,
    ) async {
      await open(tester, size);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      for (final (page, triggers) in [
        ('Select', find.byWidgetPredicate((widget) => widget is CSelect)),
        ('Menu', find.byType(CMenu)),
        ('Popover', find.byType(CPopover)),
        ('Toast', find.byType(CButton)),
      ]) {
        await choose(tester, page);
        final content = find.descendant(
          of: find.byType(Demo),
          matching: triggers,
        );
        final count = tester.widgetList(content).length;
        expect(count, greaterThan(2), reason: page);
        for (var i = 0; i < count; i++) {
          final trigger = content.at(i);
          await tester.ensureVisible(trigger);
          await settle(tester);
          await tester.tap(trigger, warnIfMissed: false);
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$page $i');
          await tester.sendKeyEvent(LogicalKeyboardKey.escape);
          await tester.binding.handlePopRoute();
          await settle(tester);
          expect(tester.takeException(), isNull, reason: '$page $i');
        }
      }
      await tester.pump(const Duration(seconds: 10));
      await settle(tester);
    });
  }
}
