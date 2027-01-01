import 'dart:math' as math;

import 'package:flutter/services.dart';

/// Writes text in a fixed pattern while the user types, such as a phone or
/// card number.
///
/// ```dart
/// CTextField(
///   label: 'Card number',
///   inputFormatters: const [CMaskFormatter.card()],
/// )
/// ```
///
/// Use your own pattern for anything else. `#` is a digit, `A` a letter and `*`
/// either one. Everything else is added by itself. Put a backslash before one
/// of these to add it as it is.
///
/// ```dart
/// const iban = CMaskFormatter('AA## #### #### ####');
/// iban.format('NL12345678901234'); // NL12 3456 7890 1234
/// iban.unmask('NL12 3456');        // NL123456
/// iban.isComplete('NL12 3456');    // false
/// ```
///
/// It keeps nothing between edits, so it can be const and shared by fields.
class CMaskFormatter extends TextInputFormatter {
  /// Creates a formatter for a pattern, such as `##-##-##`.
  const new(this.mask) : _kind = _MaskKind.plain;

  /// A payment card in groups of four, or the way American Express does it.
  const new card() : mask = '#### #### #### ####', _kind = _MaskKind.card;

  /// The month and year a card expires, such as `09/28`. Typing `9` is enough
  /// for September.
  const new expiry() : mask = '##/##', _kind = _MaskKind.expiry;

  /// A phone number in the United States or Canada, such as `(555) 123-4567`.
  ///
  /// Leaves out the country code of a pasted number.
  const new usPhone() : mask = '(###) ###-####', _kind = _MaskKind.usPhone;

  static const _amex = '#### ###### #####';

  /// The pattern. `#` is a digit, `A` a letter and `*` either one.
  final String mask;

  final _MaskKind _kind;

  /// The keyboard for this pattern. A `CTextField` picks it by itself.
  TextInputType get keyboardType =>
      _Mask(mask).slots.every((slot) => slot == '#')
      ? TextInputType.number
      : TextInputType.text;

  /// Puts plain text in the pattern, for the text a field starts with.
  String format(String text) => formatEditUpdate(
    TextEditingValue.empty,
    TextEditingValue(text: text),
  ).text;

  /// Only what the user typed, without what the pattern adds.
  String unmask(String text) {
    final mask = _maskFor(text);
    return mask.read(text) ?? mask.clean(text);
  }

  /// Whether every place in the pattern is filled.
  bool isComplete(String text) =>
      unmask(text).length == _maskFor(text).slots.length;

  _Mask _maskFor(String text) => _Mask(
    _kind == _MaskKind.card &&
            _amexStart.hasMatch(_toAscii(text).replaceAll(_notDigit, ''))
        ? _amex
        : mask,
  );

  /// Reads what was pasted or filled in, perhaps with a country code.
  String _pasted(String text) {
    final mask = _maskFor(text);
    if (mask.read(text) case final typed?) return typed;
    final typed = mask.clean(text);
    if (_kind == _MaskKind.expiry) {
      // Also takes a year in full.
      final date = _date.firstMatch(_toAscii(text).trim());
      return date == null ? typed : '${date[1]!.padLeft(2, '0')}${date[2]}';
    }
    final prefix =
        (_kind == _MaskKind.usPhone ? '1' : '') + mask.clean(mask.prefix);
    final drop =
        prefix.isNotEmpty &&
        typed.startsWith(prefix) &&
        (text.trimLeft().startsWith('+') || typed.length > mask.slots.length);
    return drop ? typed.substring(prefix.length) : typed;
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == newValue.text) return newValue;
    final old = oldValue.text;
    final was = _maskFor(old);
    String before;
    String inserted;
    String after;
    if (was.read(old) != null) {
      final edit = _Edit(oldValue, newValue);
      before = was.typedIn(old, 0, edit.start);
      after = was.typedIn(old, edit.end, old.length);
      final removed = was.typedIn(old, edit.start, edit.end);
      if (edit.inserted.isEmpty) {
        inserted = '';
        // Only what the pattern added, so take the character next to it.
        if (removed.isEmpty) (before, after) = edit.deleteNext(before, after);
      } else {
        inserted = before.isEmpty && after.isEmpty && edit.inserted.length > 1
            ? _pasted(edit.inserted)
            : was.clean(edit.inserted);
        if (_kind == _MaskKind.expiry && after.isEmpty) {
          if (before.isEmpty && inserted.startsWith(RegExp('[2-9]'))) {
            inserted = '0$inserted';
          } else if (before == '1' && edit.inserted == '/') {
            (before, inserted) = ('', '01');
          }
        }
        if (inserted.isEmpty) return oldValue;
      }
    } else {
      // The text was set from outside, without the pattern.
      final cursor = _cursorOf(newValue);
      before = was.clean(newValue.text.substring(0, cursor));
      inserted = '';
      after = was.clean(newValue.text.substring(cursor));
    }
    return _maskFor('$before$inserted$after').write(before, inserted, after);
  }
}

