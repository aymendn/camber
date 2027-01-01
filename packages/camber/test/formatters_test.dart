import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support.dart';

/// A value from text with a `|` for the cursor, or two around a selection.
TextEditingValue at(String marked) {
  final start = marked.indexOf('|');
  final end = marked.lastIndexOf('|');
  return TextEditingValue(
    text: marked.replaceAll('|', ''),
    selection: TextSelection(
      baseOffset: start,
      extentOffset: end == start ? start : end - 1,
    ),
  );
}

String show(TextEditingValue value) {
  expect(value.selection.isCollapsed, isTrue);
  final offset = value.selection.baseOffset;
  return '${value.text.substring(0, offset)}|${value.text.substring(offset)}';
}

/// Edits the way the system does, then lets the formatter answer.
extension on TextInputFormatter {
  String _replace(TextEditingValue old, int start, int end, String text) =>
      show(
        formatEditUpdate(
          old,
          TextEditingValue(
            text: old.text.replaceRange(start, end, text),
            selection: TextSelection.collapsed(offset: start + text.length),
          ),
        ),
      );

  String insert(String from, String text) {
    final old = at(from);
    return _replace(old, old.selection.start, old.selection.end, text);
  }

  String type(String from, String keys) => keys.split('').fold(from, insert);

  String backspace(String from) {
    final old = at(from);
    final (:start, :end) = (start: old.selection.start, end: old.selection.end);
    return _replace(old, start == end ? start - 1 : start, end, '');
  }

  String delete(String from) {
    final old = at(from);
    return _replace(old, old.selection.start, old.selection.start + 1, '');
  }
}

