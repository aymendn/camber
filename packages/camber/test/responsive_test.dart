import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const List<CDestination<int>> destinations = [
  CDestination('Inbox', value: 1, icon: Text('A')),
  CDestination('Sent', value: 2, icon: Text('B')),
];

void main() {
  testWidgets(
    'navigation changes at both boundaries without replacing the page',
    (tester) async {
      await pumpPage(
        tester,
        CScaffold.adaptive(
          value: 1,
          onChanged: (_) {},
          destinations: destinations,
          body: ListView(
            children: const [CTextField(), SizedBox(height: 1600)],
          ),
        ),
      );
      expect(find.byType(CNavigationBar<int>), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'Draft');
      await tester.pumpAndSettle();
      final field = tester.state<EditableTextState>(find.byType(EditableText));
      final scroll = Scrollable.of(
        tester.element(find.byType(CTextField)),
      ).position..jumpTo(20);
      for (final width in [599, 600, 1023, 1024, 400]) {
        tester.view.physicalSize = Size(width.toDouble(), 800);
        await tester.pumpAndSettle();
        if (width < 600) {
          expect(find.byType(CNavigationBar<int>), findsOneWidget);
        } else {
          expect(
            tester.widget<CSidebar<int>>(find.byType(CSidebar<int>)).collapsed,
            width < 1024,
          );
        }
        expect(tester.state(find.byType(EditableText)), same(field));
        expect(field.widget.focusNode.hasFocus, isTrue);
        expect(field.widget.controller.text, 'Draft');
        expect(scroll.pixels, 20);
      }
    },
  );
  testWidgets('drawer selects a destination and closes', (tester) async {
    var selected = 1;
    await pumpPage(
      tester,
      CScaffold.adaptive(
        value: selected,
        onChanged: (v) => selected = v,
        destinations: destinations,
        navigation: const CResponsive(sm: CNavigation.drawer),
        body: const SizedBox(),
      ),
    );
    await tester.tap(find.byType(CButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sent'));
    await tester.pumpAndSettle();
    expect(selected, 2);
    expect(find.byType(CSidebar<int>), findsNothing);
  });
  testWidgets(
    'responsive values use local width and inherit smaller overrides',
    (tester) async {
      await pumpPage(
        tester,
        Center(
          child: SizedBox(
            width: 300,
            child: CLayoutBuilder(
              builder: (context, layout) {
                expect(layout.isMedium, isTrue);
                expect(layout.width, 300);
                return Text(
                  context.responsive(sm: 'small', md: 'medium', lg: 'large'),
                );
              },
            ),
          ),
        ),
        theme: const CThemeData(breakpoints: CBreakpoints(md: 300, lg: 400)),
      );
      expect(find.text('medium'), findsOneWidget);
      expect(const CResponsive(sm: 1, md: 2).of(page), 2);
    },
  );
  testWidgets('grids use their own width and account for gaps', (tester) async {
    const cells = [
      SizedBox(height: 20, key: ValueKey(1)),
      SizedBox(height: 30),
      SizedBox(height: 10, key: ValueKey(3)),
    ];
    for (final grid in [
      const CGrid(columns: CResponsive(sm: 2, md: 3), gap: 10, children: cells),
      const CGrid.auto(minItemWidth: 140, gap: 10, children: cells),
    ]) {
      await pumpPage(
        tester,
        Center(child: SizedBox(width: 290, child: grid)),
        size: const Size(900, 600),
      );
      final first = find.byKey(const ValueKey(1));
      expect(tester.getSize(first).width, 140);
      expect(
        tester.getTopLeft(find.byKey(const ValueKey(3))).dy -
            tester.getTopLeft(first).dy,
        40,
      );
    }
  });
}