enum _MaskKind { plain, card, expiry, usPhone }

final _date = RegExp(r'^(\d{1,2})\D+(?:\d{2})?(\d{2})$');
final _amexStart = RegExp('^3[47]');
final _notDigit = RegExp('[^0-9]');
final _letter = RegExp(r'^\p{L}$', unicode: true);

/// A pattern, split in places to fill and the text around them.
class _Mask {
  new(String mask) {
    for (var i = 0; i < mask.length; i++) {
      final char = mask[i];
      if (char == r'\' && i + 1 < mask.length) {
        _parts.add((char: mask[++i], slot: false));
      } else {
        _parts.add((char: char, slot: '#A*'.contains(char)));
      }
    }
  }

  final _parts = <({String char, bool slot})>[];

  late final List<String> slots = [
    for (final part in _parts)
      if (part.slot) part.char,
  ];

  /// What comes before the first place.
  String get prefix =>
      _parts.takeWhile((part) => !part.slot).map((part) => part.char).join();

  static bool _accepts(String slot, String char) => switch (slot) {
    '#' => _isDigit(char),
    'A' => _letter.hasMatch(char),
    _ => _isDigit(char) || _letter.hasMatch(char),
  };

  /// What was typed in [text], or null if that doesn't follow the pattern.
  String? read(String text) {
    if (text.length > _parts.length) return null;
    for (var i = 0; i < text.length; i++) {
      final (:char, :slot) = _parts[i];
      if (slot ? !_accepts(char, text[i]) : char != text[i]) return null;
    }
    return typedIn(text, 0, text.length);
  }

  /// What was typed in a part of [text], which follows the pattern.
  String typedIn(String text, int start, int end) => [
    for (var i = start; i < end; i++)
      if (_parts[i].slot) text[i],
  ].join();

  /// The characters of [text] that fit somewhere in the pattern.
  String clean(String text) {
    final ascii = _toAscii(text);
    final kinds = slots.toSet();
    return [
      for (var i = 0; i < ascii.length; i++)
        if (kinds.any((slot) => _accepts(slot, ascii[i]))) ascii[i],
    ].join();
  }

  /// Fills the pattern, with the cursor behind [inserted].
  TextEditingValue write(String before, String inserted, String after) {
    final typed = <String>[];
    void add(String text, int limit) {
      for (var i = 0; i < text.length && typed.length < limit; i++) {
        if (_accepts(slots[typed.length], text[i])) typed.add(text[i]);
      }
    }

    add(before, slots.length);
    // A full field takes nothing more, rather than losing its end.
    add(inserted, slots.length - after.length);
    final cursor = typed.length;
    add(after, slots.length);
    if (typed.isEmpty) {
      return const TextEditingValue(
        selection: TextSelection.collapsed(offset: 0),
      );
    }

    final out = StringBuffer();
    final pending = StringBuffer();
    var written = 0;
    var offset = 0;
    for (final (:char, :slot) in _parts) {
      if (!slot) {
        pending.write(char);
        continue;
      }
      // What follows the last character waits for the next one.
      if (written == typed.length) break;
      out.write(pending);
      pending.clear();
      if (cursor == 0 && written == 0) offset = out.length;
      out.write(typed[written++]);
      if (written == cursor) offset = out.length;
    }
    if (typed.length == slots.length) out.write(pending);
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(
        offset: cursor == typed.length ? out.length : offset,
      ),
    );
  }
}

