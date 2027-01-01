import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/embed.dart';
import 'package:camber_gallery/main.dart';
import 'package:camber_gallery/pages/components.dart';
import 'package:camber_gallery/settings.dart';
import 'package:camber_gallery/shell.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('adaptive mail keeps its draft across preview widths', (
    tester,
  ) async {
    tester.view
      ..physicalSize = const Size(900, 1000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const GalleryApp(
        parameters: {'c': 'scaffold', 'embed': '1', 'demo': '5'},
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'Draft');
    for (final label in ['Tablet', 'Desktop', 'Phone']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      expect(find.text('Draft'), findsOneWidget);
      if (label == 'Phone') {
        expect(find.byType(CNavigationBar<String>), findsOneWidget);
      } else {
        expect(
          tester
              .widget<CSidebar<String>>(find.byType(CSidebar<String>))
              .collapsed,
          label == 'Tablet',
        );
      }
    }
    await tester.tap(find.text('Automatic grid columns'));
    await tester.pumpAndSettle();
    expect(tester.widget<CGrid>(find.byType(CGrid)).minItemWidth, 220);
  });

  test('Blue replaces the Mono theme', () {
    final settings = GallerySettings()..design = GalleryTheme.mono;
    addTearDown(settings.dispose);
    settings.accent = GalleryAccent.blue;
    expect(settings.design, GalleryTheme.standard);
    expect(settings.theme.accent, isNull);
  });

  testWidgets('compact app bar filters mail by subject', (tester) async {
    await tester.pumpWidget(
      const GalleryApp(parameters: {'c': 'app-bar', 'embed': '1', 'demo': '2'}),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), 'COAST');
    await tester.pumpAndSettle();
    expect(find.text('Lina Haddad'), findsOneWidget);
    expect(find.text('Omar Saleh'), findsNothing);
  });

  testWidgets('selected mail moves to trash', (tester) async {
    await tester.pumpWidget(
      const GalleryApp(
        parameters: {'c': 'scaffold', 'embed': '1', 'demo': '0'},
      ),
    );
    await tester.pumpAndSettle();
    for (final label in ['Select', 'Lina Haddad', 'Move to trash (1)']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(find.text('Lina Haddad'), findsNothing);
    await tester.tap(find.text('Trash'));
    await tester.pumpAndSettle();
    expect(find.text('Lina Haddad'), findsOneWidget);
  });
  testWidgets('inbox loads another page and keeps search on an empty result', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GalleryApp(
        parameters: {'c': 'scaffold', 'embed': '1', 'demo': '3'},
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<CScaffold>(find.byType(CScaffold)).itemCount, 6);
    await tester.drag(find.text('Maya Chen'), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.widget<CScaffold>(find.byType(CScaffold)).itemCount, 10);
    final input = find.byType(EditableText);
    await tester.ensureVisible(find.byType(EditableText, skipOffstage: false));
    await tester.pumpAndSettle();
    await tester.enterText(input, 'missing');
    await tester.pumpAndSettle();
    expect(find.text('No matches'), findsOneWidget);
    expect(tester.widget<EditableText>(input).focusNode.hasFocus, isTrue);
    await tester.enterText(input, 'coast');
    await tester.pumpAndSettle();
    expect(find.text('Lina Haddad'), findsOneWidget);
    expect(find.text('1 of 1'), findsOneWidget);
  });

  testWidgets('standalone demo keeps its interaction without chrome', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GalleryApp(parameters: {'c': 'sheet', 'embed': '1', 'demo': '1'}),
    );
    expect(find.byType(CTabs<String>), findsNothing);
    expect(find.text('Bottom sheet'), findsNothing);
    expect(find.text('List with detents'), findsNothing);
    await tester.tap(find.text('Open sheet'));
    await tester.pumpAndSettle();
    expect(find.text('Choose a ride'), findsOneWidget);
  });

  testWidgets('page embed includes all examples and takes theme changes', (
    tester,
  ) async {
    await tester.pumpWidget(
      const GalleryApp(
        parameters: {
          'c': 'switch',
          'embed': '1',
          'mode': 'dark',
          'accent': 'ABCDEF',
          'radius': '3',
        },
      ),
    );
    expect(find.text('Basic'), findsOneWidget);
    expect(find.text('With label'), findsOneWidget);
    expect(find.text('Switch'), findsNothing);
    final context = tester.element(find.byType(GalleryEmbed));
    final settings = GallerySettings.of(context);
    expect(settings.transition, CThemeTransition.fade);
    expect(CTheme.of(context).brightness, Brightness.dark);
    expect(CTheme.of(context).colors.accent, const Color(0xFFABCDEF));
    expect(CTheme.of(context).radius, 3);
    settings
      ..applyEmbedTheme(mode: 'light', radius: double.nan)
      ..applyEmbedTheme(mode: 'light', accent: '#123456');
    await tester.pumpAndSettle();
    expect(CTheme.of(context).brightness, Brightness.dark);
    settings.applyEmbedTheme(mode: 'light', radius: 0);
    await tester.pumpAndSettle();
    expect(CTheme.of(context).brightness, Brightness.light);
    expect(CTheme.of(context).radius, 0);
    expect(CTheme.of(context).colors.accent, const Color(0xFFABCDEF));
  });

  testWidgets('showcase is unlisted and adapts to narrow screens', (
    tester,
  ) async {
    expect(galleryPages.any((page) => page.id == 'showcase'), isFalse);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const GalleryApp(parameters: {'c': 'showcase', 'embed': '1'}),
    );
    final settings = GallerySettings.of(
      tester.element(find.byType(GalleryEmbed)),
    );
    for (final width in [1024.0, 692.0, 320.0]) {
      tester.view.physicalSize = Size(width, 1400);
      for (final large in [false, true]) {
        settings
          ..largeText = large
          ..rtl = large;
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets(
    'a pending retry cannot replace a manually selected loading state',
    (tester) async {
      await tester.pumpWidget(
        const GalleryApp(
          parameters: {'c': 'async-view', 'embed': '1', 'demo': '0'},
        ),
      );
      await tester.tap(find.text('Error'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pump();
      await tester.tap(find.text('Empty'));
      await tester.pump();
      await tester.tap(find.text('Loading'));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      expect(
        tester.widget<CAsyncView>(find.byType(CAsyncView)).loading,
        isTrue,
      );
    },
  );

  testWidgets('nonzero docs indices still open the intended examples', (
    tester,
  ) async {
    for (final (page, index, type) in [
      ('loading', 1, CSkeleton),
      ('loading', 2, CLoadingOverlay),
      ('switch', 1, CSwitch),
    ]) {
      await tester.pumpWidget(
        GalleryApp(
          key: ValueKey((page, index)),
          parameters: {'c': page, 'embed': '1', 'demo': '$index'},
        ),
      );
      expect(find.byType(Demo), findsNothing);
      expect(find.byType(type), findsWidgets, reason: '$page $index');
    }
  });

  testWidgets('every component page can show its first example alone', (
    tester,
  ) async {
    for (final page in componentPages) {
      await tester.pumpWidget(
        GalleryApp(
          key: ValueKey(page.id),
          parameters: {'c': page.id, 'embed': '1', 'demo': '0'},
        ),
      );
      expect(find.byType(Demo), findsNothing, reason: page.id);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
