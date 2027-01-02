import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const icon = SizedBox.square(dimension: 20);

Finder key(String name) => find.byKey(ValueKey(name));

void main() {
  group('CTable', () {
    final names = ['Bo', 'Ana', 'Cy'];
    Widget table({bool loading = false, CTableStyle? style}) => CTable<String>(
      rows: loading ? const [] : names,
      loading: loading,
      style: style,
      columns: [
        CColumn('Name', sortBy: (row) => row, cell: Text.new),
        CColumn(
          'Size',
          cell: (row) => Text('${row.length}'),
          headerBuilder: (_) => const Text('Letters'),
        ),
      ],
    );

    List<String> order(WidgetTester tester) => [...names]
      ..sort(
        (a, b) => tester
            .getTopLeft(find.text(a))
            .dy
            .compareTo(tester.getTopLeft(find.text(b)).dy),
      );

    testWidgets('sorts up, down and not at all', (tester) async {
      await pumpPage(tester, table());
      expect(find.text('Letters'), findsOneWidget);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(order(tester), ['Ana', 'Bo', 'Cy']);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(order(tester), ['Cy', 'Bo', 'Ana']);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(order(tester), names);
    });

    testWidgets('leaves the order to whoever sets onSort', (tester) async {
      final log = <CSort?>[];
      await pumpPage(
        tester,
        Held<CSort?>(
          null,
          (sort, set) => CTable<String>(
            rows: names,
            sort: sort,
            onSort: (next) {
              log.add(next);
              set(next);
            },
            columns: [CColumn('Name', sortBy: (row) => row, cell: Text.new)],
          ),
        ),
      );
      for (var i = 0; i < 3; i++) {
        await tester.tap(find.text('Name'));
        await tester.pumpAndSettle();
      }
      expect(order(tester), names);
      expect(log, [const CSort(0), const CSort(0, descending: true), null]);
    });

    testWidgets('sorts once, however many rows there are', (tester) async {
      var reads = 0;
      final rows = [for (var i = 0; i < 200; i++) i];
      await pumpPage(
        tester,
        SingleChildScrollView(
          child: CTable<int>(
            rows: rows,
            sort: const CSort(0),
            columns: [
              CColumn(
                'N',
                sortBy: (row) {
                  reads++;
                  return -row;
                },
                cell: (row) => Text('$row'),
              ),
            ],
          ),
        ),
      );
      // Sorting for every row would read a few hundred thousand times.
      expect(reads, lessThan(6000));
    });

    testWidgets('shows skeletons while loading', (tester) async {
      await pumpPage(tester, table(loading: true));
      expect(find.byType(CSkeleton), findsWidgets);
      expect(find.text('Name'), findsOneWidget);
    });

    testWidgets('the header follows its color', (tester) async {
      await pumpPage(
        tester,
        table(
          style: const .new(header: .new(foreground: .from(red))),
        ),
      );
      final text = tester.renderObject<RenderParagraph>(find.text('Name'));
      expect(text.text.style!.color, red);
    });
  });

  group('CTree', () {
    const nodes = [
      CTreeNode(
        'src',
        value: 'src',
        children: [CTreeNode('main', value: 'main')],
      ),
      CTreeNode('docs', value: 'docs', lazy: true),
    ];

    testWidgets('a controller opens and closes', (tester) async {
      final controller = CTreeController<String>();
      final log = <Set<String>>[];
      await pumpPage(
        tester,
        CTree(nodes: nodes, controller: controller, onExpandedChanged: log.add),
      );
      controller.expandAll();
      await tester.pumpAndSettle();
      expect(find.text('main').hitTestable(), findsOneWidget);
      expect(controller.expanded, {'src'});
      controller.collapseAll();
      await tester.pumpAndSettle();
      expect(find.text('main').hitTestable(), findsNothing);
      expect(log, [
        {'src'},
        <String>{},
      ]);
    });

    testWidgets('the owner of expanded has the last word', (tester) async {
      Set<String>? asked;
      await pumpPage(
        tester,
        CTree(
          nodes: nodes,
          expanded: const <String>{},
          onExpandedChanged: (value) => asked = value,
        ),
      );
      await tester.tap(find.text('src'));
      await tester.pumpAndSettle();
      expect(asked, {'src'});
      expect(find.text('main').hitTestable(), findsNothing);
    });

    testWidgets('loads what is open from the start', (tester) async {
      final loaded = <String>[];
      await pumpPage(
        tester,
        CTree(
          nodes: nodes,
          initiallyOpen: const {'docs'},
          onExpand: (value) async {
            loaded.add(value);
            return const [CTreeNode('guide', value: 'guide')];
          },
        ),
      );
      await tester.pumpAndSettle();
      expect(loaded, ['docs']);
      expect(find.text('guide'), findsOneWidget);
    });
  });

  group('CAccordion', () {
    const items = [
      CAccordionItem('One', child: Text('First')),
      CAccordionItem('Two', child: Text('Second')),
    ];

    testWidgets('can be controlled, and keep one open', (tester) async {
      await pumpPage(
        tester,
        Held<Set<int>>(
          const {0},
          (open, set) => CAccordion(
            items: items,
            open: open,
            onChanged: set,
            collapsible: false,
          ),
        ),
      );
      await tester.tap(find.text('One'));
      await tester.pumpAndSettle();
      expect(find.text('First').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      expect(find.text('First').hitTestable(), findsNothing);
      expect(find.text('Second').hitTestable(), findsOneWidget);
    });

    testWidgets('a status wraps below a title that needs the room', (
      tester,
    ) async {
      const page = CAccordion(
        items: [
          CAccordionItem(
            'Search documents',
            trailing: Text('Running'),
            child: Text('Details'),
          ),
        ],
      );
      double gap() =>
          tester.getCenter(find.text('Running')).dy -
          tester.getCenter(find.text('Search documents')).dy;
      await pumpPage(tester, page, size: const Size(600, 800));
      expect(gap(), 0);
      await pumpPage(tester, page, size: const Size(320, 800));
      expect(gap(), greaterThan(10));
      expect(tester.takeException(), isNull);
    });

    testWidgets('survives losing items', (tester) async {
      await pumpPage(
        tester,
        const CAccordion(items: items, initiallyOpen: {1}),
      );
      await pumpPage(tester, CAccordion(items: items.sublist(0, 1)));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });

  group('CCarousel', () {
    testWidgets('dots, controller and builder', (tester) async {
      final controller = CCarouselController();
      addTearDown(controller.dispose);
      await pumpPage(
        tester,
        CCarousel.builder(
          itemCount: 3,
          itemBuilder: (_, index) => Text('Slide $index'),
          height: 200,
          controller: controller,
          initialIndex: 9,
        ),
      );
      expect(controller.index, 2);
      controller.goTo(0);
      await tester.pumpAndSettle();
      expect(find.text('Slide 0').hitTestable(), findsOneWidget);
      controller.next();
      await tester.pumpAndSettle();
      expect(controller.index, 1);
    });

    testWidgets('arrows can stay', (tester) async {
      await pumpPage(
        tester,
        const CCarousel(arrows: .always, children: [Text('A'), Text('B')]),
      );
      await tester.pumpAndSettle();
      await tester.tap(
        find.byWidgetPredicate(
          (it) => it is CPressable && it.semanticLabel == 'Next',
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('B').hitTestable(), findsOneWidget);
    });
  });

  group('Smaller things', () {
    testWidgets('CImage keeps its ratio inside of its width', (tester) async {
      await pumpPage(
        tester,
        const Center(child: CImage(null, width: 200, aspectRatio: 2)),
      );
      expect(tester.getSize(find.byType(CImage)), const Size(200, 100));
    });

    testWidgets('CAlert shows actions and can be dismissed', (tester) async {
      var gone = 0;
      var retries = 0;
      await pumpPage(
        tester,
        Center(
          child: CAlert(
            'Offline',
            onDismissed: () => gone++,
            liveRegion: true,
            actions: [CButton('Retry', onPressed: () => retries++)],
          ),
        ),
      );
      await tester.tap(find.text('Retry'));
      await tester.tap(find.bySemanticsLabel('Dismiss'));
      expect((retries, gone), (1, 1));
    });

    testWidgets('CCard can be selected, disabled and have media', (
      tester,
    ) async {
      var taps = 0;
      Widget card({required bool enabled}) => Center(
        child: CCard(
          title: 'Plan',
          media: const SizedBox(key: ValueKey('media'), height: 80),
          selected: true,
          enabled: enabled,
          semanticLabel: 'The plan',
          onPressed: () => taps++,
        ),
      );
      await pumpPage(tester, card(enabled: true));
      expect(
        tester.getSize(key('media')).width,
        closeTo(tester.getSize(find.byType(CCard)).width, 2),
      );
      await tester.tap(find.text('Plan'));
      await pumpPage(tester, card(enabled: false));
      await tester.tap(find.text('Plan'), warnIfMissed: false);
      expect(taps, 1);
      expect(find.bySemanticsLabel(RegExp('The plan')), findsOneWidget);
    });

    testWidgets('CAvatar is round, has a fallback and can be pressed', (
      tester,
    ) async {
      var taps = 0;
      await pumpPage(
        tester,
        Center(
          child: CAvatar(
            '',
            fallback: const Text('?'),
            onPressed: () => taps++,
          ),
        ),
        theme: const CThemeData(radius: 4),
      );
      expect(find.text('?'), findsOneWidget);
      await tester.tap(find.byType(CAvatar));
      expect(taps, 1);
    });

    testWidgets('CBadge hides zero unless asked, and stands alone', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const Center(child: CBadge(count: 0, child: icon)),
      );
      await tester.pumpAndSettle();
      expect(find.text('0'), findsNothing);
      await pumpPage(
        tester,
        const Center(child: CBadge(count: 0, showZero: true)),
      );
      await tester.pumpAndSettle();
      expect(find.text('0'), findsOneWidget);
    });

    testWidgets('CBadge stays at the corner of something wide', (tester) async {
      await pumpPage(
        tester,
        const Center(
          child: CBadge(
            count: 5,
            child: SizedBox(key: ValueKey('wide'), width: 300, height: 40),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.getCenter(find.text('5')).dx,
        closeTo(tester.getTopRight(key('wide')).dx, 12),
      );
    });

    testWidgets('CChip can be disabled and labeled', (tester) async {
      var taps = 0;
      await pumpPage(
        tester,
        Center(
          child: CChip(
            'New',
            enabled: false,
            semanticLabel: 'Only new ones',
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byType(CChip), warnIfMissed: false);
      expect(taps, 0);
      expect(find.bySemanticsLabel('Only new ones'), findsOneWidget);
    });

    testWidgets('CButton takes a long press and a label on hover', (
      tester,
    ) async {
      var holds = 0;
      await pumpPage(
        tester,
        Center(
          child: CButton(
            'Send',
            hoverLabel: 'Send now',
            onPressed: () {},
            onLongPress: () => holds++,
          ),
        ),
      );
      await tester.longPress(find.text('Send'));
      await tester.pumpAndSettle();
      expect(holds, 1);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(mouse.removePointer);
      await mouse.addPointer(location: Offset.zero);
      await mouse.moveTo(tester.getCenter(find.text('Send')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(find.text('Send now'), findsOneWidget);
    });

    testWidgets('CButton.icon stays square with padding in the theme', (
      tester,
    ) async {
      await pumpPage(
        tester,
        Center(
          child: CButton.icon(icon, label: 'Add', onPressed: () {}),
        ),
        theme: const CThemeData(
          styles: [CButtonStyle(padding: .symmetric(horizontal: 40))],
        ),
      );
      final size = tester.getSize(find.byType(CButton));
      expect(size.width, size.height);
    });

    testWidgets('CSeparator takes a long label', (tester) async {
      await pumpPage(tester, Center(child: CSeparator(label: 'or ' * 80)));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('CImageViewer stays in range with fewer images', (tester) async {
    final images = [for (var i = 0; i < 3; i++) MemoryImage(Uint8List(i))];
    Widget viewer(int count) =>
        CImageViewer(images: images.sublist(0, count), initialIndex: 2);
    await pumpPage(tester, viewer(3));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('3 / 3'), findsOneWidget);
    await pumpPage(tester, viewer(2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('2 / 2'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