/// Groups the thousands of an amount of money while the user types.
///
/// ```dart
/// const money = CCurrencyFormatter();
/// ```
///
/// ```dart
/// CTextField(
///   label: 'Price',
///   prefixText: r'$',
///   initialValue: money.format(1250),          // 1,250.00
///   inputFormatters: const [money],
///   onChanged: (text) => price = money.parse(text), // 1250.0
/// )
/// ```
///
/// The symbol goes in the `prefixText` or `suffixText` of the field, which
/// keeps it out of the way of the cursor. Typing a comma or a point starts the
/// decimals, as some keyboards only have one of them.
///
/// To change a number in steps, use a `CNumberField`.
class CCurrencyFormatter extends TextInputFormatter {
  /// Creates a formatter. By default it writes `1,234.56`.
  const new({
    this.decimals = 2,
    this.groupSeparator = ',',
    this.decimalSeparator = '.',
    this.allowNegative = false,
  }) : assert(decimals >= 0 && decimals <= 6, 'Use 0 to 6 decimals.'),
       assert(groupSeparator.length <= 1, 'Use one character, or none.'),
       assert(decimalSeparator.length == 1, 'Use one character.'),
       assert(
         groupSeparator != decimalSeparator,
         'The separators have to be different.',
       );

  /// How many digits there can be after the [decimalSeparator]. Use 0 for
  /// currencies without them, such as the yen.
  final int decimals;

  /// Between the thousands. Can be empty.
  final String groupSeparator;

  /// Before the decimals.
  final String decimalSeparator;

  /// Whether the amount can be below zero.
  final bool allowNegative;

  /// The most digits a [double] keeps exactly.
  static const _maxDigits = 15;

  /// The keyboard for an amount. A `CTextField` picks it by itself.
  TextInputType get keyboardType => TextInputType.numberWithOptions(
    decimal: decimals > 0,
    signed: allowNegative,
  );

  /// Writes an amount with all its decimals, for the text a field starts with.
  String format(num amount) {
    assert(amount.isFinite, 'The amount has to be finite.');
    final text = amount.toStringAsFixed(decimals);
    return _write(text, text.length).text;
  }

  /// The amount in a field, or null while there is none.
  double? parse(String text) {
    final plain = _plain(text);
    if (!plain.contains(RegExp('[0-9]'))) return null;
    return double.tryParse(plain.endsWith('.') ? '${plain}0' : plain);
  }

  /// The digits, sign and decimal point in [text], which was formatted before.
  String _plain(String text) => [
    for (var i = 0; i < text.length; i++)
      if (text[i] == decimalSeparator)
        '.'
      else if (_isDigit(text[i]) || text[i] == '-')
        text[i],
  ].join();

