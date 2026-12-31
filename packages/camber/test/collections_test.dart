import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// Keeps a value, so that a test sees what an app would.
class Holder<T> extends StatefulWidget {
  const new(this.initial, this.builder, {super.key});

  final T initial;
  final Widget Function(T value, ValueChanged<T> set) builder;

  @override
  State<Holder<T>> createState() => HolderState<T>();
}

class HolderState<T> extends State<Holder<T>> {
  late T value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(value, (next) => setState(() => value = next));
}

/// Counts how often its state is made.
class Probe extends StatefulWidget {
  const new(this.log, {super.key});

  final List<String> log;

  @override
  State<Probe> createState() => _ProbeState();
}

class _ProbeState extends State<Probe> {
  @override
  void initState() {
    super.initState();
    widget.log.add('made');
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 40);
}

Future<void> press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

void main() {
  group('CCommandPalette', () {
    const commands = [
      CCommand(1, 'Open', group: 'File', description: 'A document'),
      CCommand(2, 'Copy', group: 'Edit', shortcut: 'Ctrl C'),
      CCommand(3, 'Save', group: 'File', enabled: false),
      CCommand(4, 'Close', group: 'File', color: .danger),
    ];

    testWidgets('groups, skips disabled ones and wraps around', (tester) async {
      int? chosen;
      await pumpPage(
        tester,
        CCommandPalette(commands: commands, onSelected: (v) => chosen = v),
      );
      await tester.pumpAndSettle();
      final tops = [
        for (final text in ['File', 'Open', 'Save', 'Close', 'Edit', 'Copy'])
          tester.getTopLeft(find.text(text)).dy,
      ];
      expect(tops, [...tops]..sort());
      expect(find.text('A document'), findsOneWidget);
      expect(find.text('Ctrl C'), findsOneWidget);

      // Open, then over Save to Close.
      await press(tester, .arrowDown);
      await press(tester, .enter);
      expect(chosen, 4);
      await press(tester, .end);
      await press(tester, .enter);
      expect(chosen, 2);
      await press(tester, .arrowDown);
      await press(tester, .enter);
      expect(chosen, 1);
      await tester.tap(find.text('Save'));
      expect(chosen, 1);
    });

    testWidgets('Enter twice closes the palette only', (tester) async {
      int? result;
      await pumpPage(tester, const Text('Below'));
      unawaited(
        CCommandPalette.show(page, commands: commands).then((v) => result = v),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result, 1);
      expect(find.text('Below'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the action of a soft keyboard chooses', (tester) async {
      int? chosen;
      await pumpPage(
        tester,
        CCommandPalette(commands: commands, onSelected: (v) => chosen = v),
      );
      await tester.enterText(find.byType(EditableText), 'cop');
      await tester.pump();
      await tester.testTextInput.receiveAction(TextInputAction.search);
      expect(chosen, 2);
    });

    testWidgets('hovering chooses, and pressing keeps the focus', (
      tester,
    ) async {
      final chosen = <int>[];
      await pumpPage(
        tester,
        CCommandPalette(commands: commands, onSelected: chosen.add),
      );
      await tester.pumpAndSettle();
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer();
      addTearDown(mouse.removePointer);
      await mouse.moveTo(tester.getCenter(find.text('Copy')));
      await tester.pumpAndSettle();
      await press(tester, .enter);
      await mouse.down(tester.getCenter(find.text('Copy')));
      await mouse.up();
      await tester.pumpAndSettle();
      expect(chosen, [2, 2]);
      final field = tester.widget<EditableText>(find.byType(EditableText));
      expect(field.focusNode.hasFocus, isTrue);
    });

    testWidgets('only builds what is visible, and End gets to the last', (
      tester,
    ) async {
      int? chosen;
      await pumpPage(
        tester,
        CCommandPalette(
          commands: [for (var i = 0; i < 500; i++) CCommand(i, 'Item $i')],
          onSelected: (v) => chosen = v,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.widgetList(find.byType(CListItem)).length, lessThan(30));
      await press(tester, .end);
      expect(find.text('Item 499').hitTestable(), findsOneWidget);
      await press(tester, .enter);
      expect(chosen, 499);
      await press(tester, .home);
      expect(find.text('Item 0').hitTestable(), findsOneWidget);
    });

    testWidgets('searches later, drops old answers and says when empty', (
      tester,
    ) async {
      final asked = <String, Completer<List<CCommand<int>>>>{};
      await pumpPage(
        tester,
        CCommandPalette<int>(
          onSelected: (_) {},
          onSearch: (query) => (asked[query] = Completer()).future,
        ),
      );
      expect(find.text('No results'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'a');
      await tester.pump();
      expect(find.byType(CSpinner), findsOneWidget);
      expect(find.text('No results'), findsNothing);
      await tester.pump(const Duration(milliseconds: 250));
      await tester.enterText(find.byType(EditableText), 'ab');
      await tester.pump(const Duration(milliseconds: 250));
      expect(asked.keys, ['a', 'ab']);
      asked['ab']!.complete([const CCommand(1, 'New')]);
      await tester.pump();
      asked['a']!.complete([const CCommand(2, 'Old')]);
      await tester.pumpAndSettle();
      expect(find.text('New'), findsOneWidget);
      expect(find.text('Old'), findsNothing);

      await tester.enterText(find.byType(EditableText), 'b');
      await tester.pump(const Duration(milliseconds: 250));
      asked['b']!.completeError('offline');
      await tester.pumpAndSettle();
      expect(tester.takeException(), 'offline');
      expect(find.text('No results'), findsOneWidget);
    });
  });

  group('CChipInput', () {
    Widget input(
      Widget Function(List<String>, ValueChanged<List<String>>) builder, [
      List<String> initial = const [],
    ]) => Holder<List<String>>(initial, builder);
    List<String> tags(WidgetTester tester) => tester
        .state<HolderState<List<String>>>(
          find.byWidgetPredicate((w) => w is Holder<List<String>>),
        )
        .value;
    String draft(WidgetTester tester) =>
        tester.widget<EditableText>(find.byType(EditableText)).controller.text;

    testWidgets('the label is above the tags', (tester) async {
      await pumpPage(
        tester,
        input((v, set) => CChipInput(value: v, onChanged: set, label: 'Tags'), [
          'a',
        ]),
      );
      expect(
        tester.getTopLeft(find.text('Tags')).dy,
        lessThan(tester.getTopLeft(find.text('a')).dy),
      );
      final semantics = tester.ensureSemantics();
      expect(find.semantics.byLabel('Tags'), findsOne);
      semantics.dispose();
    });

    testWidgets('a duplicate stays and an empty separator does nothing', (
      tester,
    ) async {
      String? duplicate;
      await pumpPage(
        tester,
        input(
          (v, set) => CChipInput(
            value: v,
            onChanged: set,
            separators: const ['', ','],
            onDuplicate: (tag) => duplicate = tag,
          ),
          ['one'],
        ),
      );
      await tester.enterText(find.byType(EditableText), 'two');
      expect(draft(tester), 'two');
      await tester.enterText(find.byType(EditableText), 'one,');
      await tester.pump();
      expect(duplicate, 'one');
      expect(draft(tester), 'one');
      expect(tags(tester), ['one']);
    });

    testWidgets('max counts and keeps the rest', (tester) async {
      await pumpPage(
        tester,
        input((v, set) => CChipInput(value: v, onChanged: set, max: 2)),
      );
      await tester.enterText(find.byType(EditableText), 'a,b,c,');
      await tester.pump();
      expect(tags(tester), ['a', 'b']);
      expect(draft(tester), 'c');
      expect(find.text('2/2'), findsOneWidget);
    });

    testWidgets('Enter adds, and submits the form when there is nothing', (
      tester,
    ) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      var sent = 0;
      await pumpPage(
        tester,
        CForm(
          onSubmit: () => sent++,
          child: input((v, set) => CChipInput(value: v, onChanged: set)),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'a');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(tags(tester), ['a']);
      expect(sent, 0);
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(sent, 1);
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('inline, clearable and commitOnBlur', (tester) async {
      final focus = FocusNode();
      addTearDown(focus.dispose);
      await pumpPage(
        tester,
        input(
          (v, set) => Center(
            child: CChipInput(
              value: v,
              onChanged: set,
              focusNode: focus,
              inline: true,
              clearable: true,
              commitOnBlur: true,
            ),
          ),
        ),
      );
      await tester.tap(find.byType(CChipInput));
      await tester.pump();
      expect(focus.hasFocus, isTrue);
      await tester.enterText(find.byType(EditableText), 'a,');
      await tester.pump();
      // The first tag must not take the focus.
      expect(focus.hasFocus, isTrue);
      expect(
        tester.getCenter(find.text('a')).dy,
        closeTo(tester.getCenter(find.byType(EditableText)).dy, 2),
      );
      await tester.enterText(find.byType(EditableText), 'b');
      focus.unfocus();
      await tester.pumpAndSettle();
      expect(tags(tester), ['a', 'b']);
      final semantics = tester.ensureSemantics();
      await tester.pumpAndSettle();
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(tags(tester), isEmpty);
      semantics.dispose();
    });

    testWidgets('disabled fades everything once', (tester) async {
      await pumpPage(
        tester,
        const CChipInput(value: ['a'], onChanged: null, label: 'Tags'),
      );
      double opacity(Finder of) => tester
          .widgetList<Opacity>(
            find.ancestor(of: of, matching: find.byType(Opacity)),
          )
          .fold(1, (all, widget) => all * widget.opacity);
      expect(opacity(find.text('a')), lessThan(1));
      expect(opacity(find.text('a')), opacity(find.byType(EditableText)));
    });
  });

  group('CColorPicker', () {
    const orange = Color(0xFFFF8800);
    Widget picker(
      Widget Function(Color, ValueChanged<Color>) builder, [
      Color initial = orange,
    ]) => Holder<Color>(initial, builder);
    Color color(WidgetTester tester) => tester
        .state<HolderState<Color>>(
          find.byWidgetPredicate((w) => w is Holder<Color>),
        )
        .value;
    Rect plane(WidgetTester tester) {
      final slider = tester.getRect(find.byType(CSlider).first);
      return Rect.fromLTWH(slider.left, slider.top - 166, slider.width, 156);
    }

    testWidgets('the hex field reads and writes', (tester) async {
      Color? saved;
      await pumpPage(
        tester,
        picker(
          (v, set) => CColorPicker(
            value: v,
            onChanged: set,
            onChangeEnd: (v) => saved = v,
          ),
        ),
      );
      expect(find.text('#FF8800'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '#0088');
      expect(color(tester), orange);
      await tester.enterText(find.byType(EditableText), '#0088FF');
      await tester.pump();
      expect(color(tester).toARGB32(), 0xFF0088FF);
      expect(saved?.toARGB32(), 0xFF0088FF);
      await tester.enterText(find.byType(EditableText), 'f00');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(color(tester).toARGB32(), 0xFFFF0000);
      expect(find.text('#FF0000'), findsOneWidget);
    });

    testWidgets('the plane mirrors, and drags inside a scroll view', (
      tester,
    ) async {
      final ended = <Color>[];
      Widget page() => SingleChildScrollView(
        child: Column(
          children: [
            picker(
              (v, set) => CColorPicker(
                value: v,
                onChanged: set,
                onChangeEnd: ended.add,
              ),
            ),
            const SizedBox(height: 2000),
          ],
        ),
      );
      await pumpPage(tester, page(), direction: TextDirection.rtl);
      final box = plane(tester);
      await tester.tapAt(box.topLeft + const Offset(1, 1));
      await tester.pump();
      expect(HSVColor.fromColor(color(tester)).saturation, closeTo(1, .01));
      final drag = await tester.startGesture(
        box.topRight + const Offset(-1, 1),
      );
      await tester.pump();
      expect(HSVColor.fromColor(color(tester)).saturation, closeTo(0, .01));
      await drag.moveBy(const Offset(0, 300));
      await tester.pump();
      expect(color(tester).toARGB32(), 0xFF000000);
      expect(ended, hasLength(1));
      await drag.up();
      await tester.pumpAndSettle();
      expect(ended, hasLength(2));
      expect(plane(tester).top, box.top);
    });

    testWidgets('moves at once, and returns when nobody takes the color', (
      tester,
    ) async {
      await pumpPage(tester, CColorPicker(value: orange, onChanged: (_) {}));
      final drag = await tester.startGesture(
        plane(tester).bottomLeft + const Offset(1, -1),
      );
      await tester.pump();
      expect(find.text('#000000'), findsOneWidget);
      await drag.up();
      await tester.pumpAndSettle();
      expect(find.text('#FF8800'), findsOneWidget);
    });

    testWidgets('presets, labels and errors', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPage(
        tester,
        CTheme(
          data: const CThemeData(extensions: [CLabels(hue: 'Farbton')]),
          child: picker(
            (v, set) => CColorPicker(
              value: v,
              onChanged: set,
              label: 'Brand',
              error: 'Too bright',
              swatches: const [orange, Color(0xFF00FF00)],
            ),
          ),
        ),
      );
      expect(find.text('Farbton'), findsOneWidget);
      expect(find.text('Brand'), findsOneWidget);
      expect(find.text('Too bright'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('#00FF00'));
      await tester.pumpAndSettle();
      expect(color(tester).toARGB32(), 0xFF00FF00);
      semantics.dispose();
    });

    testWidgets('disabled does nothing', (tester) async {
      await pumpPage(
        tester,
        const CColorPicker(value: orange, onChanged: null, swatches: [orange]),
      );
      await tester.tapAt(plane(tester).center);
      await tester.pumpAndSettle();
      expect(find.text('#FF8800'), findsOneWidget);
    });
  });

  group('CTimeline', () {
    testWidgets('large markers keep their size and the text its gap', (
      tester,
    ) async {
      const marker = SizedBox.square(key: ValueKey('m'), dimension: 40);
      await pumpPage(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: CTimeline(
            items: [
              CTimelineItem('One', marker: marker, trailing: Text('9:00')),
              CTimelineItem('Two'),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byKey(const ValueKey('m'))),
        const Size(40, 40),
      );
      expect(tester.getTopLeft(find.text('One')).dx, 50);
      expect(tester.getTopLeft(find.text('Two')).dx, 50);
      expect(tester.getTopRight(find.text('9:00')).dx, 400);
      expect(tester.getCenter(find.text('One')).dy, closeTo(20, 1));
    });

    testWidgets('the line stops before the markers', (tester) async {
      await pumpPage(
        tester,
        const Align(
          alignment: Alignment.topLeft,
          child: CTimeline(
            line: .from(red),
            items: [
              CTimelineItem('One'),
              CTimelineItem('Two', lineColor: .from(Color(0xFF00FF00))),
              CTimelineItem('Three'),
            ],
          ),
        ),
      );
      // Dots of 10 in 24, rows 48 apart.
      expect(
        find.byType(CTimeline),
        paints
          ..rect(rect: const Rect.fromLTRB(11, 21, 13, 51), color: red)
          ..rect(
            rect: const Rect.fromLTRB(11, 69, 13, 99),
            color: const Color(0xFF00FF00),
          ),
      );
    });

    testWidgets('fits in rows and scrolls sideways', (tester) async {
      const items = [
        CTimelineItem('One', trailing: Text('1')),
        CTimelineItem('Two', description: 'More'),
      ];
      await pumpPage(
        tester,
        const SingleChildScrollView(
          child: Column(
            children: [
              Row(children: [CTimeline(items: items)]),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: CTimeline(axis: Axis.horizontal, items: items),
              ),
              IntrinsicHeight(child: CTimeline(items: items)),
              CTimeline(axis: Axis.horizontal, alternate: true, items: items),
              CTimeline(items: []),
            ],
          ),
        ),
      );
      expect(tester.takeException(), isNull);
      final one = tester.getTopLeft(find.text('One').last);
      final two = tester.getTopLeft(find.text('Two').last);
      expect(two.dy, lessThan(one.dy));
      expect(two.dx, 212);
    });

    testWidgets('alternates only with enough room', (tester) async {
      const timeline = CTimeline(
        alternate: true,
        items: [CTimelineItem('One'), CTimelineItem('Two')],
      );
      await pumpPage(tester, timeline, size: const Size(600, 400));
      expect(tester.getTopLeft(find.text('One')).dx, greaterThan(300));
      expect(tester.getTopRight(find.text('Two')).dx, lessThan(300));
      await pumpPage(tester, timeline, size: const Size(300, 400));
      expect(tester.getTopLeft(find.text('Two')).dx, 34);
    });

    testWidgets('events press, read as one and compare', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0;
      await pumpPage(
        tester,
        CTimeline(
          items: [
            CTimelineItem(
              'Built',
              description: 'ok',
              onPressed: () => pressed++,
            ),
            const CTimelineItem('Sent', semanticLabel: 'Sent, failed'),
          ],
        ),
      );
      await tester.tap(find.text('ok'));
      expect(pressed, 1);
      expect(find.semantics.byLabel('Built\nok'), findsOne);
      expect(find.semantics.byLabel('Sent, failed'), findsOne);
      expect(CTimelineItem('a'.trim()), CTimelineItem('a'.trim()));
      semantics.dispose();
    });
  });

  group('CSortableList', () {
    Widget list(
      List<String> log, {
      bool enabled = true,
      ValueChanged<int>? onStart,
      ValueChanged<int>? onEnd,
    }) => Holder<List<String>>(
      const ['a', 'b', 'c'],
      (items, set) => Align(
        alignment: Alignment.topCenter,
        child: CSortableList<String>(
          items: items,
          itemKey: ValueKey.new,
          shrinkWrap: true,
          itemBuilder: (_, v) => Stack(children: [Probe(log), Text(v)]),
          onReorderStart: onStart,
          onReorderEnd: onEnd,
          onChanged: enabled ? set : null,
        ),
      ),
    );
    String order(WidgetTester tester) =>
        (['a', 'b', 'c']..sort(
              (x, y) => tester
                  .getTopLeft(find.text(x))
                  .dy
                  .compareTo(tester.getTopLeft(find.text(y)).dy),
            ))
            .join();

    testWidgets('disabling keeps the state and place of rows', (tester) async {
      final log = <String>[];
      await pumpPage(tester, list(log));
      final size = tester.getSize(find.byType(CSortableList<String>));
      // Three rows and two gaps, with nothing around them.
      expect(size.height, 3 * 44 + 2 * 8);
      final place = tester.getRect(find.text('b'));
      await pumpPage(tester, list(log, enabled: false));
      expect(log, hasLength(3));
      expect(tester.getRect(find.text('b')), place);
      expect(find.byType(CSortableGrip), findsNWidgets(3));
      await tester.drag(find.byType(CSortableGrip).first, const Offset(0, 100));
      await tester.pumpAndSettle();
      expect(order(tester), 'abc');
    });

    testWidgets('moves with the keyboard and keeps the focus', (tester) async {
      final log = <String>[];
      await pumpPage(tester, list(log));
      await press(tester, .tab);
      await press(tester, .arrowDown);
      expect(order(tester), 'bac');
      await press(tester, .arrowDown);
      expect(order(tester), 'bca');
      await press(tester, .arrowDown);
      expect(order(tester), 'bca');
      await press(tester, .home);
      expect(order(tester), 'abc');
      await press(tester, .end);
      expect(order(tester), 'bca');
      expect(log, hasLength(3));
    });

    testWidgets('tells when a drag starts and ends, and keeps state', (
      tester,
    ) async {
      final log = <String>[];
      final events = <String>[];
      await pumpPage(
        tester,
        list(
          log,
          onStart: (i) => events.add('start $i'),
          onEnd: (i) => events.add('end $i'),
        ),
      );
      final drag = await tester.startGesture(
        tester.getCenter(find.byType(CSortableGrip).first),
      );
      await drag.moveBy(const Offset(0, 30));
      await tester.pumpAndSettle();
      await drag.moveBy(const Offset(0, 70));
      await tester.pumpAndSettle();
      await drag.up();
      await tester.pumpAndSettle();
      expect(events.first, 'start 0');
      expect(events, hasLength(2));
      expect(order(tester), 'bca');
      expect(log, hasLength(3));
      expect(tester.takeException(), isNull);
    });

    testWidgets('has actions for screen readers only when enabled', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      bool movable() => find.semantics
          .byPredicate(
            (node) =>
                node.getSemanticsData().customSemanticsActionIds?.isNotEmpty ??
                false,
          )
          .evaluate()
          .isNotEmpty;
      await pumpPage(tester, list([]));
      expect(movable(), isTrue);
      await pumpPage(tester, list([], enabled: false));
      expect(movable(), isFalse);
      semantics.dispose();
    });

    testWidgets('the handle can be at the start', (tester) async {
      await pumpPage(
        tester,
        CSortableList<String>(
          items: const ['a'],
          itemKey: ValueKey.new,
          handleSide: .start,
          padding: const .all(10),
          style: const .new(grip: .from(red)),
          itemBuilder: (_, v) => Text(v),
          onChanged: (_) {},
        ),
      );
      expect(
        tester.getCenter(find.byType(CSortableGrip)).dx,
        lessThan(tester.getTopLeft(find.text('a')).dx),
      );
      expect(find.byType(CSortableGrip), paints..circle(color: red));
      expect(tester.getTopLeft(find.text('a')).dx, 54);
    });
  });

  group('CAvatarGroup', () {
    const people = [CAvatar('Ada'), CAvatar('Bo'), CAvatar('Cam')];

    testWidgets('formats the count and can be pressed', (tester) async {
      final semantics = tester.ensureSemantics();
      var pressed = 0;
      await pumpPage(
        tester,
        CTheme(
          data: CThemeData(extensions: [CLabels(formatNumber: (n) => '<$n>')]),
          child: Center(
            child: CAvatarGroup(
              maxVisible: 1,
              semanticLabel: 'Members',
              onOverflowPressed: () => pressed++,
              children: people,
            ),
          ),
        ),
        direction: TextDirection.rtl,
      );
      final count = tester.widget<Text>(find.text('+<2>'));
      expect(count.textDirection, TextDirection.ltr);
      await tester.tap(find.text('+<2>'));
      expect(pressed, 1);
      expect(find.semantics.byLabel('Members'), findsOne);
      semantics.dispose();
    });

    testWidgets('sizes, theme and other widgets', (tester) async {
      Future<double> width(CSize size) async {
        await pumpPage(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: CAvatarGroup(
              size: size,
              children: const [
                CAvatar('Ada'),
                ColoredBox(color: red),
              ],
            ),
          ),
          theme: const CThemeData(
            styles: [
              CAvatarGroupStyle(overlap: 0),
              CAvatarStyle(radius: .all(12)),
            ],
          ),
        );
        return tester.getSize(find.byType(CAvatarGroup)).width;
      }

      expect(await width(.sm), 64);
      expect(await width(.md), 80);
      expect(await width(.lg), 104);
      // A square portrait has a square ring: 12 of 48, in a circle of 48.
      final ring = tester.widget<CSurface>(find.byType(CSurface).first);
      expect(ring.style.radius, const CRadius.all(14));
    });

    testWidgets('reverse puts the first one in front', (tester) async {
      Future<Finder> hit({required bool reverse}) async {
        await pumpPage(
          tester,
          Align(
            alignment: Alignment.topLeft,
            child: CAvatarGroup(reverse: reverse, children: people),
          ),
        );
        return find.byType(PositionedDirectional).last;
      }

      Finder has(Finder last, String name) =>
          find.descendant(of: last, matching: find.text(name));
      expect(has(await hit(reverse: false), 'C'), findsOneWidget);
      expect(has(await hit(reverse: true), 'A'), findsOneWidget);
    });
  });

  group('CStepFlow', () {
    Widget flow(
      int step, {
      List<String>? log,
      bool keepAlive = false,
      bool animateSize = true,
      Axis axis = Axis.horizontal,
    }) => Center(
      child: CStepFlow(
        step: step,
        keepAlive: keepAlive,
        animateSize: animateSize,
        axis: axis,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [Probe(log ?? []), const Text('One')],
          ),
          const SizedBox(height: 200, child: Text('Two')),
          const Text('Three'),
        ],
      ),
    );

    testWidgets('reversing before entry starts leaves only the active step', (
      tester,
    ) async {
      await pumpPage(tester, flow(1));
      await pumpPage(tester, flow(0));
      await tester.pump(const Duration(milliseconds: 16));
      await pumpPage(tester, flow(1));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(find.text('Two').hitTestable(), findsOneWidget);
      expect(tester.getSize(find.byType(CStepFlow)).height, 200);
    });

    testWidgets('shrinks right away, and never below its target', (
      tester,
    ) async {
      await pumpPage(tester, flow(1));
      final box = find.byType(CStepFlow);
      expect(tester.getSize(box).height, 200);
      await pumpPage(tester, flow(0));
      await tester.pump(const Duration(milliseconds: 100));
      final now = tester.getSize(box).height;
      expect(now, lessThan(190));
      await tester.pumpAndSettle();
      expect(tester.getSize(box).height, lessThan(now));
      expect(find.text('Two'), findsNothing);
    });

    testWidgets('keeps the state when its settings change', (tester) async {
      final log = <String>[];
      await pumpPage(tester, flow(0, log: log));
      await pumpPage(tester, flow(0, log: log, animateSize: false));
      await pumpPage(
        tester,
        flow(0, log: log),
        theme: const CThemeData(motion: .none),
      );
      expect(log, hasLength(1));
    });

    testWidgets('keepAlive keeps a step that is gone', (tester) async {
      final log = <String>[];
      await pumpPage(tester, flow(0, log: log, keepAlive: true));
      await pumpPage(tester, flow(1, log: log, keepAlive: true));
      await tester.pumpAndSettle();
      expect(find.text('One'), findsNothing);
      expect(find.text('One', skipOffstage: false), findsOneWidget);
      await pumpPage(tester, flow(0, log: log, keepAlive: true));
      await tester.pumpAndSettle();
      expect(find.text('One').hitTestable(), findsOneWidget);
      expect(log, hasLength(1));

      await pumpPage(tester, flow(1, log: log));
      await tester.pumpAndSettle();
      expect(find.text('One', skipOffstage: false), findsNothing);
    });

    testWidgets('fast changes and a vertical axis settle', (tester) async {
      await pumpPage(tester, flow(0, axis: Axis.vertical));
      for (final step in [1, 2, 1, 0, 2]) {
        await pumpPage(tester, flow(step, axis: Axis.vertical));
        await tester.pump(const Duration(milliseconds: 60));
      }
      await tester.pumpAndSettle();
      expect(find.text('Three').hitTestable(), findsOneWidget);
      expect(find.text('One', skipOffstage: false), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('CAutocomplete and CHoverCard have their own style', (
    tester,
  ) async {
    await pumpPage(
      tester,
      Center(
        child: CHoverCard(
          content: (_) => const SizedBox(width: 900, child: Text('Preview')),
          child: const Text('Trigger'),
        ),
      ),
      theme: const CThemeData(
        styles: [CHoverCardStyle(maxWidth: 200), CPopoverStyle(maxWidth: 100)],
      ),
    );
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer();
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(find.text('Trigger')));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.getSize(find.text('Preview')).width, 200 - 32);
  });
}
