import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

Future<TestGesture> hover(WidgetTester tester, Finder target) async {
  final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
  addTearDown(mouse.removePointer);
  await mouse.addPointer(location: Offset.zero);
  await mouse.moveTo(tester.getCenter(target));
  await tester.pump(const Duration(seconds: 1));
  await tester.pumpAndSettle();
  return mouse;
}

/// A page inside a smaller navigator, next to a sidebar.
Future<BuildContext> pumpNested(WidgetTester tester) async {
  late BuildContext inner;
  await pumpPage(
    tester,
    Row(
      children: [
        const SizedBox(width: 100, child: Text('Side')),
        Expanded(
          child: Navigator(
            onGenerateRoute: (_) => CPageRoute<void>(
              builder: (context) {
                inner = context;
                return const Text('Inner');
              },
            ),
          ),
        ),
      ],
    ),
  );
  return inner;
}

void main() {
  group('CDialog', () {
    testWidgets('can stay inside of a nested navigator', (tester) async {
      final inner = await pumpNested(tester);
      CDialog.show<void>(
        inner,
        useRootNavigator: false,
        builder: (_) => const CDialog(title: 'Hi'),
      ).ignore();
      await tester.pumpAndSettle();
      final navigator = tester.state<NavigatorState>(
        find
            .ancestor(of: find.text('Hi'), matching: find.byType(Navigator))
            .first,
      );
      expect(navigator, Navigator.of(inner));
    });

    testWidgets('a close button closes it', (tester) async {
      await pumpPage(tester, const SizedBox());
      CDialog.show<void>(
        page,
        builder: (_) => const CDialog(title: 'Hi', closeButton: true),
      ).ignore();
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Hi'), findsNothing);
    });

    testWidgets('back only closes what can be dismissed', (tester) async {
      await pumpPage(tester, const SizedBox());
      for (final dismissible in [false, true]) {
        CDialog.show<void>(
          page,
          dismissible: dismissible,
          builder: (_) => CDialog(title: 'Open $dismissible'),
        ).ignore();
        await tester.pumpAndSettle();
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.text('Open $dismissible'),
          dismissible ? findsNothing : findsOneWidget,
        );
      }
    });

    testWidgets('takes its own style', (tester) async {
      await pumpPage(tester, const SizedBox());
      CDialog.confirm(
        page,
        title: 'Sure?',
        style: const .new(maxWidth: 200),
      ).ignore();
      await tester.pumpAndSettle();
      expect(tester.getSize(find.byType(CDialog)).width, 200);
    });
  });

  group('CDrawer', () {
    testWidgets('has a close button unless it must stay', (tester) async {
      await pumpPage(tester, const SizedBox());
      CDrawer.show<void>(
        page,
        dismissible: false,
        builder: (_) => const CDrawer(title: 'Must'),
      ).ignore();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close'), findsNothing);
      Navigator.of(page).pop();
      await tester.pumpAndSettle();
      CDrawer.show<void>(
        page,
        builder: (_) => const CDrawer(title: 'May'),
      ).ignore();
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('Close'), findsWidgets);
    });

    testWidgets('does not follow a finger when told not to', (tester) async {
      await pumpPage(tester, const SizedBox());
      CDrawer.show<void>(
        page,
        draggable: false,
        builder: (_) => const CDrawer(title: 'Menu'),
      ).ignore();
      await tester.pumpAndSettle();
      await tester.fling(find.text('Menu'), const Offset(-300, 0), 2000);
      await tester.pumpAndSettle();
      expect(find.text('Menu'), findsOneWidget);
    });
  });

  testWidgets('CSheet closes from its controller and stays in range', (
    tester,
  ) async {
    final controller = CSheetController();
    addTearDown(controller.dispose);
    await pumpPage(tester, const SizedBox());
    CSheet.show<void>(
      page,
      controller: controller,
      detents: const [.fit, .fraction(.9)],
      builder: (_) => const CSheet(title: 'Sheet', child: Text('Content')),
    ).ignore();
    await tester.pumpAndSettle();
    controller.animateTo(9);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    controller.close();
    await tester.pumpAndSettle();
    expect(find.text('Sheet'), findsNothing);
  });

  group('CPopover', () {
    for (final consume in [true, false]) {
      testWidgets('a tap outside ${consume ? 'only closes' : 'goes through'}', (
        tester,
      ) async {
        var taps = 0;
        final log = <String>[];
        await pumpPage(
          tester,
          Column(
            children: [
              CPopover(
                consumeOutsideTaps: consume,
                onOpen: () => log.add('open'),
                onClose: () => log.add('close'),
                content: (_) => const Text('Content'),
                builder: (_, popover) =>
                    CButton('Open', onPressed: popover.toggle),
              ),
              const SizedBox(height: 300),
              CButton('Other', onPressed: () => taps++),
            ],
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();
        expect(find.text('Content'), findsOneWidget);
        await tester.tap(find.text('Other'), warnIfMissed: false);
        await tester.pumpAndSettle();
        expect(find.text('Content'), findsNothing);
        expect(taps, consume ? 0 : 1);
        expect(log, ['open', 'close']);
      });
    }
  });

  group('CTooltip', () {
    testWidgets('shows a shortcut, and Escape hides it', (tester) async {
      await pumpPage(
        tester,
        const Center(
          child: CTooltip('Search', shortcut: 'Ctrl K', child: Text('Here')),
        ),
      );
      await hover(tester, find.text('Here'));
      expect(find.textContaining('Search'), findsOneWidget);
      expect(find.textContaining('Ctrl K'), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.textContaining('Search'), findsNothing);
    });

    testWidgets('can be off, and rich', (tester) async {
      Widget build({required bool enabled}) => Center(
        child: CTooltip.rich(
          const TextSpan(
            text: 'Very ',
            children: [TextSpan(text: 'rich')],
          ),
          enabled: enabled,
          child: const Text('Here'),
        ),
      );
      await pumpPage(tester, build(enabled: false));
      final mouse = await hover(tester, find.text('Here'));
      expect(find.text('Very rich'), findsNothing);
      await mouse.moveTo(Offset.zero);
      await pumpPage(tester, build(enabled: true));
      await mouse.moveTo(tester.getCenter(find.text('Here')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Very rich'), findsOneWidget);
    });
  });

  testWidgets('CHoverCard stays while the pointer moves into it', (
    tester,
  ) async {
    final log = <bool>[];
    await pumpPage(
      tester,
      Align(
        alignment: Alignment.topCenter,
        child: CHoverCard(
          gap: 20,
          onOpenChanged: log.add,
          content: (_) => const SizedBox(height: 80, child: Text('Preview')),
          child: const Text('Name'),
        ),
      ),
    );
    final mouse = await hover(tester, find.text('Name'));
    expect(find.text('Preview'), findsOneWidget);
    // Across the gap, slower than a frame but faster than the delay.
    await mouse.moveBy(const Offset(0, 20));
    await tester.pump(const Duration(milliseconds: 100));
    await mouse.moveTo(tester.getCenter(find.text('Preview')));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsOneWidget);
    await mouse.moveTo(const Offset(5, 700));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('Preview'), findsNothing);
    expect(log, [true, false]);
  });

  testWidgets('CMenu shows shortcuts and tells when it opens and closes', (
    tester,
  ) async {
    final log = <String>[];
    await pumpPage(
      tester,
      Align(
        alignment: Alignment.topLeft,
        child: CMenu(
          onOpen: () => log.add('open'),
          onClose: () => log.add('close'),
          items: [
            CMenuItem('Copy', shortcut: 'Ctrl C', onPressed: () {}),
            CMenuItem('Bold', selected: true, onPressed: () {}),
            const CSubmenu('More', [CSeparator()], enabled: false),
          ],
          builder: (_, menu) => CButton('Menu', onPressed: menu.toggle),
        ),
      ),
    );
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(find.text('Ctrl C'), findsOneWidget);
    await tester.tap(find.text('Copy'));
    await tester.pumpAndSettle();
    expect(log, ['open', 'close']);
  });

  group('CToast', () {
    testWidgets('dismissAll closes every one', (tester) async {
      await pumpPage(tester, const SizedBox());
      CToast.show(page, 'One');
      CToast.show(page, 'Two', align: .end, side: .bottom);
      await tester.pumpAndSettle();
      expect(find.text('Two'), findsOneWidget);
      CToast.dismissAll(page);
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(find.text('Two'), findsNothing);
    });

    testWidgets('sits at the end on a wide screen', (tester) async {
      await pumpPage(tester, const SizedBox(), size: const Size(1200, 800));
      CToast.show(page, 'Saved', align: .end);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Saved')).dx, greaterThan(800));
      CToast.dismissAll(page);
      await tester.pumpAndSettle();
    });
  });
}
