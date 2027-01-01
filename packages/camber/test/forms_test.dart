import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

void main() {
  for (final variant in CFieldVariant.values) {
    for (final size in CSize.values) {
      testWidgets(
        'field actions preserve ${variant.name} ${size.name} height',
        (tester) async {
          final height = switch (size) {
            CSize.sm => 40.0,
            CSize.md => 48.0,
            CSize.lg => 56.0,
          };
          await pumpPage(
            tester,
            Column(
              children: [
                CTextField(size: size, variant: variant),
                CTextField.password(size: size, variant: variant, label: null),
                CTextField.search(size: size, variant: variant),
                CTextField(size: size, variant: variant, clearable: true),
              ],
            ),
          );
          void checkHeights() {
            for (final field in find.byType(CTextField).evaluate()) {
              expect(field.size!.height, height);
            }
          }

          checkHeights();
          for (var i = 0; i < 4; i++) {
            await tester.enterText(find.byType(EditableText).at(i), 'Example');
          }
          await tester.pumpAndSettle();
          checkHeights();
        },
      );
    }
  }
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
              COtpField(validator: CValidators.required('Six digits please')),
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

    testWidgets('animates dynamic layout height and inherits theme motion', (
      tester,
    ) async {
      Widget build({
        String? error,
        String? description,
        int? maxLength,
        bool checkboxError = false,
      }) => Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: 240,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            spacing: 16,
            children: [
              CTextField(
                label: 'Email',
                description: description,
                error: error,
                maxLength: maxLength,
              ),
              CCheckbox(
                label: 'I agree',
                value: false,
                onChanged: (_) {},
                error: checkboxError ? 'Please agree to continue' : null,
              ),
              const CButton('Continue', onPressed: null),
            ],
          ),
        ),
      );

      double buttonTop() => tester.getTopLeft(find.text('Continue')).dy;
      double checkboxTop() => tester.getTopLeft(find.text('I agree')).dy;

      // 1. No error -> single-line error shifts siblings smoothly over frames.
      await pumpPage(tester, build());
      final initialCheckbox = checkboxTop();
      final initialButton = buttonTop();

      await pumpPage(tester, build(error: 'Enter a valid email'));
      await tester.pump(const Duration(milliseconds: 60));
      final midCheckbox = checkboxTop();
      await tester.pumpAndSettle();
      final oneLineCheckbox = checkboxTop();
      expect(midCheckbox, greaterThan(initialCheckbox));
      expect(midCheckbox, lessThan(oneLineCheckbox));

      // 2. Single-line error -> multi-line error dynamically grows further.
      const longError =
          'Enter a valid email address with a domain name that can receive '
          'mail';
      await pumpPage(tester, build(error: longError));
      await tester.pump(const Duration(milliseconds: 60));
      final growingCheckbox = checkboxTop();
      await tester.pumpAndSettle();
      final multiLineCheckbox = checkboxTop();
      expect(multiLineCheckbox, greaterThan(oneLineCheckbox));
      expect(growingCheckbox, greaterThan(oneLineCheckbox));
      expect(growingCheckbox, lessThan(multiLineCheckbox));
      expect(find.text('Enter a valid email'), findsNothing);
      expect(find.text(longError), findsOneWidget);

      // 3. Error -> description shrinks dynamically back to description height.
      await pumpPage(tester, build(description: 'We only use this for login.'));
      await tester.pump(const Duration(milliseconds: 60));
      final shrinkingCheckbox = checkboxTop();
      await tester.pumpAndSettle();
      final descCheckbox = checkboxTop();
      expect(shrinkingCheckbox, lessThan(multiLineCheckbox));
      expect(shrinkingCheckbox, greaterThan(descCheckbox));
      expect(find.text(longError), findsNothing);
      expect(find.text('We only use this for login.'), findsOneWidget);

      // 4. Checkbox ErrorBelow animates smoothly too.
      final beforeCheckErr = buttonTop();
      await pumpPage(
        tester,
        build(description: 'We only use this for login.', checkboxError: true),
      );
      await tester.pump(const Duration(milliseconds: 60));
      final midButton = buttonTop();
      await tester.pumpAndSettle();
      final withCheckErr = buttonTop();
      expect(midButton, greaterThan(beforeCheckErr));
      expect(midButton, lessThan(withCheckErr));

      // 5. Clearing all errors returns smoothly to exact baseline.
      await pumpPage(tester, build());
      await tester.pumpAndSettle();
      expect(checkboxTop(), closeTo(initialCheckbox, 0.1));
      expect(buttonTop(), closeTo(initialButton, 0.1));
      expect(find.text('Please agree to continue'), findsNothing);

      // 6. Counter + wrapping error expands and contracts cleanly.
      await pumpPage(tester, build(maxLength: 20));
      await tester.pumpAndSettle();
      final withCounter = checkboxTop();
      await pumpPage(tester, build(maxLength: 20, error: longError));
      await tester.pump(const Duration(milliseconds: 60));
      final midCounter = checkboxTop();
      await tester.pumpAndSettle();
      final withCounterAndLong = checkboxTop();
      expect(midCounter, greaterThan(withCounter));
      expect(midCounter, lessThan(withCounterAndLong));

      // 7. Mid-flight interruption (error -> clear -> re-appear) is clean.
      await pumpPage(tester, build());
      await tester.pumpAndSettle();
      await pumpPage(tester, build(error: 'Required'));
      await tester.pump(const Duration(milliseconds: 50));
      await pumpPage(tester, build());
      await tester.pump(const Duration(milliseconds: 50));
      await pumpPage(tester, build(error: 'Required'));
      await tester.pumpAndSettle();
      expect(find.text('Required'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('field error animation follows CMotion speed, none and RTL', (
      tester,
    ) async {
      Future<double> progressAfter(
        int ms, {
        CMotion motion = CMotion.standard,
        bool still = false,
        TextDirection direction = TextDirection.ltr,
      }) async {
        Widget field(String? error) => Directionality(
          textDirection: direction,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: 240,
              child: CTextField(label: 'Email', error: error),
            ),
          ),
        );
        final theme = CThemeData(motion: motion);
        await tester.pumpWidget(const SizedBox());
        await pumpPage(tester, field(null), theme: theme, still: still);
        final base = tester.getSize(find.byType(CTextField)).height;
        await pumpPage(
          tester,
          field('Enter a valid email'),
          theme: theme,
          still: still,
        );
        await tester.pump();
        if (ms > 0) await tester.pump(Duration(milliseconds: ms));
        final atMs = tester.getSize(find.byType(CTextField)).height;
        await tester.pumpAndSettle();
        final settled = tester.getSize(find.byType(CTextField)).height;
        return (atMs - base) / (settled - base);
      }

      final standard = await progressAfter(80);
      final fast = await progressAfter(80, motion: const CMotion(speed: 3));
      final slow = await progressAfter(80, motion: CMotion.calm);
      expect(fast, greaterThan(standard));
      expect(slow, lessThan(standard));
      expect(await progressAfter(0, motion: CMotion.none), 1);
      expect(await progressAfter(0, still: true), 1);
      expect(
        await progressAfter(80, direction: TextDirection.rtl),
        inExclusiveRange(0, 1),
      );
      expect(tester.takeException(), isNull);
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