  /// The same, for what was typed or pasted in any format.
  String _read(String inserted) {
    final text = _toAscii(inserted).replaceAll('\u2212', '-');
    bool isPoint(String char) =>
        char == '.' || char == ',' || char == decimalSeparator;
    if (text.length == 1) {
      if (isPoint(text)) return decimals > 0 ? '.' : '';
      return _isDigit(text) || (text == '-' && allowNegative) ? text : '';
    }

    final first = text.indexOf(RegExp('[0-9]'));
    if (first < 0) return '';
    final last = text.lastIndexOf(RegExp('[0-9]'));
    final start = first > 0 && isPoint(text[first - 1]) ? first - 1 : first;
    final number = text.substring(start, last + 1);
    final points = [
      for (var i = 0; i < number.length; i++)
        if (isPoint(number[i])) i,
    ];
    // The last one starts the decimals, unless it separates thousands.
    var decimal = points.lastOrNull;
    if (decimal != null) {
      final char = number[decimal];
      final same = points.where((i) => number[i] == char).length;
      final thousands =
          char == groupSeparator &&
          points.length == 1 &&
          decimal > 0 &&
          number.length - decimal == 4;
      if (same > 1 || thousands) decimal = null;
    }
    String digits(String text) => text.replaceAll(_notDigit, '');
    final whole = digits(number.substring(0, decimal));
    final sign = allowNegative && text.substring(0, first).contains('-');
    return [
      if (sign) '-',
      whole,
      if (decimal != null && decimals > 0)
        '.${digits(number.substring(decimal))}',
    ].join();
  }

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == newValue.text) return newValue;
    final old = oldValue.text;
    final edit = _Edit(oldValue, newValue);
    var before = _plain(old.substring(0, edit.start));
    var after = _plain(old.substring(edit.end));
    if (edit.inserted.isEmpty) {
      // Only a separator, so take the digit next to it.
      if (_plain(old.substring(edit.start, edit.end)).isEmpty) {
        (before, after) = edit.deleteNext(before, after);
      }
      // Zeros at the start stay for now, as in 1,000 before it becomes 2,000.
      final number = '$before$after';
      return _tooLong(number) ? oldValue : _write(number, before.length);
    }

    var inserted = _read(edit.inserted);
    if (before.isNotEmpty) inserted = inserted.replaceAll('-', '');
    if ('$before$after'.contains('.')) {
      inserted = inserted.replaceAll('.', '');
    }
    if (inserted.isEmpty) return oldValue;

    final negative = '$before$inserted$after'.contains('-');
    before = '$before$inserted'.replaceAll('-', '');
    after = after.replaceAll('-', '');
    var number = '$before$after';
    var cursor = before.length;
    while (number.length > 1 && number[0] == '0' && number[1] != '.') {
      number = number.substring(1);
      cursor = math.max(0, cursor - 1);
    }
    if (number.startsWith('.')) {
      number = '0$number';
      cursor++;
    }
    if (_tooLong(number)) return oldValue;
    return _write(
      negative ? '-$number' : number,
      negative ? cursor + 1 : cursor,
    );
  }

  bool _tooLong(String plain) =>
      plain.split('.').first.replaceAll('-', '').length > _maxDigits - decimals;

  /// Adds the separators to a [plain] number, with the cursor behind [cursor]
  /// of its characters.
  TextEditingValue _write(String plain, int cursor) {
    final sign = plain.startsWith('-') ? '-' : '';
    final [whole, ...rest] = plain.substring(sign.length).split('.');
    final fraction = rest.join();
    final kept = fraction.substring(0, math.min(decimals, fraction.length));
    if (whole.isEmpty && kept.isEmpty) {
      return TextEditingValue(
        text: sign,
        selection: TextSelection.collapsed(offset: sign.length),
      );
    }

    final out = StringBuffer(sign);
    var offset = cursor == 0 ? 0 : out.length;
    var written = sign.length;
    void add(String char) {
      out.write(char);
      if (++written == cursor) offset = out.length;
    }

    for (var i = 0; i < whole.length; i++) {
      if (i > 0 && (whole.length - i) % 3 == 0) out.write(groupSeparator);
      add(whole[i]);
    }
    if (rest.isNotEmpty && decimals > 0) {
      add(decimalSeparator);
      for (var i = 0; i < kept.length; i++) {
        add(kept[i]);
      }
    }
    return TextEditingValue(
      text: out.toString(),
      selection: TextSelection.collapsed(
        offset: cursor > written ? out.length : offset,
      ),
    );
  }
}

/// What changed between two values: the text from [start] to [end] became
/// [inserted].
class _Edit {
  new(TextEditingValue before, TextEditingValue after) {
    final old = before.text;
    final text = after.text;
    var cursor = _cursorOf(after);
    // The cursor is right behind the change, unless the system moved it.
    if (!old.endsWith(text.substring(cursor))) cursor = text.length;
    end = old.length - (text.length - cursor);
    final most = math.min(cursor, end);
    var same = 0;
    while (same < most && old[same] == text[same]) {
      same++;
    }
    start = same;
    inserted = text.substring(start, cursor);
    final selection = before.selection;
    _forward = selection.isCollapsed && selection.baseOffset == start;
  }

  late final int start;
  late final int end;
  late final String inserted;
  late final bool _forward;

  /// Removes one more character, in the direction of the key.
  (String, String) deleteNext(String before, String after) => _forward
      ? (before, after.isEmpty ? after : after.substring(1))
      : (
          before.isEmpty ? before : before.substring(0, before.length - 1),
          after,
        );
}

int _cursorOf(TextEditingValue value) =>
    value.selection.isValid ? value.selection.end : value.text.length;

bool _isDigit(String char) {
  final code = char.codeUnitAt(0);
  return code >= 0x30 && code <= 0x39;
}

/// Turns Arabic and Persian digits into the ones everything else expects.
String _toAscii(String text) => String.fromCharCodes([
  for (final code in text.codeUnits)
    switch (code) {
      >= 0x660 && <= 0x669 => code - 0x660 + 0x30,
      >= 0x6F0 && <= 0x6F9 => code - 0x6F0 + 0x30,
      _ => code,
    },
]);
