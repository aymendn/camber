import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/calendar.dart';
import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/separator.dart';
import 'package:camber/src/components/time_field.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/time.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/picker_field.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CDateField].
@immutable
class CDateFieldStyle extends CStyle<CDateFieldStyle> {
  /// Creates a partial style.
  const new({this.field, this.calendar});

  /// The field. Every kind of field follows [CFieldStyle] in the theme.
  final CFieldStyle? field;

  /// The calendar that opens.
  final CCalendarStyle? calendar;

  @override
  CDateFieldStyle merge(CDateFieldStyle closer) => CDateFieldStyle(
    field: closer.field == null
        ? field
        : field?.merge(closer.field!) ?? closer.field,
    calendar: closer.calendar == null
        ? calendar
        : calendar?.merge(closer.calendar!) ?? closer.calendar,
  );

  @override
  List<Object?> get props => [field, calendar];
}

/// A field that opens a calendar in a sheet on phones or a popover elsewhere.
///
/// ```dart
/// CDateField(
///   label: 'Delivery date',
///   placeholder: 'Choose a day',
///   value: day,
///   onChanged: (value) => setState(() => day = value),
/// );
/// ```
///
/// Set [time] to pick a time of that day too.
class CDateField extends StatefulWidget {
  /// Picks a day. A null callback disables the field.
  const new({
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.isUnavailable,
    this.time = false,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.onCleared,
    this.placeholder,
    this.leading,
    this.variant = CFieldVariant.surface,
    this.focusNode,
    this.style,
    super.key,
  }) : range = null,
       onRangeChanged = null,
       _rangeValidator = null,
       _range = false;

  /// Picks both ends of a range before closing the calendar.
  const new range({
    required CDateRange? value,
    required ValueChanged<CDateRange>? onChanged,
    this.firstDate,
    this.lastDate,
    this.isUnavailable,
    this.label,
    this.description,
    this.error,
    FormFieldValidator<CDateRange>? validator,
    this.onCleared,
    this.placeholder,
    this.leading,
    this.variant = CFieldVariant.surface,
    this.focusNode,
    this.style,
    super.key,
  }) : value = null,
       onChanged = null,
       validator = null,
       time = false,
       _rangeValidator = validator,
       range = value,
       onRangeChanged = onChanged,
       _range = true;

  /// The chosen day.
  final DateTime? value;

  /// Called when a day is chosen.
  final ValueChanged<DateTime>? onChanged;

  /// The chosen range.
  final CDateRange? range;

  /// Called when both days have been chosen.
  final ValueChanged<CDateRange>? onRangeChanged;

  final bool _range;
  final FormFieldValidator<CDateRange>? _rangeValidator;

  /// The earliest allowed day, inclusive.
  final DateTime? firstDate;

  /// The latest allowed day, inclusive.
  final DateTime? lastDate;

  /// Days that cannot be chosen or crossed.
  final bool Function(DateTime day)? isUnavailable;

  /// Whether to pick a time of the day as well. The value then has both.
  final bool time;

  /// Shown above the field.
  final String? label;

  /// Shown below the field unless there is an error.
  final String? description;

  /// Explains the problem and highlights the field.
  final String? error;

  /// Returns what is wrong with the date, or null. See `CValidators`.
  final FormFieldValidator<DateTime>? validator;

  /// Shows a button to choose nothing again, and is called when it is pressed.
  final VoidCallback? onCleared;

  /// Shown while nothing is chosen.
  final String? placeholder;

  /// Shown before the date.
  final Widget? leading;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Controls keyboard focus on the field.
  final FocusNode? focusNode;

  /// Changes the look of this field only.
  final CDateFieldStyle? style;

  @override
  State<CDateField> createState() => _CDateFieldState();
}

class _CDateFieldState extends State<CDateField> {
  CDateFieldStyle get _style =>
      CTheme.of(context).style(const CDateFieldStyle(), widget.style);

  Widget _calendar(ValueChanged<CDateRange> choose) => widget._range
      ? CCalendar.range(
          autofocus: true,
          value: widget.range,
          onChanged: choose,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          isUnavailable: widget.isUnavailable,
          style: _style.calendar,
        )
      : CCalendar(
          autofocus: true,
          value: widget.value,
          onChanged: (d) => choose((start: d, end: d)),
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          isUnavailable: widget.isUnavailable,
          style: _style.calendar,
        );

  void _choose(CDateRange result) {
    bool same(DateTime a, DateTime? b) =>
        a.year == b?.year && a.month == b?.month && a.day == b?.day;
    if (widget._range) {
      if (!same(result.start, widget.range?.start) ||
          !same(result.end, widget.range?.end)) {
        widget.onRangeChanged?.call(result);
      }
    } else if (!same(result.start, widget.value)) {
      widget.onChanged?.call(result.start);
    }
  }

  @override
  Widget build(BuildContext context) => widget._range
      ? validated<CDateRange>(
          value: widget.range,
          validator: widget._rangeValidator,
          error: widget.error,
          builder: _build,
        )
      : validated<DateTime>(
          value: widget.value,
          validator: widget.validator,
          error: widget.error,
          builder: _build,
        );

  Widget _build(BuildContext context, String? error) {
    final labels = CLabels.of(context);
    final day = widget.value;
    final range = widget.range;
    return PickerField(
      text: range != null
          ? labels.range(range)
          : day == null
          ? null
          : widget.time
          ? '${labels.date(day)}, ${labels.time(context, CTime.of(day))}'
          : labels.date(day),
      glyph: Glyph.calendar,
      enabled: widget.onChanged != null || widget.onRangeChanged != null,
      maxLines: widget._range ? 2 : 1,
      label: widget.label,
      description: widget.description,
      error: error,
      placeholder: widget.placeholder,
      leading: widget.leading,
      variant: widget.variant,
      onCleared: widget.onCleared,
      focusNode: widget.focusNode,
      style: _style.field,
      maxWidth: 374,
      picker: (context, close) => widget.time
          ? _DateAndTime(field: widget, style: _style.calendar, onDone: close)
          : _calendar((value) {
              close();
              _choose(value);
            }),
    );
  }
}

/// A calendar with a time below. Both stay open until the user is done.
class _DateAndTime extends StatefulWidget {
  const new({required this.field, required this.style, required this.onDone});

  final CDateField field;
  final CCalendarStyle? style;
  final VoidCallback onDone;

  @override
  State<_DateAndTime> createState() => _DateAndTimeState();
}

class _DateAndTimeState extends State<_DateAndTime> {
  late DateTime? _value = widget.field.value;
  late CTime _time = _value == null ? CTime.now() : CTime.of(_value!);

  void _set({DateTime? day, CTime? time}) {
    setState(() {
      _time = time ?? _time;
      final date = day ?? _value;
      if (date != null) _value = _time.on(date);
    });
    if (_value case final value?) widget.field.onChanged!(value);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: [
      CCalendar(
        autofocus: true,
        value: _value,
        onChanged: (day) => _set(day: day),
        firstDate: widget.field.firstDate,
        lastDate: widget.field.lastDate,
        isUnavailable: widget.field.isUnavailable,
        style: widget.style,
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: CSeparator(),
      ),
      CTimePicker(
        rows: 3,
        value: _time,
        onChanged: (time) => _set(time: time),
      ),
      const SizedBox(height: 12),
      CButton(
        CLabels.of(context).done,
        onPressed: _value == null ? null : widget.onDone,
      ),
    ],
  );
}
