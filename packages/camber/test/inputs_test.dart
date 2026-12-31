import 'package:camber/camber.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

const List<COption<int>> options = [
  COption('Apple', value: 1),
  COption('Banana', value: 2),
  COption('Cherry', value: 3),
];

void main() {
  group('CCheckboxGroup', () {
    testWidgets('adds and removes options', (tester) async {
      var value = <int>{};
      await pumpPage(
        tester,
        Held<Set<int>>(
          const {2},
          (now, set) => CCheckboxGroup(
            label: 'Fruit',
            value: now,
            onChanged: (next) => set(value = next),
            options: const [
              COption('Apple', value: 1),
              COption('Banana', value: 2),
              COption('Cherry', value: 3, enabled: false),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Apple'));
      await tester.pumpAndSettle();
      expect(value, {1, 2});
      await tester.tap(find.text('Banana'));
      await tester.pumpAndSettle();
      expect(value, {1});
      await tester.tap(find.text('Cherry'), warnIfMissed: false);
      expect(value, {1});
    });

    testWidgets('has to have one in a form', (tester) async {
      final form = CFormController();
      var sent = 0;
      await pumpPage(
        tester,
        CForm(
          controller: form,
          onSubmit: () => sent++,
          child: CCheckboxGroup(
            value: const <int>{},
            onChanged: (_) {},
            validator: CValidators.required('Pick one'),
            options: options,
          ),
        ),
      );
      form.submit().ignore();
      await tester.pumpAndSettle();
      expect(find.text('Pick one'), findsOneWidget);
      expect(sent, 0);
    });

    testWidgets('fades once as a whole', (tester) async {
      await pumpPage(
        tester,
        const CCheckboxGroup(value: <int>{}, onChanged: null, options: options),
      );
      final faded = tester
          .widgetList<Opacity>(
            find.ancestor(
              of: find.text('Apple'),
              matching: find.byType(Opacity),
            ),
          )
          .where((it) => it.opacity < 1);
      expect(faded, hasLength(1));
    });
  });

  group('CForm', () {
    testWidgets('sends once while it is sending', (tester) async {
      final form = CFormController();
      var sent = 0;
      await pumpPage(
        tester,
        CForm(
          controller: form,
          onSubmit: () async {
            sent++;
            await Future<void>.delayed(const Duration(seconds: 1));
          },
          child: const CButton.submit('Send'),
        ),
      );
      form.submit().ignore();
      form.submit().ignore();
      await tester.pump(const Duration(milliseconds: 100));
      expect(form.isSubmitting, true);
      expect(sent, 1);
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();
      expect(form.isSubmitting, false);
    });

    test('validators leave empty text to required', () {
      expect(CValidators.email()(''), isNull);
      expect(CValidators.email()('nope'), isNotNull);
      expect(CValidators.minLength(3)(''), isNull);
      expect(CValidators.minLength(3)('ab'), isNotNull);
      expect(CValidators.maxLength(3)('abcd'), isNotNull);
      expect(CValidators.min(3)(2), isNotNull);
      expect(CValidators.max(3)(3), isNull);
      expect(
        CValidators.all([
          CValidators.required<String>('Needed'),
          CValidators.email(),
        ])(''),
        'Needed',
      );
    });
  });

  group('CTextField', () {
    testWidgets('fixed text, clearing and sizes', (tester) async {
      var cleared = 0;
      Widget field(CSize size) => Center(
        child: CTextField(
          initialValue: '20',
          prefixText: r'$',
          suffixText: 'per month',
          clearable: true,
          onCleared: () => cleared++,
          size: size,
        ),
      );
      await pumpPage(tester, field(.sm));
      final small = tester.getSize(find.byType(CTextField)).height;
      expect(find.text(r'$'), findsOneWidget);
      expect(find.text('per month'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Clear'));
      await tester.pump();
      expect(cleared, 1);
      await pumpPage(tester, field(.lg));
      await tester.pumpAndSettle();
      expect(
        tester.getSize(find.byType(CTextField)).height,
        greaterThan(small),
      );
    });

    testWidgets('a form reset brings back the first text', (tester) async {
      final form = CFormController();
      await pumpPage(
        tester,
        CForm(
          controller: form,
          onSubmit: () {},
          child: const CTextField(initialValue: 'Ana'),
        ),
      );
      await tester.enterText(find.byType(EditableText), 'Bo');
      form.reset();
      await tester.pump();
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).controller.text,
        'Ana',
      );
    });
  });

  group('CNumberField', () {
    testWidgets('can be empty', (tester) async {
      num? value = 5;
      await pumpPage(
        tester,
        Held<num?>(
          null,
          (now, set) => CNumberField<num>(
            value: now,
            onChanged: (next) => set(value = next),
            placeholder: 'How many',
            suffixText: 'kg',
          ),
        ),
      );
      expect(find.text('How many'), findsOneWidget);
      await tester.enterText(find.byType(EditableText), '12');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(value, 12);
    });

    testWidgets('a form sees what was just typed', (tester) async {
      final form = CFormController();
      num? value;
      num? sent;
      await pumpPage(
        tester,
        CForm(
          controller: form,
          onSubmit: () => sent = value,
          child: Held<num?>(
            1,
            (now, set) => CNumberField<num>(
              value: now,
              onChanged: (next) => set(value = next),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(EditableText), '42');
      form.submit().ignore();
      await tester.pumpAndSettle();
      expect(sent, 42);
    });
  });

  testWidgets('COtpField starts with a code and is read out', (tester) async {
    String? done;
    await pumpPage(
      tester,
      COtpField(
        length: 4,
        initialValue: '12',
        semanticLabel: 'Code from the text message',
        onCompleted: (code) => done = code,
      ),
    );
    expect(find.text('1'), findsOneWidget);
    expect(
      find.bySemanticsLabel(RegExp('Code from the text message')),
      findsWidgets,
    );
    await tester.enterText(find.byType(EditableText), '1234');
    await tester.pumpAndSettle();
    expect(done, '1234');
  });

  group('CSelect', () {
    testWidgets('builds its own options and filters its own way', (
      tester,
    ) async {
      await pumpPage(
        tester,
        CSelect<int>(
          value: 1,
          onChanged: (_) {},
          options: options,
          searchable: true,
          presentation: .menu,
          searchFilter: (option, query) => option.label.endsWith(query),
          optionBuilder: (_, option) => Text('* ${option.label}'),
          selectedBuilder: (_, chosen) => Text('= ${chosen.single.label}'),
        ),
      );
      await tester.tap(find.text('= Apple'));
      await tester.pumpAndSettle();
      expect(find.text('* Banana'), findsOneWidget);
      await tester.enterText(find.byType(EditableText).last, 'rry');
      await tester.pumpAndSettle();
      expect(find.text('* Banana'), findsNothing);
      expect(find.text('* Cherry'), findsOneWidget);
    });

    testWidgets('many choices become a count', (tester) async {
      await pumpPage(
        tester,
        CSelect.multiple(
          value: const {1, 2, 3},
          onChanged: (_) {},
          options: options,
          maxVisibleTags: 1,
        ),
      );
      expect(find.text('Apple'), findsOneWidget);
      expect(find.text('Cherry'), findsNothing);
      expect(find.textContaining('2'), findsOneWidget);
    });
  });

  testWidgets('CAutocomplete waits, says when nothing fits, and clears', (
    tester,
  ) async {
    final searches = <String>[];
    await pumpPage(
      tester,
      CAutocomplete<int>(
        clearable: true,
        debounce: const Duration(milliseconds: 400),
        onSelected: (_) {},
        onSearch: (query) async {
          searches.add(query);
          return [
            for (final option in options)
              if (option.label.startsWith(query)) option,
          ];
        },
      ),
    );
    await tester.enterText(find.byType(EditableText), 'A');
    await tester.pump(const Duration(milliseconds: 100));
    await tester.enterText(find.byType(EditableText), 'Ap');
    await tester.pump(const Duration(milliseconds: 200));
    expect(searches, isEmpty);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
    expect(searches, ['Ap']);
    expect(find.text('Apple'), findsOneWidget);
    await tester.enterText(find.byType(EditableText), 'Zz');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    expect(find.text('No results'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Clear'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      '',
    );
  });

  group('Dates and times', () {
    testWidgets('a calendar shows the month and days it is told to', (
      tester,
    ) async {
      final months = <DateTime>[];
      await pumpPage(
        tester,
        Center(
          child: CCalendar(
            value: null,
            onChanged: (_) {},
            displayedMonth: DateTime(2024, 2),
            onMonthChanged: months.add,
            dayBuilder: (_, day, number) =>
                day.day == 29 ? const Text('Leap') : number,
          ),
        ),
      );
      expect(find.text('Leap'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pumpAndSettle();
      expect(months.single.month, 3);
    });

    testWidgets('a date field writes dates its own way', (tester) async {
      await pumpPage(
        tester,
        CDateField(
          value: DateTime(2024, 2, 29),
          onChanged: (_) {},
          format: (date) => 'Day ${date.day}',
        ),
      );
      expect(find.text('Day 29'), findsOneWidget);
    });

    testWidgets('a time field can use either clock', (tester) async {
      for (final (use24, text) in [(true, '15:05'), (false, '3:05')]) {
        await pumpPage(
          tester,
          CTimeField(
            value: const CTime(15, 5),
            onChanged: (_) {},
            use24HourFormat: use24,
          ),
        );
        expect(find.textContaining(text), findsOneWidget);
      }
    });

    testWidgets('a time picker lands without moving when asked', (
      tester,
    ) async {
      CTime? value;
      await pumpPage(
        tester,
        Center(
          child: CTimePicker(
            value: const CTime(9),
            onChanged: (next) => value = next,
          ),
        ),
        still: true,
      );
      await tester.drag(
        find.byType(ListWheelScrollView).first,
        const Offset(0, -90),
      );
      await tester.pumpAndSettle();
      expect(value, isNotNull);
      expect(tester.takeException(), isNull);
    });
  });

  group('CSlider', () {
    testWidgets('Home, End and Page keys', (tester) async {
      final log = <double>[];
      await pumpPage(
        tester,
        Held<double>(
          50,
          (value, set) => CSlider(
            value: value,
            max: 100,
            divisions: 100,
            onChanged: (next) {
              log.add(next);
              set(next);
            },
          ),
        ),
      );
      Future<void> press(LogicalKeyboardKey key) async {
        await tester.sendKeyEvent(key);
        await tester.pumpAndSettle();
      }

      await press(.tab);
      await press(.end);
      await press(.home);
      await press(.pageUp);
      expect(log.take(2), [100, 0]);
      expect(log.last, greaterThan(1));
    });

    testWidgets('tells when it starts, and what is wrong', (tester) async {
      final starts = <double>[];
      await pumpPage(
        tester,
        Center(
          child: CSlider(
            value: .5,
            onChanged: (_) {},
            onChangeStart: starts.add,
            error: 'Too loud',
          ),
        ),
      );
      expect(find.text('Too loud'), findsOneWidget);
      await tester.drag(find.byType(CSlider), const Offset(60, 0));
      await tester.pumpAndSettle();
      expect(starts, hasLength(1));
    });

    testWidgets('two thumbs in one place can be pulled apart', (tester) async {
      for (final by in [-120.0, 120.0]) {
        (double, double)? value;
        await pumpPage(
          tester,
          Center(
            child: Held<(double, double)>(
              (.5, .5),
              key: ValueKey(by),
              (now, set) => CSlider.range(
                value: now,
                onChanged: (next) => set(value = next),
              ),
            ),
          ),
        );
        await tester.dragFrom(
          tester.getCenter(find.byType(CSlider)),
          Offset(by, 0),
        );
        await tester.pumpAndSettle();
        expect(by < 0 ? value!.$1 < .4 : value!.$2 > .6, true, reason: '$by');
      }
    });
  });

  testWidgets('CToggleGroup.single turns off what it turned on', (
    tester,
  ) async {
    final log = <int?>[];
    await pumpPage(
      tester,
      Held<int?>(
        1,
        (value, set) => CToggleGroup.single(
          value: value,
          options: options,
          onChanged: (next) {
            log.add(next);
            set(next);
          },
        ),
      ),
    );
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Banana'));
    await tester.pumpAndSettle();
    expect(log, [2, null]);
  });

  testWidgets('controls can come last, be custom or next to each other', (
    tester,
  ) async {
    var on = false;
    await pumpPage(
      tester,
      Column(
        children: [
          CCheckbox(
            value: false,
            onChanged: (_) {},
            label: 'Box',
            controlLast: true,
          ),
          CSwitch.custom(
            value: false,
            onChanged: (value) => on = value,
            child: const Text('Custom'),
          ),
          CRadioGroup(
            value: 1,
            onChanged: (_) {},
            options: options,
            axis: .horizontal,
          ),
        ],
      ),
    );
    expect(
      tester.getCenter(find.text('Apple')).dy,
      tester.getCenter(find.text('Banana')).dy,
    );
    await tester.tap(find.text('Custom'));
    expect(on, true);
  });
}
