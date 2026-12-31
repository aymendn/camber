import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  group('a button with async work', () {
    testWidgets('shows progress, runs once, and reports errors', (
      tester,
    ) async {
      final done = Completer<void>();
      var calls = 0;
      await pumpPage(
        tester,
        Center(
          child: CButton(
            'Pay',
            onPressed: () {
              calls++;
              return done.future;
            },
          ),
        ),
      );
      final width = tester.getSize(find.byType(CButton)).width;
      final press = tester.widget<CPressable>(find.byType(CPressable));
      press.onPressed!();
      press.onPressed!();
      await tester.pump();
      expect(calls, 1);
      expect(find.byType(CSpinner), findsOneWidget);
      expect(tester.getSize(find.byType(CButton)).width, width);
      await tester.tap(find.byType(CButton));
      expect(calls, 1);
      done.completeError(StateError('declined'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isStateError);
      expect(find.byType(CSpinner), findsNothing);
    });
  });

  group('CForm', () {
    testWidgets('waits for the first try, then keeps up', (tester) async {
      var email = '';
      var agreed = false;
      String? plan;
      var submitted = 0;
      final form = CFormController();
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) => CForm(
            controller: form,
            onSubmit: () => submitted++,
            child: CScaffold(
              title: 'Join',
              children: [
                CTextField(
                  label: 'Email',
                  validator: CValidators.all([
                    CValidators.required('Fill in your email'),
                    CValidators.email(),
                  ]),
                  onChanged: (value) => email = value,
                ),
                CRadioGroup(
                  label: 'Plan',
                  value: plan,
                  onChanged: (value) => setState(() => plan = value),
                  validator: CValidators.required('Choose a plan'),
                  options: const [
                    COption('Free', value: 'free'),
                    COption('Pro', value: 'pro'),
                  ],
                ),
                CCheckbox(
                  label: 'I agree',
                  value: agreed,
                  onChanged: (value) => setState(() => agreed = value),
                  validator: CValidators.required('Please agree'),
                ),
                const CButton.submit('Go'),
              ],
            ),
          ),
        ),
      );
      expect(find.text('Fill in your email'), findsNothing);
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect(submitted, 0);
      for (final error in [
        'Fill in your email',
        'Choose a plan',
        'Please agree',
      ]) {
        expect(find.text(error), findsOneWidget, reason: error);
      }
      // The first problem has the keyboard.
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).focusNode,
        FocusManager.instance.primaryFocus,
      );
      await tester.enterText(find.byType(EditableText), 'me');
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), 'me@example.com');
      await tester.tap(find.text('Pro'));
      await tester.tap(find.text('I agree'));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email'), findsNothing);
      expect(find.text('Choose a plan'), findsNothing);
      expect(find.text('Please agree'), findsNothing);
      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();
      expect((submitted, email, plan), (1, 'me@example.com', 'pro'));

      form.reset();
      await tester.pumpAndSettle();
      expect(find.text('Fill in your email'), findsNothing);
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        isEmpty,
      );
    });

    testWidgets('numbers, codes and dates take part too', (tester) async {
      final form = CFormController();
      await pumpPage(
        tester,
        CForm(
          controller: form,
          onSubmit: () {},
          child: CScaffold(
            children: [
              CNumberField(
                value: 1,
                onChanged: (_) {},
                validator: (value) => value! < 2 ? 'At least two' : null,
              ),
              COtpField(
                validator: CValidators.minLength(6, 'Six digits please'),
              ),
              CDateField(
                value: null,
                onChanged: (_) {},
                validator: CValidators.required('Pick a day'),
              ),
              CSelect<int>.multiple(
                value: const {},
                onChanged: (_) {},
                validator: CValidators.required('Pick some'),
                options: const [COption('One', value: 1)],
              ),
            ],
          ),
        ),
      );
      expect(form.validate(), isFalse);
      await tester.pumpAndSettle();
      for (final error in [
        'At least two',
        'Six digits please',
        'Pick a day',
        'Pick some',
      ]) {
        expect(find.text(error), findsOneWidget, reason: error);
      }
    });
  });

  group('CTextField', () {
    testWidgets('a password can be shown', (tester) async {
      await pumpPage(tester, const Center(child: CTextField.password()));
      bool hidden() =>
          tester.widget<EditableText>(find.byType(EditableText)).obscureText;
      expect(hidden(), isTrue);
      await tester.tap(find.bySemanticsLabel('Show password'));
      await tester.pumpAndSettle();
      expect(hidden(), isFalse);
      expect(find.bySemanticsLabel('Hide password'), findsOneWidget);
    });

    testWidgets('a search can be cleared', (tester) async {
      final changes = <String>[];
      await pumpPage(
        tester,
        Center(child: CTextField.search(onChanged: changes.add)),
      );
      expect(find.bySemanticsLabel('Clear'), findsNothing);
      await tester.enterText(find.byType(EditableText), 'milk');
      await tester.pump();
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(changes, ['milk', '']);
      expect(find.bySemanticsLabel('Clear'), findsNothing);
    });
  });

  group('CSelect', () {
    testWidgets('takes several, up to a limit', (tester) async {
      var chosen = {1};
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: CSelect.multiple(
              value: chosen,
              max: 2,
              onChanged: (value) => setState(() => chosen = value),
              onCleared: () => setState(() => chosen = {}),
              options: [
                for (var i = 1; i < 5; i++) COption('Item $i', value: i),
              ],
            ),
          ),
        ),
        size: const Size(800, 800),
      );
      await tester.tap(find.text('Item 1'));
      await tester.pumpAndSettle();
      for (final item in ['Item 3', 'Item 4']) {
        await tester.tap(find.text(item).last, warnIfMissed: false);
        await tester.pumpAndSettle();
      }
      expect(chosen, {1, 3});
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Item 3'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pumpAndSettle();
      expect(chosen, isEmpty);
    });

    testWidgets('searches elsewhere, and drops answers that come late', (
      tester,
    ) async {
      final answers = <String, Completer<List<COption<int>>>>{};
      int? value;
      await pumpPage(
        tester,
        StatefulBuilder(
          builder: (context, setState) => Align(
            alignment: Alignment.topCenter,
            child: CSelect<int>(
              placeholder: 'City',
              value: value,
              options: const [],
              onSearch: (query) =>
                  (answers[query] = Completer<List<COption<int>>>()).future,
              onChanged: (next) => setState(() => value = next),
            ),
          ),
        ),
        size: const Size(800, 800),
      );
      await tester.tap(find.text('City'));
      await tester.pump(const Duration(seconds: 1));
      answers['']!.complete(const [COption('Anywhere', value: 0)]);
      await tester.pumpAndSettle();
      expect(find.text('Anywhere'), findsOneWidget);

      await tester.enterText(find.byType(EditableText), 'pa');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(find.byType(EditableText), 'paris');
      await tester.pump(const Duration(milliseconds: 300));
      answers['paris']!.complete(const [COption('Paris', value: 2)]);
      await tester.pump();
      answers['pa']!.complete(const [COption('Palermo', value: 1)]);
      await tester.pumpAndSettle();
      expect(find.text('Palermo'), findsNothing);
      await tester.tap(find.text('Paris'));
      await tester.pumpAndSettle();
      expect(value, 2);
      // Still knows its name, although it is in no list anymore.
      expect(find.text('Paris'), findsOneWidget);
    });
  });

  testWidgets('a range slider moves the nearest knob, and stops at the other', (
    tester,
  ) async {
    var value = (.2, .8);
    (double, double)? ended;
    await pumpPage(
      tester,
      Center(
        child: StatefulBuilder(
          builder: (context, setState) => SizedBox(
            width: 228,
            child: CSlider.range(
              label: 'Price',
              value: value,
              divisions: 10,
              format: (value) => '${(value * 10).round()} €',
              onChanged: (next) => setState(() => value = next),
              onChangeEnd: (range) => ended = range,
            ),
          ),
        ),
      ),
    );
    expect(find.text('2 € – 8 €'), findsOneWidget);
    expect(find.semantics.byValue('2 €'), findsOne);
    final track = tester.getRect(
      find
          .descendant(
            of: find.byType(CSlider),
            matching: find.byType(LayoutBuilder),
          )
          .first,
    );
    Offset at(double fraction) =>
        track.centerLeft + Offset(14 + 200 * fraction, 0);
    await tester.tapAt(at(.3));
    await tester.pumpAndSettle();
    expect(value.$1, closeTo(.3, .001));
    expect(value.$2, closeTo(.8, .001));
    await tester.dragFrom(at(.8), const Offset(-190, 0));
    await tester.pumpAndSettle();
    expect(value.$1, closeTo(.3, .001));
    expect(value.$2, closeTo(.3, .001));
    expect(ended, value);
    tester.semantics.performAction(
      find.semantics.byValue('3 €').last,
      SemanticsAction.increase,
    );
    await tester.pumpAndSettle();
    expect(value.$2, closeTo(.4, .001));
  });

  testWidgets('CDialog.confirm answers yes or no', (tester) async {
    await pumpPage(tester, const SizedBox());
    Future<bool> ask() => CDialog.confirm(
      page,
      title: 'Delete it?',
      confirm: 'Delete',
      color: .danger,
    );
    var answer = ask();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(await answer, isTrue);
    answer = ask();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(await answer, isFalse);
  });

  testWidgets('a chip can be pressed, chosen and removed', (tester) async {
    final calls = <String>[];
    await pumpPage(
      tester,
      Center(
        child: CChip(
          'Vegan',
          selected: true,
          onPressed: () => calls.add('press'),
          onRemoved: () => calls.add('remove'),
        ),
      ),
    );
    await tester.tap(find.text('Vegan'));
    await tester.tap(find.bySemanticsLabel(RegExp('Remove')));
    await tester.pumpAndSettle();
    expect(calls, ['press', 'remove']);
  });
}