void main() {
  group('CMaskFormatter', () {
    const phone = CMaskFormatter.usPhone();
    const card = CMaskFormatter.card();
    const expiry = CMaskFormatter.expiry();

    test('adds the pattern while typing', () {
      expect(phone.type('|', '555'), '(555|');
      expect(phone.type('|', '5551'), '(555) 1|');
      expect(phone.type('|', '555a123-4567'), '(555) 123-4567|');
      expect(card.type('|', '4242424242424242'), '4242 4242 4242 4242|');
    });

    test('ignores what does not fit, and keeps the selection', () {
      expect(phone.insert('(555|', 'x'), '(555|');
      expect(phone.insert('(5|55) 123-4567', '9'), '(5|55) 123-4567');
      final selected = at('|(555|');
      expect(phone.formatEditUpdate(selected, at('x|')), selected);
    });

    test('keeps the cursor when editing in the middle', () {
      expect(phone.insert('(5|55) 12', '9'), '(59|5) 512');
      expect(phone.insert('(555|) 12', '9'), '(555) 9|12');
      expect(phone.insert('|(555) 12', '9'), '(9|55) 512');
      expect(phone.backspace('(55|5) 123'), '(5|51) 23');
      expect(phone.backspace('(|5|55) 123'), '(|551) 23');
    });

    test('deletes through what the pattern added', () {
      expect(phone.backspace('(555) |123'), '(55|1) 23');
      expect(phone.backspace('(555) 1|'), '(555|');
      expect(phone.delete('(555|) 123'), '(555|) 23');
      expect(phone.backspace('(5|'), '|');
      expect(phone.backspace('(|555'), '(|555');
      expect(phone.backspace('|(555) 123|'), '|');
      // From the end to nothing, without getting stuck.
      var text = '(555) 123-4567|';
      for (var i = 0; i < 10; i++) {
        text = phone.backspace(text);
      }
      expect(text, '|');
    });

    test('replaces a selection', () {
      expect(phone.insert('(5|55) 1|23', '9'), '(59|2) 3');
      expect(phone.insert('|(555) 123-4567|', '8'), '(8|');
    });

    test('takes a pasted number in any form', () {
      for (final text in [
        '5551234567',
        '555.123.4567',
        '(555) 123-4567',
        '+1 555 123 4567',
        '1-555-123-4567',
        '٥٥٥١٢٣٤٥٦٧',
      ]) {
        expect(phone.insert('|', text), '(555) 123-4567|', reason: text);
      }
      expect(phone.insert('(555) |', '123456789'), '(555) 123-4567|');
    });

    test('groups American Express its own way', () {
      expect(card.type('|', '378282246310005'), '3782 822463 10005|');
      expect(card.isComplete('3782 822463 10005'), isTrue);
      expect(card.isComplete('4782 8224 6310 005'), isFalse);
      // Another first digit changes the groups.
      expect(card.insert('|3|782 822463 10005', '4'), '4|782 8224 6310 005');
    });

    test('completes the month of an expiry date', () {
      expect(expiry.type('|', '928'), '09/28|');
      expect(expiry.type('|', '9/28'), '09/28|');
      expect(expiry.type('|', '1/28'), '01/28|');
      expect(expiry.type('|', '1228'), '12/28|');
      expect(expiry.insert('|', '09/2028'), '09/28|');
      expect(expiry.insert('|', '9/28'), '09/28|');
      expect(expiry.backspace('09|'), '0|');
    });

    test('supports letters, text around and escapes', () {
      const plate = CMaskFormatter('AA-##*');
      expect(plate.type('|', '1a2b34é'), 'ab-34é|');
      const country = CMaskFormatter('+7 (###) ##');
      expect(country.type('|', '701'), '+7 (701|');
      expect(country.insert('|', '+7 701 23'), '+7 (701) 23|');
      const escaped = CMaskFormatter(r'\A\#-## kg');
      expect(escaped.type('|', '12'), 'A#-12 kg|');
      expect(escaped.backspace('A#-12 kg|'), 'A#-1|');
      expect(escaped.unmask('A#-12 kg'), '12');
    });

    test('formats, unmasks and tells whether it is complete', () {
      expect(phone.format('5551234567'), '(555) 123-4567');
      expect(phone.format(''), '');
      expect(phone.unmask('(555) 12'), '55512');
      expect(phone.unmask('555-12'), '55512');
      expect(phone.isComplete('(555) 123-456'), isFalse);
      expect(phone.isComplete('(555) 123-4567'), isTrue);
    });

    test('takes over text that was set without the pattern', () {
      expect(phone.insert('5551|234', '9'), '(555) 19|2-34');
    });
  });

  group('CCurrencyFormatter', () {
    const money = CCurrencyFormatter();
    const euro = CCurrencyFormatter(groupSeparator: '.', decimalSeparator: ',');

    test('groups while typing', () {
      expect(money.type('|', '1234567'), '1,234,567|');
      expect(money.type('|', '1234.567'), '1,234.56|');
      expect(money.type('|', '1,5'), '1.5|');
      expect(money.type('|', '.5'), '0.5|');
      expect(money.type('|', '007'), '7|');
      expect(money.type('|', 'a1.2.3-'), '1.23|');
      expect(euro.type('|', '1234.5'), '1.234,5|');
    });

    test('keeps the cursor when editing in the middle', () {
      expect(money.insert('1|,234', '9'), '19|,234');
      expect(money.insert('12|3', '9'), '1,29|3');
      expect(money.backspace('1,2|34'), '1|34');
      expect(money.backspace('1,|234'), '|234');
      expect(money.delete('1|,234'), '1|34');
      expect(money.insert('1.|50', '9'), '1.9|5');
      expect(money.insert('12|34', '.'), '12.|34');
    });

    test('lets the first digit be replaced', () {
      expect(money.backspace('1|,000'), '|000');
      expect(money.insert('|000', '2'), '2|,000');
      expect(money.backspace('1|.50'), '|.50');
      expect(money.insert('|.50', '2'), '2|.50');
    });

    test('can be emptied', () {
      expect(money.backspace('5|'), '|');
      expect(money.backspace('|1,234.50|'), '|');
      expect(money.backspace('0|.'), '|');
    });

    test('reads a pasted amount in any form', () {
      for (final (text, result) in [
        ('1234.5', '1,234.5|'),
        ('1,234.56', '1,234.56|'),
        ('1.234,56', '1,234.56|'),
        ('1,234', '1,234|'),
        ('1,234,567', '1,234,567|'),
        ('12,50', '12.50|'),
        ('Rs. 500', '500|'),
        (r'$ 1 234.5', '1,234.5|'),
        ('1’234.50', '1,234.50|'),
        ('.5', '0.5|'),
        ('٥٠٠', '500|'),
      ]) {
        expect(money.insert('|', text), result, reason: text);
      }
      expect(euro.insert('|', '1.234'), '1.234|');
      expect(euro.insert('|', '1,234.56'), '1.234,56|');
      expect(money.insert('12|', 'abc'), '12|');
    });

    test('works without decimals', () {
      const yen = CCurrencyFormatter(decimals: 0);
      expect(yen.type('|', '12.34'), '1,234|');
      expect(yen.insert('|', '1234.56'), '1,234|');
      expect(yen.insert('12|34', '.'), '12|34');
      expect(yen.format(1234.4), '1,234');
    });

    test('only goes below zero when allowed', () {
      const balance = CCurrencyFormatter(allowNegative: true);
      expect(balance.type('|', '-1234'), '-1,234|');
      expect(balance.insert('|1,234', '-'), '-|1,234');
      expect(balance.insert('|-1,234', '5'), '-5|1,234');
      expect(balance.insert('1|', '-'), '1|');
      expect(balance.backspace('-|12'), '|12');
      expect(balance.parse('-1,234.5'), -1234.5);
      expect(balance.parse('-'), isNull);
      expect(money.type('|', '-5'), '5|');
    });

    test('stops before a double loses digits', () {
      const most = '9,999,999,999,999|';
      expect(money.type('|', '9999999999999'), most);
      expect(money.insert(most, '9'), most);
      expect(money.type(most, '.99'), '9,999,999,999,999.99|');
      expect(money.parse('9,999,999,999,999.99'), 9999999999999.99);
      expect(money.backspace('9,999,999,999,999.|99'), '9,999,999,999,999.|99');
    });

    test('formats and parses', () {
      expect(money.format(1234567.891), '1,234,567.89');
      expect(money.format(1250), '1,250.00');
      expect(money.format(-5), '-5.00');
      expect(euro.format(1234.5), '1.234,50');
      expect(money.parse('1,234.'), 1234);
      expect(money.parse('.5'), .5);
      expect(money.parse(''), isNull);
      expect(euro.parse('1.234,50'), 1234.5);
    });
  });

  testWidgets('a field formats and picks the keyboard', (tester) async {
    const money = CCurrencyFormatter();
    String? text;
    await pumpPage(
      tester,
      Column(
        children: [
          CTextField(
            inputFormatters: const [money],
            onChanged: (value) => text = value,
          ),
          const CTextField(inputFormatters: [CMaskFormatter.card()]),
          const CTextField(inputFormatters: [CMaskFormatter('AA##')]),
          const CTextField(
            keyboardType: TextInputType.phone,
            inputFormatters: [CMaskFormatter.usPhone()],
          ),
        ],
      ),
    );
    await tester.enterText(find.byType(EditableText).first, '1234.5');
    expect(text, '1,234.5');
    expect(
      tester
          .widgetList<EditableText>(find.byType(EditableText))
          .map((field) => field.keyboardType),
      [
        const TextInputType.numberWithOptions(decimal: true),
        TextInputType.number,
        TextInputType.text,
        TextInputType.phone,
      ],
    );
  });
}
