import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// A value that a component can change.
class Holder<T> extends StatefulWidget {
  const new(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Holder<T>> createState() => _HolderState<T>();
}

class _HolderState<T> extends State<Holder<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

void main() {
  group('CContextMenu', () {
    testWidgets('opens at the pointer and runs an action', (tester) async {
      var copied = 0;
      await pumpPage(
        tester,
        Align(
          alignment: Alignment.topLeft,
          child: CContextMenu(
            items: [CMenuItem('Copy', onPressed: () => copied++)],
            child: const SizedBox(width: 300, height: 300, child: Text('Tile')),
          ),
        ),
      );
      await tester.tapAt(const Offset(100, 200), buttons: kSecondaryButton);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(find.text('Copy')).dy, greaterThan(200));
      await tester.tap(find.text('Copy'));
      await tester.pumpAndSettle();
      expect(copied, 1);
      expect(find.text('Copy'), findsNothing);

      await tester.longPressAt(const Offset(50, 50));
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    });

    testWidgets('opens with Shift+F10 for what has the focus', (tester) async {
      await pumpPage(
        tester,
        Center(
          child: CContextMenu(
            items: [CMenuItem('Copy', onPressed: () {})],
            child: CButton('File', autofocus: true, onPressed: () {}),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.f10);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pumpAndSettle();
      expect(find.text('Copy'), findsOneWidget);
    });
  });

  group('CTabView', () {
    Widget view({ValueChanged<String>? log}) => Holder<String>(
      'a',
      (value, set) => Column(
        children: [
          CTabs(
            value: value,
            onChanged: set,
            tabs: const [
              CTab('A', value: 'a'),
              CTab('B', value: 'b'),
              CTab('C', value: 'c'),
            ],
          ),
          Expanded(
            child: CTabView(
              value: value,
              onChanged: (next) {
                log?.call(next);
                set(next);
              },
              children: const {
                'a': Center(child: Text('View A')),
                'b': Center(child: Text('View B')),
                'c': Center(child: Text('View C')),
              },
            ),
          ),
        ],
      ),
    );

    testWidgets('swiping reports the next tab once', (tester) async {
      final log = <String>[];
      await pumpPage(tester, view(log: log.add));
      await tester.fling(find.text('View A'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(log, ['b']);
      expect(find.text('View B'), findsOneWidget);
    });

    testWidgets('jumps over tabs without showing them', (tester) async {
      await pumpPage(tester, view());
      await tester.tap(find.text('C'));
      await tester.pump();
      for (var i = 0; i < 12; i++) {
        await tester.pump(const Duration(milliseconds: 40));
        expect(find.text('View B').hitTestable(), findsNothing);
      }
      await tester.pumpAndSettle();
      expect(find.text('View C').hitTestable(), findsOneWidget);
      await tester.tap(find.text('A'));
      await tester.pumpAndSettle();
      expect(find.text('View A').hitTestable(), findsOneWidget);
    });

    testWidgets('goes back when the value stays the same', (tester) async {
      await pumpPage(
        tester,
        CTabView(
          value: 1,
          onChanged: (_) {},
          children: const {1: Text('One'), 2: Text('Two')},
        ),
      );
      await tester.fling(find.text('One'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(find.text('One').hitTestable(), findsOneWidget);
    });
  });

  testWidgets('CToggleGroup turns options on and off', (tester) async {
    var value = {'b'};
    await pumpPage(
      tester,
      Center(
        child: Holder<Set<String>>(
          value,
          (now, set) => CToggleGroup(
            value: now,
            onChanged: (next) => set(value = next),
            options: const [
              COption('Bold', value: 'b'),
              COption('Italic', value: 'i'),
              COption('Strike', value: 's', enabled: false),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Italic'));
    await tester.pumpAndSettle();
    expect(value, {'b', 'i'});
    await tester.tap(find.text('Bold'));
    await tester.tap(find.text('Strike'));
    await tester.pumpAndSettle();
    expect(value, {'i'});
    expect(
      tester.getSemantics(find.text('Italic')),
      matchesSemantics(
        label: 'Italic',
        isButton: true,
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
        hasFocusAction: true,
        isFocusable: true,
        hasEnabledState: true,
        isEnabled: true,
      ),
    );
  });

  testWidgets('a compact CToggleGroup keeps its labels for screen readers', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Center(
        child: CToggleGroup(
          compact: true,
          value: const <String>{},
          onChanged: (_) {},
          options: const [
            COption('Bold', value: 'b', leading: SizedBox.square(dimension: 9)),
          ],
        ),
      ),
    );
    expect(find.text('Bold'), findsNothing);
    expect(find.bySemanticsLabel('Bold'), findsOneWidget);
  });

  group('CBreadcrumb', () {
    testWidgets('hides the middle in a menu', (tester) async {
      final log = <String>[];
      await pumpPage(
        tester,
        Center(
          child: CBreadcrumb(
            maxVisible: 3,
            items: [
              for (final name in ['One', 'Two', 'Three', 'Four'])
                CCrumb(name, onPressed: () => log.add(name)),
              const CCrumb('Five'),
            ],
          ),
        ),
      );
      expect(find.text('One'), findsOneWidget);
      expect(find.text('Two'), findsNothing);
      expect(find.text('Four'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('More'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Two'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Four'));
      expect(log, ['Two', 'Four']);
    });

    testWidgets('works with one step and with none', (tester) async {
      for (final items in [
        const <CCrumb>[],
        const [CCrumb('Home')],
      ]) {
        await pumpPage(tester, Center(child: CBreadcrumb(items: items)));
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('CPagination', () {
    testWidgets('keeps its width and goes to pages', (tester) async {
      var page = 1;
      await pumpPage(
        tester,
        size: const Size(800, 600),
        Center(
          child: Holder<int>(
            1,
            (value, set) => CPagination(
              page: value,
              pageCount: 20,
              onChanged: (next) => set(page = next),
            ),
          ),
        ),
      );
      final width = tester.getSize(find.byType(Row).first).width;
      for (final next in ['5', '6']) {
        await tester.tap(find.text(next));
        await tester.pumpAndSettle();
        expect(page, int.parse(next));
        expect(tester.getSize(find.byType(Row).first).width, width);
      }
      await tester.tap(find.bySemanticsLabel('Next'));
      await tester.pumpAndSettle();
      expect(page, 7);
      await tester.tap(find.text('20'));
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Next'));
      expect(page, 20);
    });

    testWidgets('fits where there is little room', (tester) async {
      for (final width in [360.0, 240.0, 120.0]) {
        await pumpPage(
          tester,
          size: Size(width, 400),
          Center(child: CPagination(page: 9, pageCount: 20, onChanged: (_) {})),
        );
        expect(tester.takeException(), isNull, reason: '$width');
      }
      expect(find.text('9 / 20'), findsOneWidget);
    });
  });

  group('CStepper', () {
    testWidgets('goes back to steps that are done', (tester) async {
      int? pressed;
      for (final axis in Axis.values) {
        pressed = null;
        await pumpPage(
          tester,
          Center(
            child: CStepper(
              axis: axis,
              step: 1,
              onChanged: (value) => pressed = value,
              steps: const [
                CStep('Address', child: Text('Street')),
                CStep('Payment', description: 'Card', child: Text('Number')),
                CStep('Review', child: Text('Total')),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Review'));
        expect(pressed, isNull);
        await tester.tap(find.text('Address'));
        expect(pressed, 0);
        expect(tester.takeException(), isNull);
        await tester.pumpAndSettle();
      }
      expect(find.text('Number').hitTestable(), findsOneWidget);
      expect(find.text('Street').hitTestable(), findsNothing);
    });
  });

  testWidgets('CEmpty shows a way out', (tester) async {
    var pressed = false;
    await pumpPage(
      tester,
      CEmpty(
        'No orders',
        description: 'They show up here.',
        icon: const SizedBox.square(dimension: 20),
        actions: [CButton('Share', onPressed: () => pressed = true)],
      ),
    );
    await tester.tap(find.text('Share'));
    await tester.pumpAndSettle();
    expect(pressed, isTrue);
  });

  group('CDrawer', () {
    Future<void> open(WidgetTester tester, {CSide side = CSide.start}) async {
      unawaited(
        CDrawer.show<void>(
          page,
          side: side,
          builder: (context) =>
              const CDrawer(title: 'Filters', child: Text('Content')),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('comes from a side and is dragged back', (tester) async {
      for (final direction in TextDirection.values) {
        for (final side in [CSide.start, CSide.end]) {
          await pumpPage(tester, const SizedBox.expand(), direction: direction);
          await open(tester, side: side);
          final left = (side == CSide.start) == (direction == .ltr);
          final box = tester.getRect(find.byType(CDrawer));
          expect(left ? box.left : box.right, left ? 0 : 400);
          await tester.fling(
            find.text('Content'),
            Offset(left ? -200 : 200, 0),
            1200,
          );
          await tester.pumpAndSettle();
          expect(find.text('Filters'), findsNothing);
        }
      }
    });

    testWidgets('closes with its button and outside', (tester) async {
      await pumpPage(tester, const SizedBox.expand());
      await open(tester);
      await tester.tap(find.bySemanticsLabel('Close'));
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsNothing);
      await open(tester);
      await tester.tapAt(const Offset(390, 400));
      await tester.pumpAndSettle();
      expect(find.text('Filters'), findsNothing);
    });
  });

  testWidgets('CSidebar opens pages, also with only icons', (tester) async {
    var value = 'home';
    late ValueChanged<bool> collapse;
    await pumpPage(
      tester,
      size: const Size(1000, 700),
      Holder<bool>(false, (collapsed, set) {
        collapse = set;
        return Holder<String>(
          value,
          (now, set) => Row(
            children: [
              CSidebar(
                value: now,
                collapsed: collapsed,
                onChanged: (next) => set(value = next),
                header: const Text('Logo'),
                footer: const Text('User'),
                groups: const [
                  CSidebarGroup([
                    CDestination('Home', value: 'home', icon: Text('h')),
                    CDestination(
                      'Orders',
                      value: 'orders',
                      icon: Text('o'),
                      badge: 3,
                    ),
                  ]),
                  CSidebarGroup(title: 'More things', expandable: true, [
                    CDestination('Team', value: 'team', icon: Text('t')),
                  ]),
                ],
              ),
              const Expanded(child: SizedBox.expand()),
            ],
          ),
        );
      }),
    );
    await tester.tap(find.text('Orders'));
    await tester.pumpAndSettle();
    expect(value, 'orders');
    await tester.tap(find.text('More things'));
    await tester.pumpAndSettle();
    expect(find.text('Team').hitTestable(), findsNothing);

    collapse(true);
    await tester.pumpAndSettle();
    expect(tester.getSize(find.byType(CSidebar<String>)).width, 64);
    expect(tester.takeException(), isNull);
    await tester.tap(find.text('t'));
    await tester.pumpAndSettle();
    expect(value, 'team');
    expect(find.bySemanticsLabel('Orders, 3'), findsOneWidget);
  });

  group('CCarousel', () {
    testWidgets('swipes, loops and plays', (tester) async {
      final seen = <int>[];
      await pumpPage(
        tester,
        Center(
          child: CCarousel(
            loop: true,
            autoplay: const Duration(seconds: 3),
            onChanged: seen.add,
            children: const [Text('One'), Text('Two')],
          ),
        ),
      );
      await tester.fling(find.byType(PageView), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();
      expect(seen, [1]);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(seen, [1, 0]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('stays still with reduced motion', (tester) async {
      final seen = <int>[];
      await pumpPage(
        tester,
        still: true,
        Center(
          child: CCarousel(
            autoplay: const Duration(seconds: 1),
            onChanged: seen.add,
            children: const [Text('One'), Text('Two')],
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 5));
      expect(seen, isEmpty);
    });

    testWidgets('works without slides', (tester) async {
      for (final loop in [true, false]) {
        await pumpPage(
          tester,
          Center(
            child: CCarousel(loop: loop, children: const []),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });

  group('CTable', () {
    const rows = [('b', 2), ('c', 3), ('a', 1)];
    final columns = <CColumn<(String, int)>>[
      CColumn('Name', cell: (row) => Text(row.$1), sortBy: (row) => row.$1),
      CColumn('Count', align: .end, cell: (row) => Text('${row.$2}')),
    ];

    List<double> tops(WidgetTester tester) => [
      for (final (name, _) in rows) tester.getTopLeft(find.text(name)).dy,
    ];

    testWidgets('sorts both ways', (tester) async {
      await pumpPage(tester, CTable(rows: rows, columns: columns));
      final [b, c, a] = tops(tester);
      expect(b < c && c < a, isTrue);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      final [b1, c1, a1] = tops(tester);
      expect(a1 < b1 && b1 < c1, isTrue);
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      final [b2, c2, a2] = tops(tester);
      expect(c2 < b2 && b2 < a2, isTrue);
    });

    testWidgets('selects some and all', (tester) async {
      var selected = <(String, int)>{};
      await pumpPage(
        tester,
        Holder<Set<(String, int)>>(
          const {},
          (value, set) => CTable(
            rows: rows,
            columns: columns,
            selected: value,
            onSelected: (next) => set(selected = next),
          ),
        ),
      );
      await tester.tap(find.byType(CCheckbox).at(1));
      await tester.pumpAndSettle();
      expect(selected, {rows.first});
      await tester.tap(find.byType(CCheckbox).first);
      await tester.pumpAndSettle();
      expect(selected, rows.toSet());
      await tester.tap(find.byType(CCheckbox).first);
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
    });

    testWidgets('builds only visible rows, and all of them in a page', (
      tester,
    ) async {
      final built = <int>{};
      final many = [for (var i = 0; i < 1000; i++) i];
      CTable<int> table() => CTable(
        rows: many.take(built.isEmpty ? 1000 : 30).toList(),
        columns: [
          CColumn(
            'Row',
            cell: (row) {
              built.add(row);
              return Text('Row $row');
            },
          ),
        ],
      );
      await pumpPage(tester, table());
      expect(built.length, lessThan(60));
      await pumpPage(tester, CScaffold(title: 'Orders', children: [table()]));
      expect(tester.takeException(), isNull);
      expect(find.text('Row 29'), findsOneWidget);
    });

    testWidgets('scrolls sideways when columns need more room', (tester) async {
      await pumpPage(
        tester,
        CTable<(String, int)>(
          rows: rows,
          columns: [
            for (var i = 0; i < 8; i++)
              CColumn('C$i', cell: (row) => Text(row.$1)),
          ],
        ),
      );
      expect(tester.takeException(), isNull);
      await tester.drag(find.text('C1'), const Offset(-380, 0));
      await tester.pumpAndSettle();
      expect(find.text('C7').hitTestable(), findsOneWidget);
    });

    testWidgets('says when there is nothing', (tester) async {
      await pumpPage(
        tester,
        CTable(
          rows: const <(String, int)>[],
          columns: columns,
          empty: const CEmpty('No orders'),
        ),
      );
      expect(find.text('No orders'), findsOneWidget);
    });
  });

  group('CTree', () {
    testWidgets('opens rows, also with the keyboard', (tester) async {
      String? value;
      await pumpPage(
        tester,
        Holder<String?>(
          null,
          (now, set) => CTree(
            value: now,
            onChanged: (next) => set(value = next),
            nodes: const [
              CTreeNode(
                'lib',
                value: 'lib',
                children: [CTreeNode('main.dart', value: 'main')],
              ),
            ],
          ),
        ),
      );
      expect(find.text('main.dart').hitTestable(), findsNothing);
      // The row is chosen, and the arrow opens it.
      await tester.tap(find.text('lib'));
      await tester.pumpAndSettle();
      expect(value, 'lib');
      expect(find.text('main.dart').hitTestable(), findsNothing);
      await tester.tapAt(
        tester.getTopLeft(find.text('lib')) + const Offset(-10, 8),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('main.dart'));
      await tester.pumpAndSettle();
      expect(value, 'main');

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      // First to the parent, then it closes.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('main.dart').hitTestable(), findsOneWidget);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('main.dart').hitTestable(), findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.pumpAndSettle();
      expect(find.text('main.dart').hitTestable(), findsOneWidget);
    });

    testWidgets('finds rows when they are needed', (tester) async {
      var asked = 0;
      final answer = Completer<List<CTreeNode<String>>>();
      await pumpPage(
        tester,
        CTree<String>(
          onExpand: (value) {
            asked++;
            return answer.future;
          },
          nodes: const [CTreeNode('Cloud', value: 'cloud', lazy: true)],
        ),
      );
      await tester.tap(find.text('Cloud'));
      await tester.pump();
      expect(find.byType(CSpinner), findsOneWidget);
      answer.complete(const [CTreeNode('photo.png', value: 'photo')]);
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('photo.png').hitTestable(), findsOneWidget);
      await tester.tap(find.text('Cloud'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cloud'));
      await tester.pumpAndSettle();
      expect(asked, 1);
    });
  });

  group('CAutocomplete', () {
    testWidgets('suggests while typing and keeps the focus', (tester) async {
      final chosen = <String>[];
      final texts = <String>[];
      final asked = <String>[];
      await pumpPage(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: CAutocomplete<String>(
            label: 'City',
            onChanged: texts.add,
            onSelected: chosen.add,
            onSearch: (text) {
              asked.add(text);
              return [
                for (final city in ['Tokyo', 'Toronto', 'Oslo'])
                  if (city.toLowerCase().startsWith(text))
                    .new(city, value: city),
              ];
            },
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), 't');
      await tester.enterText(find.byType(EditableText), 'to');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      expect(asked, ['to']);
      expect(find.text('Tokyo'), findsOneWidget);
      expect(find.text('Oslo'), findsNothing);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();
      expect(chosen, ['Toronto']);
      expect(texts.last, 'Toronto');
      expect(find.text('Tokyo'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'o');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Oslo'));
      await tester.pumpAndSettle();
      expect(chosen, ['Toronto', 'Oslo']);
      expect(
        tester
            .widget<EditableText>(find.byType(EditableText))
            .focusNode
            .hasFocus,
        isTrue,
      );
    });
  });

  group('CTimeField', () {
    testWidgets('picks a time in a sheet', (tester) async {
      CTime? time;
      await pumpPage(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Holder<CTime?>(
            const CTime(9),
            (value, set) => CTimeField(
              label: 'Reminder',
              value: value,
              minuteStep: 15,
              onChanged: (next) => set(time = next),
            ),
          ),
        ),
      );
      expect(find.text('9:00 AM'), findsOneWidget);
      await tester.tap(find.text('9:00 AM'));
      await tester.pumpAndSettle();
      final hour = find.bySemanticsLabel('Hour');
      await tester.drag(hour, const Offset(0, -40));
      await tester.pumpAndSettle();
      expect(time, const CTime(10));
      await tester.tap(find.text('PM'));
      await tester.pumpAndSettle();
      expect(time, const CTime(22));
      await tester.tap(find.text('Done'));
      await tester.pumpAndSettle();
      expect(find.text('10:00 PM'), findsOneWidget);
    });

    testWidgets('turns back to what is allowed', (tester) async {
      var time = const CTime(9);
      await pumpPage(
        tester,
        Center(
          child: Holder<CTime>(
            time,
            (value, set) => CTimePicker(
              value: value,
              min: const CTime(9),
              max: const CTime(17, 30),
              minuteStep: 30,
              onChanged: (next) => set(time = next),
            ),
          ),
        ),
      );
      await tester.drag(find.bySemanticsLabel('Hour'), const Offset(0, 80));
      await tester.pumpAndSettle();
      expect(time, const CTime(9));
      expect(tester.takeException(), isNull);
    });

    testWidgets('takes digits from the keyboard', (tester) async {
      var time = const CTime(9);
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      await pumpPage(
        tester,
        Center(
          child: Holder<CTime>(
            time,
            (value, set) => CTimePicker(
              autofocus: true,
              value: value,
              onChanged: (next) => set(time = next),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.digit2, character: '2');
      await tester.sendKeyEvent(LogicalKeyboardKey.digit1, character: '1');
      await tester.pumpAndSettle();
      expect(time, const CTime(21));
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(time, const CTime(22));
    });

    test('a time can be compared and put on a day', () {
      expect(const CTime(9).compareTo(const CTime(9, 1)), lessThan(0));
      expect(
        const CTime(18, 30).on(DateTime(2027, 1, 31)),
        DateTime(2027, 1, 31, 18, 30),
      );
    });
  });

  testWidgets('CDateField picks a day with a time', (tester) async {
    DateTime? value;
    await pumpPage(
      tester,
      size: const Size(800, 900),
      Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 320,
          child: Holder<DateTime?>(
            DateTime(2027, 1, 10, 9, 30),
            (now, set) => CDateField(
              label: 'Meeting',
              time: true,
              value: now,
              onChanged: (next) => set(value = next),
            ),
          ),
        ),
      ),
    );
    expect(find.text('January 10, 2027, 9:30 AM'), findsOneWidget);
    await tester.tap(find.text('January 10, 2027, 9:30 AM'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('20'));
    await tester.pumpAndSettle();
    expect(value, DateTime(2027, 1, 20, 9, 30));
    await tester.drag(find.bySemanticsLabel('Hour'), const Offset(0, -40));
    await tester.pumpAndSettle();
    expect(value, DateTime(2027, 1, 20, 10, 30));
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();
    expect(find.text('January 20, 2027, 10:30 AM'), findsOneWidget);
  });
}
