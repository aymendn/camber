import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  late CPopupController popup;
  setUp(() => popup = CPopupController());
  tearDown(() => popup.dispose());

  Widget box(Key key, {double width = 100, double height = 60}) =>
      SizedBox(key: key, width: width, height: height);
  const trigger = ValueKey('trigger');
  const panel = ValueKey('panel');

  Widget popover({
    Alignment at = Alignment.center,
    CPopupSide side = CPopupSide.bottom,
    CPopupAlign align = CPopupAlign.center,
    double height = 60,
  }) => Align(
    alignment: at,
    child: CPopover(
      controller: popup,
      side: side,
      align: align,
      style: const CPopoverStyle(padding: EdgeInsets.zero),
      content: (context) => box(panel, height: height),
      builder: (context, _) => box(trigger, width: 60, height: 40),
    ),
  );

  group('popover', () {
    testWidgets('opens on each side', (tester) async {
      for (final (side, offset) in [
        (CPopupSide.bottom, const Offset(0, 20 + 8 + 30)),
        (CPopupSide.top, const Offset(0, -20 - 8 - 30)),
        (CPopupSide.start, const Offset(-30 - 8 - 50, 0)),
        (CPopupSide.end, const Offset(30 + 8 + 50, 0)),
      ]) {
        await pumpPage(tester, popover(side: side));
        popup.open();
        await tester.pumpAndSettle();
        expect(
          tester.getCenter(find.byKey(panel)),
          tester.getCenter(find.byKey(trigger)) + offset,
          reason: '$side',
        );
        popup.close();
        await tester.pumpAndSettle();
        expect(find.byKey(panel), findsNothing);
      }
    });

    testWidgets('stays above the keyboard, even when it covers the trigger', (
      tester,
    ) async {
      await pumpPage(
        tester,
        Align(
          alignment: const Alignment(0, .6),
          child: CPopover(
            content: (_) => const SizedBox(width: 200, height: 170),
            builder: (context, popover) =>
                CButton(onPressed: popover.toggle, child: const Text('Open')),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      final panel = find.byWidgetPredicate(
        (widget) => widget is SizedBox && widget.height == 170,
      );
      expect(tester.getRect(panel).bottom, lessThan(800));

      tester.view.viewInsets = const FakeViewPadding(bottom: 340);
      await tester.pumpAndSettle();
      expect(tester.getRect(panel).bottom, lessThan(800 - 340));
      expect(tester.getSize(panel).height, 170);
    });

    testWidgets('flips and stays on screen', (tester) async {
      await pumpPage(tester, popover(at: Alignment.bottomRight));
      popup.open();
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.byKey(panel)),
        const Rect.fromLTWH(292, 692, 100, 60),
      );
    });

    testWidgets('mirrors in right to left', (tester) async {
      await pumpPage(
        tester,
        popover(side: CPopupSide.end),
        direction: TextDirection.rtl,
      );
      popup.open();
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.byKey(panel)).dx, 200 - 30 - 8 - 50);
    });

    testWidgets('goes below when there is no room beside', (tester) async {
      await pumpPage(
        tester,
        popover(side: CPopupSide.end),
        size: const Size(200, 400),
      );
      popup.open();
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.byKey(panel)).dy, 228);
    });

    testWidgets('scrolls content that is too tall', (tester) async {
      await pumpPage(tester, popover(height: 2000), size: const Size(400, 500));
      popup.open();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      final view = tester.getRect(find.byType(SingleChildScrollView));
      expect(view.bottom, 492);
      expect(view.top, 278);
    });

    testWidgets('follows its trigger when the page scrolls', (tester) async {
      final scroll = ScrollController();
      addTearDown(scroll.dispose);
      await pumpPage(
        tester,
        ListView(
          controller: scroll,
          children: [
            const SizedBox(height: 300),
            popover(at: Alignment.topLeft),
            const SizedBox(height: 2000),
          ],
        ),
      );
      popup.open();
      await tester.pumpAndSettle();
      scroll.jumpTo(100);
      await tester.pump();
      await tester.pump();
      expect(
        tester.getRect(find.byKey(panel)).top,
        tester.getRect(find.byKey(trigger)).bottom + 8,
      );
      scroll.jumpTo(1000);
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
    });

    testWidgets('closes from outside, without pressing what is there', (
      tester,
    ) async {
      var pressed = 0;
      await pumpPage(
        tester,
        Column(
          children: [
            CButton(onPressed: () => pressed++, child: const Text('Other')),
            Expanded(child: popover()),
          ],
        ),
      );
      popup.open();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(panel), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(popup.isOpen, isTrue);
      await tester.tap(find.text('Other'));
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
      expect(pressed, 0);
      await tester.tap(find.text('Other'));
      expect(pressed, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('closes with escape and back, and returns the focus', (
      tester,
    ) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpPage(
        tester,
        Center(
          child: CPopover(
            controller: popup,
            content: (context) => const CTextField(autofocus: true),
            builder: (context, popover) => CButton(
              focusNode: node,
              onPressed: popover.toggle,
              child: const Text('Open'),
            ),
          ),
        ),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(popup.isOpen, isTrue);
      expect(node.hasPrimaryFocus, isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
      expect(node.hasPrimaryFocus, isTrue);

      popup.open();
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
      expect(find.text('Open'), findsOneWidget);
    });

    testWidgets('uses and follows the theme around it', (tester) async {
      Widget app(Color color) => CTheme.override(
        (theme) =>
            theme.copyWith(colors: theme.colors.copyWith(overlay: color)),
        child: popover(),
      );
      Color fill() {
        final box = tester.widget<DecoratedBox>(
          find
              .ancestor(
                of: find.byKey(panel),
                matching: find.byType(DecoratedBox),
              )
              .first,
        );
        return (box.decoration as ShapeDecoration).color!;
      }

      await pumpPage(tester, app(red));
      popup.open();
      await tester.pumpAndSettle();
      expect(fill(), red);
      await pumpPage(tester, app(const Color(0xFF00FF00)));
      await tester.pumpAndSettle();
      expect(fill(), const Color(0xFF00FF00));
    });

    testWidgets('a nested one closes on its own', (tester) async {
      final inner = CPopupController();
      addTearDown(inner.dispose);
      await pumpPage(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: CPopover(
            controller: popup,
            content: (context) => CPopover(
              controller: inner,
              content: (context) => box(panel),
              builder: (context, popover) =>
                  CButton(onPressed: popover.toggle, child: const Text('More')),
            ),
            builder: (context, _) => box(trigger),
          ),
        ),
      );
      popup.open();
      await tester.pumpAndSettle();
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(inner.isOpen, isTrue);
      await tester.tap(find.byKey(panel), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect((popup.isOpen, inner.isOpen), (true, true));
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect((popup.isOpen, inner.isOpen), (true, false));
    });

    testWidgets('appears at once with reduced motion', (tester) async {
      await pumpPage(tester, popover(), still: true);
      popup.open();
      await tester.pump();
      expect(tester.getSize(find.byKey(panel)), const Size(100, 60));
      popup.close();
      await tester.pump();
      expect(find.byKey(panel), findsNothing);
    });
  });

  group('menu', () {
    late List<String> pressed;
    setUp(() => pressed = []);

    Widget menu() => Align(
      alignment: Alignment.topLeft,
      child: CMenu(
        controller: popup,
        items: [
          CMenuItem(
            onPressed: () => pressed.add('rename'),
            child: const Text('Rename'),
          ),
          const CMenuItem(onPressed: null, child: Text('Move')),
          const CMenuSeparator(),
          CSubmenu(
            items: [
              CMenuItem(
                onPressed: () => pressed.add('mail'),
                child: const Text('Mail'),
              ),
            ],
            child: const Text('Share'),
          ),
          CMenuSection(
            title: const Text('View'),
            children: [
              CMenuItem(
                selected: true,
                closeOnPress: false,
                onPressed: () => pressed.add('grid'),
                child: const Text('Grid'),
              ),
            ],
          ),
        ],
        builder: (context, menu) =>
            CButton(onPressed: menu.toggle, child: const Text('Options')),
      ),
    );

    testWidgets('runs an action and closes', (tester) async {
      await pumpPage(tester, menu());
      await tester.tap(find.text('Options'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Move'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(popup.isOpen, isTrue);
      await tester.tap(find.text('Grid'));
      await tester.pumpAndSettle();
      expect(popup.isOpen, isTrue);
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
      expect(pressed, ['grid', 'rename']);
    });

    testWidgets('works with the keyboard', (tester) async {
      await pumpPage(tester, menu());
      popup.open();
      await tester.pumpAndSettle();
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      // Rename, then past the disabled one to Share.
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.arrowRight);
      await press(LogicalKeyboardKey.arrowDown);
      await press(LogicalKeyboardKey.enter);
      expect(pressed, ['mail']);
      expect(popup.isOpen, isFalse);

      popup.open();
      await tester.pumpAndSettle();
      await press(LogicalKeyboardKey.end);
      await press(LogicalKeyboardKey.enter);
      expect(pressed, ['mail', 'grid']);
      await press(LogicalKeyboardKey.home);
      await press(LogicalKeyboardKey.enter);
      expect(pressed, ['mail', 'grid', 'rename']);
    });

    testWidgets('a folded submenu is out of reach', (tester) async {
      await pumpPage(tester, menu());
      popup.open();
      await tester.pumpAndSettle();
      expect(find.text('Mail').hitTestable(), findsNothing);
      final width = tester.getSize(find.byType(IntrinsicWidth)).width;
      await tester.tap(find.text('Share'));
      await tester.pumpAndSettle();
      expect(find.text('Mail').hitTestable(), findsOneWidget);
      expect(tester.getSize(find.byType(IntrinsicWidth)).width, width);
    });

    testWidgets('opens under the pointer', (tester) async {
      await pumpPage(
        tester,
        CMenu(
          controller: popup,
          items: [CMenuItem(onPressed: () {}, child: const Text('Copy'))],
          builder: (context, menu) => GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapUp: (details) =>
                menu.open(position: details.localPosition),
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.tapAt(const Offset(50, 200), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(find.byType(IntrinsicWidth)),
        const Offset(50, 202),
      );
      await tester.tapAt(const Offset(350, 700));
      await tester.pumpAndSettle();
      expect(popup.isOpen, isFalse);
    });

    testWidgets('has menu semantics', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(tester, menu());
      popup.open();
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.text('Rename')),
        isSemantics(label: 'Rename', isButton: true, hasTapAction: true),
      );
      expect(
        tester.getSemantics(find.text('Rename')).role,
        SemanticsRole.menuItem,
      );
      expect(
        tester.getSemantics(find.text('Grid')),
        isSemantics(label: 'Grid', hasCheckedState: true, isChecked: true),
      );
      expect(find.semantics.byLabel('Mail'), findsNothing);
      semantics.dispose();
    });
  });

  testWidgets('a tooltip shows on hover, long press and focus', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await pumpPage(
      tester,
      Center(
        child: CTooltip(
          message: 'Archive it',
          child: CButton.icon(
            focusNode: node,
            semanticLabel: 'Archive',
            onPressed: () {},
            icon: const SizedBox(),
          ),
        ),
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(tester.getCenter(find.byType(CButton)));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Archive it'), findsNothing);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(
      tester.getRect(find.text('Archive it')).bottom,
      lessThan(tester.getRect(find.byType(CButton)).top),
    );
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(find.text('Archive it'), findsNothing);
    await mouse.removePointer();

    await tester.longPress(find.byType(CButton));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Archive it'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(find.text('Archive it'), findsNothing);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
    node.requestFocus();
    await tester.pumpAndSettle();
    expect(find.text('Archive it'), findsOneWidget);
  });

  testWidgets('a tooltip and its button are one to screen readers', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    Widget tooltip({required bool exclude}) => Center(
      child: CTooltip(
        message: 'Kept for 30 days',
        excludeFromSemantics: exclude,
        child: CButton(onPressed: () {}, child: const Text('Retention')),
      ),
    );
    await pumpPage(tester, tooltip(exclude: false));
    expect(
      tester.getSemantics(find.text('Retention')),
      isSemantics(
        label: 'Retention',
        tooltip: 'Kept for 30 days',
        isButton: true,
        hasTapAction: true,
      ),
    );
    await pumpPage(tester, tooltip(exclude: true));
    expect(
      tester.getSemantics(find.text('Retention')),
      isSemantics(label: 'Retention', tooltip: '', isButton: true),
    );
    semantics.dispose();
  });

  group('select', () {
    const fruits = [
      CSelectOption(value: 1, label: 'Apple'),
      CSelectOption(value: 2, label: 'Banana', description: 'Ripe'),
      CSelectOption(value: 3, label: 'Cherry', enabled: false),
      CSelectOption(value: 4, label: 'Blueberry'),
    ];
    int? value;
    setUp(() => value = null);

    Widget select({
      List<CSelectOption<int>> options = fruits,
      bool searchable = false,
      CSelectPresentation presentation = CSelectPresentation.adaptive,
      FocusNode? focusNode,
    }) => StatefulBuilder(
      builder: (context, setState) => Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: CSelect<int>(
            label: 'Fruit',
            placeholder: 'Choose one',
            value: value,
            onChanged: (next) => setState(() => value = next),
            options: options,
            searchable: searchable,
            presentation: presentation,
            focusNode: focusNode,
          ),
        ),
      ),
    );

    testWidgets('uses a menu on large screens', (tester) async {
      await pumpPage(tester, select(), size: const Size(800, 800));
      await tester.tap(find.text('Choose one'));
      await tester.pumpAndSettle();
      expect(find.byType(CSheet), findsNothing);
      expect(tester.getSize(find.byType(IntrinsicWidth)).width, 760);
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(value, 2);
      expect(find.text('Banana'), findsOneWidget);
      expect(find.text('Apple'), findsNothing);
    });

    testWidgets('uses a sheet on phones', (tester) async {
      await pumpPage(tester, select());
      await tester.tap(find.text('Choose one'));
      await tester.pumpAndSettle();
      expect(find.byType(CSheet), findsOneWidget);
      await tester.tap(find.text('Cherry'), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(find.byType(CSheet), findsOneWidget);
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(value, 1);
      expect(find.byType(CSheet), findsNothing);
    });

    testWidgets('jumps to what is typed', (tester) async {
      final node = FocusNode();
      addTearDown(node.dispose);
      await pumpPage(
        tester,
        select(focusNode: node),
        size: const Size(800, 800),
      );
      node.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.keyB, character: 'b');
      await tester.sendKeyEvent(LogicalKeyboardKey.keyL, character: 'l');
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(value, 4);
      expect(node.hasPrimaryFocus, isTrue);
    });

    for (final presentation in [
      CSelectPresentation.menu,
      CSelectPresentation.sheet,
    ]) {
      testWidgets('starts at the chosen option in a ${presentation.name}', (
        tester,
      ) async {
        value = 80;
        await pumpPage(
          tester,
          select(
            presentation: presentation,
            options: [
              for (var i = 0; i < 100; i++)
                CSelectOption(value: i, label: 'Item $i'),
            ],
          ),
        );
        await tester.tap(find.text('Item 80'));
        await tester.pumpAndSettle();
        expect(find.text('Item 80').hitTestable(), findsWidgets);
        expect(find.text('Item 79').hitTestable(), findsOneWidget);
        expect(find.text('Item 1').hitTestable(), findsNothing);
      });

      testWidgets('searches in a ${presentation.name}', (tester) async {
        await pumpPage(
          tester,
          select(presentation: presentation, searchable: true),
        );
        await tester.tap(find.text('Choose one'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(EditableText), 'BERRY');
        await tester.pumpAndSettle();
        expect(find.text('Blueberry'), findsOneWidget);
        expect(find.text('Apple'), findsNothing);
        await tester.enterText(find.byType(EditableText), 'xyz');
        await tester.pumpAndSettle();
        expect(find.text('No results'), findsOneWidget);
        await tester.enterText(find.byType(EditableText), 'ban');
        await tester.testTextInput.receiveAction(TextInputAction.search);
        await tester.pumpAndSettle();
        expect(value, 2);
        expect(find.byType(EditableText), findsNothing);
      });
    }

    testWidgets('tells screen readers its label and value', (tester) async {
      final semantics = tester.ensureSemantics();
      value = 1;
      await pumpPage(tester, select());
      expect(
        tester.getSemantics(find.byType(MergeSemantics).first),
        isSemantics(
          label: 'Fruit',
          value: 'Apple',
          isButton: true,
          hasExpandedState: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });
  });
}
