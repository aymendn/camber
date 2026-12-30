import 'package:camber/camber.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFE11D48);

Widget _app(Widget child, {CThemeData? theme, double textScale = 1}) =>
    WidgetsApp(
      color: _red,
      pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
        settings: settings,
        pageBuilder: (context, _, _) => builder(context),
      ),
      builder: (context, page) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: TextScaler.linear(textScale)),
        child: CTheme(data: theme ?? CThemeData.light(), child: page!),
      ),
      home: Center(child: child),
    );

/// The fill of the outermost box inside [finder].
Color? _fill(WidgetTester tester, Finder finder) {
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: finder, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as ShapeDecoration).color;
}

void main() {
  group('CButton', () {
    testWidgets('can be tapped, unless disabled or loading', (tester) async {
      var taps = 0;
      Widget button({bool enabled = true, bool loading = false}) => _app(
        CButton(
          onPressed: enabled ? () => taps++ : null,
          loading: loading,
          child: const Text('Save'),
        ),
      );
      await tester.pumpWidget(button());
      await tester.tap(find.byType(CButton));
      await tester.pumpAndSettle();
      expect(taps, 1);

      final width = tester.getSize(find.byType(CButton)).width;
      await tester.pumpWidget(button(loading: true));
      await tester.tap(find.byType(CButton));
      expect(tester.getSize(find.byType(CButton)).width, width);

      await tester.pumpWidget(button(enabled: false));
      await tester.tap(find.byType(CButton));
      await tester.pumpAndSettle();
      expect(taps, 1);
    });

    testWidgets('works from the keyboard', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          CButton(
            autofocus: true,
            onPressed: () => taps++,
            child: const Text('Save'),
          ),
        ),
      );
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      await tester.pumpAndSettle();
      expect(taps, 2);
    });

    testWidgets('is described to screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(
          CButton.icon(
            onPressed: () {},
            semanticLabel: 'Add',
            icon: const SizedBox(),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('Add')),
        isSemantics(
          label: 'Add',
          isButton: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('takes a color change at once, without a tween', (
      tester,
    ) async {
      Widget button(CThemeData theme) => _app(
        CButton(onPressed: () {}, child: const Text('Save')),
        theme: theme,
      );
      await tester.pumpWidget(button(CThemeData.light()));
      await tester.pumpWidget(button(CThemeData.light(accent: _red)));
      expect(_fill(tester, find.byType(CButton)), isSameColorAs(_red));
    });

    testWidgets('grows with large text', (tester) async {
      await tester.pumpWidget(
        _app(
          CButton(onPressed: () {}, child: const Text('Save')),
          textScale: 3,
        ),
      );
      expect(tester.getSize(find.byType(CButton)).height, greaterThan(70));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('CSwitch and CCheckbox toggle, also from their label', (
    tester,
  ) async {
    var on = false;
    var checked = false;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CSwitch(
                value: on,
                onChanged: (value) => setState(() => on = value),
                label: const Text('Wifi'),
              ),
              CCheckbox(
                value: checked,
                onChanged: (value) => setState(() => checked = value),
                label: const Text('Agree'),
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Wifi'));
    await tester.tap(find.text('Agree'));
    await tester.pumpAndSettle();
    expect((on, checked), (true, true));

    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(
      tester.getSemantics(find.bySemanticsLabel('Wifi')),
      isSemantics(
        label: 'Wifi',
        hasToggledState: true,
        isToggled: true,
        hasTapAction: true,
      ),
    );
    expect(
      tester.getSemantics(find.bySemanticsLabel('Agree')),
      isSemantics(label: 'Agree', hasCheckedState: true, isChecked: true),
    );
    handle.dispose();
  });

  testWidgets('CRadioGroup selects by tap and arrow keys', (tester) async {
    String? value = 'a';
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => CRadioGroup<String>(
            value: value,
            onChanged: (next) => setState(() => value = next),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CRadio(value: 'a', label: Text('A')),
                CRadio(value: 'b', label: Text('B')),
                CRadio(value: 'c', label: Text('C'), enabled: false),
              ],
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('B'));
    await tester.pumpAndSettle();
    expect(value, 'b');

    await tester.tap(find.text('C'));
    await tester.pumpAndSettle();
    expect(value, 'b');

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
    await tester.pumpAndSettle();
    expect(value, 'a');
  });

  testWidgets('CTabs keeps the selected tab in view', (tester) async {
    var value = 18;
    late StateSetter set;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return SizedBox(
              width: 300,
              child: CTabs<int>(
                value: value,
                onChanged: (_) {},
                tabs: [
                  for (var i = 0; i < 20; i++)
                    CTab(value: i, child: Text('Tab $i')),
                ],
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    final row = tester.getRect(find.byType(CTabs<int>));
    void expectInView(String tab) {
      final rect = tester.getRect(find.text(tab));
      expect(rect.left, greaterThanOrEqualTo(row.left));
      expect(rect.right, lessThanOrEqualTo(row.right));
    }

    expectInView('Tab 18');
    set(() => value = 9);
    await tester.pumpAndSettle();
    expectInView('Tab 9');
  });

  testWidgets('CTabs selects a tab', (tester) async {
    var value = 1;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) => CTabs<int>(
            value: value,
            onChanged: (next) => setState(() => value = next),
            tabs: const [
              CTab(value: 1, child: Text('One')),
              CTab(value: 2, child: Text('Two')),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.text('Two'));
    await tester.pumpAndSettle();
    expect(value, 2);
  });

  testWidgets('CSlider drags, steps and flips in right-to-left', (
    tester,
  ) async {
    var value = .5;
    var direction = TextDirection.ltr;
    late StateSetter update;
    await tester.pumpWidget(
      _app(
        StatefulBuilder(
          builder: (context, setState) {
            update = setState;
            return Directionality(
              textDirection: direction,
              child: SizedBox(
                width: 228,
                child: CSlider(
                  value: value,
                  divisions: 10,
                  onChanged: (next) => setState(() => value = next),
                ),
              ),
            );
          },
        ),
      ),
    );
    final slider = find.byType(CSlider);
    final left = tester.getTopLeft(slider);
    await tester.tapAt(left + const Offset(14 + 160, 22));
    await tester.pumpAndSettle();
    expect(value, closeTo(.8, .001));

    update(() => direction = TextDirection.rtl);
    await tester.pump();
    await tester.tapAt(left + const Offset(14 + 160, 22));
    await tester.pumpAndSettle();
    expect(value, closeTo(.2, .001));

    final handle = tester.ensureSemantics();
    await tester.pump();
    expect(tester.getSemantics(slider), isSemantics(value: '20%'));
    tester.semantics.performAction(
      find.semantics.byValue('20%'),
      SemanticsAction.increase,
    );
    await tester.pump();
    expect(value, closeTo(.3, .001));
    handle.dispose();
  });

  testWidgets('CTextField takes input and shows errors', (tester) async {
    var text = '';
    await tester.pumpWidget(
      _app(
        CTextField(
          label: 'Email',
          placeholder: 'you@example.com',
          description: 'Never shared',
          error: 'Not a valid address',
          onChanged: (value) => text = value,
        ),
      ),
    );
    await tester.enterText(find.byType(CTextField), 'hello');
    await tester.pumpAndSettle();
    expect(text, 'hello');
    expect(find.text('Not a valid address'), findsOneWidget);
    expect(find.text('Never shared'), findsNothing);
  });

  testWidgets('showCDialog returns a result and can be dismissed', (
    tester,
  ) async {
    late BuildContext context;
    await tester.pumpWidget(
      _app(
        Builder(
          builder: (value) {
            context = value;
            return const SizedBox();
          },
        ),
      ),
    );
    Future<bool?> open() => showCDialog<bool>(
      context: context,
      builder: (context) => CDialog(
        title: const Text('Delete?'),
        actions: [
          CButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Yes'),
          ),
        ],
      ),
    );

    var result = open();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(await result, isTrue);

    result = open();
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(await result, isNull);
    expect(find.text('Delete?'), findsNothing);
  });

  testWidgets('one style reaches every button below, and no others', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            CButton(
              key: const ValueKey('outside'),
              onPressed: () {},
              child: const Text('A'),
            ),
            CTheme.override(
              (theme) => theme
                  .withStyle(const CButtonStyle(height: 70))
                  .withStyle(
                    const CButtonStyle(background: _red),
                    when: CButtonVariant.primary,
                  ),
              child: Column(
                children: [
                  CButton(
                    key: const ValueKey('primary'),
                    onPressed: () {},
                    child: const Text('B'),
                  ),
                  CButton(
                    key: const ValueKey('ghost'),
                    variant: CButtonVariant.ghost,
                    style: const CButtonStyle(height: 50),
                    onPressed: () {},
                    child: const Text('C'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
    double height(String key) =>
        tester.getSize(find.byKey(ValueKey(key))).height;
    expect(height('outside'), 48);
    expect(height('primary'), 70);
    expect(height('ghost'), 50);
    expect(
      _fill(tester, find.byKey(const ValueKey('primary'))),
      isSameColorAs(_red),
    );
    expect(_fill(tester, find.byKey(const ValueKey('ghost')))!.a, 0);
  });
}
