import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  const icon = SizedBox.square(dimension: 20);
  const destinations = [
    CDestination('Home', value: 0, icon: icon),
    CDestination('Search', value: 1, icon: icon),
    CDestination('Saved', value: 2, icon: icon, badge: 2),
  ];

  testWidgets('floating navigation bar renders as an inset pill and switches', (
    tester,
  ) async {
    var selected = 0;
    await pumpPage(
      tester,
      StatefulBuilder(
        builder: (context, setState) => CScaffold(
          bottomBar: CNavigationBar<int>(
            value: selected,
            variant: .floating,
            destinations: destinations,
            onChanged: (value) => setState(() => selected = value),
          ),
          children: const [Text('Body')],
        ),
      ),
    );
    final bar = find.byType(CNavigationBar<int>);
    final pill = find
        .descendant(of: bar, matching: find.byType(CSurface))
        .first;
    final barRect = tester.getRect(bar);
    final pillRect = tester.getRect(pill);
    expect(pillRect.left, greaterThan(barRect.left));
    expect(pillRect.right, lessThan(barRect.right));
    expect(pillRect.bottom, lessThan(barRect.bottom));

    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    expect(selected, 2);
  });

  testWidgets('floating navigation bar still becomes a rail on wide screens', (
    tester,
  ) async {
    await pumpPage(
      tester,
      CScaffold(
        bottomBar: CNavigationBar<int>(
          value: 0,
          variant: .floating,
          destinations: destinations,
          onChanged: (_) {},
        ),
        children: const [Text('Wide body')],
      ),
      size: const Size(960, 720),
    );
    final barRect = tester.getRect(find.byType(CNavigationBar<int>));
    expect(barRect.height, greaterThan(barRect.width));
    expect(barRect.left, 0);
  });

  testWidgets('alert variants paint surface, soft, and outline styles', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const Column(
        spacing: 12,
        children: [
          CAlert('Surface', color: .warning),
          CAlert('Soft', variant: .soft, color: .warning),
          CAlert('Outline', variant: .outline, color: .danger),
        ],
      ),
    );
    final colors = CTheme.of(page).colors;

    ShapeDecoration decorationOf(String title) {
      final alert = find.ancestor(
        of: find.text(title),
        matching: find.byType(CAlert),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: alert, matching: find.byType(DecoratedBox)).first,
      );
      return box.decoration as ShapeDecoration;
    }

    final surface = decorationOf('Surface');
    expect(surface.color, colors.surface);
    expect(surface.shadows, isNotEmpty);

    final soft = decorationOf('Soft');
    expect(soft.color, colors.tone(CColor.warning).soft);
    expect(soft.shadows, isEmpty);

    final outline = decorationOf('Outline');
    expect(outline.color, const Color(0x00000000));
    expect((outline.shape as CShape).side.style, BorderStyle.solid);
    expect(outline.shadows, isEmpty);
  });

  testWidgets('alert style variants override per variant cleanly', (
    tester,
  ) async {
    await pumpPage(
      tester,
      const CTheme(
        data: CThemeData(
          styles: [
            CAlertStyle(
              variants: {
                CAlertVariant.soft: CAlertStyle(background: .from(red)),
              },
            ),
          ],
        ),
        child: Column(
          spacing: 8,
          children: [
            CAlert('Default'),
            CAlert('Tinted', variant: .soft),
          ],
        ),
      ),
    );
    ShapeDecoration decorationOf(String title) {
      final alert = find.ancestor(
        of: find.text(title),
        matching: find.byType(CAlert),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: alert, matching: find.byType(DecoratedBox)).first,
      );
      return box.decoration as ShapeDecoration;
    }

    expect(decorationOf('Default').color, isNot(red));
    expect(decorationOf('Tinted').color, red);
  });

  testWidgets('pressable highlight and ripple feedback paint and settle', (
    tester,
  ) async {
    var count = 0;
    await pumpPage(
      tester,
      Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            CPressable.child(
              onPressed: () => count++,
              radius: .lg,
              child: const SizedBox(
                width: 120,
                height: 44,
                child: Center(child: Text('Highlight')),
              ),
            ),
            CPressable.child(
              onPressed: () => count++,
              feedback: .ripple,
              radius: .full,
              child: const SizedBox(
                width: 120,
                height: 44,
                child: Center(child: Text('Ripple')),
              ),
            ),
          ],
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Highlight')),
    );
    await tester.pump(const Duration(milliseconds: 60));
    await gesture.up();
    await tester.pumpAndSettle();
    expect(count, 1);

    await tester.tap(find.text('Ripple'));
    await tester.pump(const Duration(milliseconds: 80));
    await tester.pumpAndSettle();
    expect(count, 2);

    // Keyboard activation triggers ripple from center cleanly.
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(count, 3);
  });

  testWidgets('pressable ripple respects reduced motion', (tester) async {
    var pressed = false;
    await pumpPage(
      tester,
      Center(
        child: CPressable.child(
          onPressed: () => pressed = true,
          feedback: .ripple,
          child: const SizedBox(
            width: 100,
            height: 40,
            child: Center(child: Text('Still')),
          ),
        ),
      ),
      still: true,
    );
    await tester.tap(find.text('Still'));
    await tester.pump();
    expect(pressed, isTrue);
    expect(tester.takeException(), isNull);
  });
}
