import 'dart:math' as math;

import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Two calendar days, including both ends.
typedef CDateRange = ({DateTime start, DateTime end});

/// Names and formatting for calendars and date fields.
///
/// Set them for the whole app with `theme.withExtension<CDateLabels>(labels)`.
@immutable
class CDateLabels {
  /// Creates labels. Weekdays start with Monday, regardless of [firstWeekday].
  const new({
    this.months = const [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ],
    this.weekdays = const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ],
    this.shortWeekdays = const ['Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa', 'Su'],
    this.firstWeekday = DateTime.sunday,
    this.today = 'Today',
    this.previousMonth = 'Previous month',
    this.nextMonth = 'Next month',
    this.previousYear = 'Previous year',
    this.nextYear = 'Next year',
    this.formatNumber = _decimal,
  }) : assert(
         firstWeekday >= 1 && firstWeekday <= 7,
         'Use a DateTime weekday.',
       );

  /// The nearest theme's labels, or English.
  factory of(BuildContext context) =>
      CTheme.of(context).maybeExtension<CDateLabels>() ?? const CDateLabels();

  static String _decimal(int value) => value.toString();

  /// January through December.
  final List<String> months;

  /// Full names for screen readers.
  final List<String> weekdays;

  /// Short names for column headings.
  final List<String> shortWeekdays;

  /// The weekday in the first column, such as [DateTime.monday].
  final int firstWeekday;

  /// Announced for the current day.
  final String today;

  /// Goes back a month.
  final String previousMonth;

  /// Goes forward a month.
  final String nextMonth;

  /// Goes back a year.
  final String previousYear;

  /// Goes forward a year.
  final String nextYear;

  /// Writes days and years.
  final String Function(int value) formatNumber;

  /// The month heading.
  String monthYear(DateTime day) =>
      '${months[day.month - 1]} ${formatNumber(day.year)}';

  /// The date shown in a field.
  String date(DateTime day) =>
      '${months[day.month - 1]} ${formatNumber(day.day)}, '
      '${formatNumber(day.year)}';

  /// The range shown in a field.
  String range(CDateRange days) {
    final (:start, :end) = days;
    if (start.year == end.year && start.month == end.month) {
      return '${months[start.month - 1]} ${formatNumber(start.day)}–'
          '${formatNumber(end.day)}, ${formatNumber(end.year)}';
    }
    return '${date(start)} – ${date(end)}';
  }

  /// The full date read by a screen reader.
  String fullDate(DateTime day) => '${weekdays[day.weekday - 1]}, ${date(day)}';
}

/// The look of a [CCalendar].
@immutable
class CCalendarStyle extends CStyle<CCalendarStyle> {
  /// Creates a partial style.
  const new({
    this.foreground,
    this.selected,
    this.onSelected,
    this.band,
    this.today,
    this.textStyle,
  });

  /// The day numbers.
  final Color? foreground;

  /// The fill behind a chosen day.
  final Color? selected;

  /// Text on the selection.
  final Color? onSelected;

  /// The fill between two chosen days.
  final Color? band;

  /// The marker for today.
  final Color? today;

  /// The type for days.
  final TextStyle? textStyle;

  @override
  CCalendarStyle merge(CCalendarStyle? other) => other == null
      ? this
      : CCalendarStyle(
          foreground: other.foreground ?? foreground,
          selected: other.selected ?? selected,
          onSelected: other.onSelected ?? onSelected,
          band: other.band ?? band,
          today: other.today ?? today,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
        );

  @override
  List<Object?> get props => [
    foreground,
    selected,
    onSelected,
    band,
    today,
    textStyle,
  ];
}

/// Picks a day or a pair of days. Only year, month and day are used.
///
/// ```dart
/// CCalendar(
///   value: day,
///   onChanged: (value) => setState(() => day = value),
/// );
/// ```
///
/// Tap the heading to choose a month, then the year to jump further.
/// Alt+Up opens the heading.
/// Page Up and Page Down move by month, or by year with Shift.
class CCalendar extends StatefulWidget {
  /// Picks one day. A null callback disables selection.
  const new({
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.isUnavailable,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : range = null,
       onRangeChanged = null,
       _range = false;

  /// Picks both ends in either order. Reports only complete ranges.
  const new range({
    required CDateRange? value,
    required ValueChanged<CDateRange>? onChanged,
    this.firstDate,
    this.lastDate,
    this.isUnavailable,
    this.focusNode,
    this.autofocus = false,
    this.style,
    super.key,
  }) : value = null,
       onChanged = null,
       range = value,
       onRangeChanged = onChanged,
       _range = true;

  /// The chosen day.
  final DateTime? value;

  /// Called with a local date.
  final ValueChanged<DateTime>? onChanged;

  /// The chosen range.
  final CDateRange? range;

  /// Called with the earlier day first.
  final ValueChanged<CDateRange>? onRangeChanged;

  final bool _range;

  /// The earliest allowed day, inclusive.
  final DateTime? firstDate;

  /// The latest allowed day, inclusive.
  final DateTime? lastDate;

  /// Days that cannot be chosen or crossed. A tap past one starts a new range.
  final bool Function(DateTime day)? isUnavailable;

  /// Controls keyboard focus for the whole grid.
  final FocusNode? focusNode;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// Changes the look of this calendar only.
  final CCalendarStyle? style;

  @override
  State<CCalendar> createState() => _CCalendarState();
}

DateTime _day(DateTime date) => DateTime(date.year, date.month, date.day);
DateTime _offset(DateTime d, int n) => DateTime(d.year, d.month, d.day + n);
DateTime _shift(DateTime d, int months) => DateTime(
  d.year,
  d.month + months,
  math.min(d.day, DateTime(d.year, d.month + months + 1, 0).day),
);
int _index(DateTime d) => d.year * 12 + d.month;

enum _View { days, months, years }

class _CCalendarState extends State<CCalendar>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController.unbounded(vsync: this);
  late DateTime _cursor;
  DateTime? _anchor;
  _View _view = _View.days;
  var _neighbor = 0;
  var _focused = false;
  late CDateLabels _labels;
  late CCalendarStyle _style;

  late DateTime _first;
  late DateTime _last;
  void _bounds() {
    _first = _day(widget.firstDate ?? DateTime(1));
    _last = _day(widget.lastDate ?? DateTime(9999, 12, 31));
    assert(!_first.isAfter(_last), 'firstDate must be on or before lastDate.');
  }

  bool get _enabled =>
      widget.onChanged != null || widget.onRangeChanged != null;
  int get _direction =>
      Directionality.of(context) == TextDirection.rtl ? -1 : 1;
  DateTime _clamp(DateTime d) => d.isBefore(_first)
      ? _first
      : d.isAfter(_last)
      ? _last
      : d;
  bool _available(DateTime d) =>
      _enabled && _clamp(d) == d && !(widget.isUnavailable?.call(d) ?? false);
  DateTime get _initial =>
      _clamp(_day(widget.value ?? widget.range?.start ?? DateTime.now()));

  @override
  void initState() {
    super.initState();
    _bounds();
    _cursor = _initial;
  }

  @override
  void didUpdateWidget(CCalendar oldWidget) {
    super.didUpdateWidget(oldWidget);
    _bounds();
    if (widget.value != oldWidget.value ||
        widget.range != oldWidget.range ||
        widget._range != oldWidget._range) {
      _anchor = null;
      if (widget.range == null || _day(widget.range!.end) != _cursor) {
        _cursor = _initial;
      }
    }
    _cursor = _clamp(_cursor);
    if (_anchor != null && !_available(_anchor!)) _anchor = null;
  }

  @override
  void dispose() {
    _slide.dispose();
    super.dispose();
  }

  void _pick(DateTime day) {
    if (!_available(day)) return;
    setState(() => _cursor = day);
    if (!widget._range) return widget.onChanged?.call(day);
    final anchor = _anchor;
    if (anchor == null) {
      _anchor = day;
      return;
    }
    final (start, end) = anchor.isAfter(day) ? (day, anchor) : (anchor, day);
    final blocked = widget.isUnavailable;
    if (blocked != null) {
      for (var d = _offset(start, 1); d.isBefore(end); d = _offset(d, 1)) {
        if (blocked(d)) {
          _anchor = day;
          return;
        }
      }
    }
    _anchor = null;
    widget.onRangeChanged?.call((start: start, end: end));
  }

  void _move(DateTime target) {
    final next = _clamp(target);
    final delta = _index(next) - _index(_cursor);
    setState(() {
      _cursor = next;
      if (_view == _View.days && delta.abs() == 1) {
        _neighbor = -delta;
        _slide.value = (_slide.value + delta).clamp(-1, 1);
      }
    });
    if (_neighbor != 0) _settle();
  }

  void _settle() {
    _slide.springTo(
      context,
      0,
      spring: CSprings.smooth,
      then: () {
        if (mounted) setState(() => _neighbor = 0);
      },
    );
  }

  void _drag(double dx) {
    final x = (_slide.value + dx * _direction).clamp(-1.0, 1.0);
    final side = -x.sign.toInt();
    if (_index(_clamp(_shift(_cursor, side))) == _index(_cursor)) {
      _slide.value = 0;
      return;
    }
    if (side != _neighbor) setState(() => _neighbor = side);
    _slide.value = x;
  }

  void _release(double velocity) {
    final v = velocity * _direction;
    if (_neighbor != 0 &&
        (v.abs() > 400 ? v.sign == -_neighbor : _slide.value.abs() > .28)) {
      _move(_shift(_cursor, _neighbor));
    } else {
      _settle();
    }
  }

  int get _step => switch (_view) {
    _View.days => 1,
    _View.months => 12,
    _View.years => 144,
  };
  int get _baseYear => _cursor.year - (_cursor.year - 1) % 12;
  int _column(DateTime d) => (d.weekday - _labels.firstWeekday) % 7;

  void _activate(DateTime d) {
    if (_view == _View.days) return _pick(d);
    setState(() {
      _cursor = _clamp(d);
      _view = _view == _View.years ? _View.months : _View.days;
    });
  }

  void _heading() {
    _slide.value = 0;
    setState(() {
      _neighbor = 0;
      _view = switch (_view) {
        _View.days => _View.months,
        _View.months => _View.years,
        _View.years => _View.days,
      };
    });
  }

  KeyEventResult _key(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return .ignored;
    final key = event.logicalKey;
    final days = _view == _View.days;
    final width = days ? 7 : 3;
    final col = days
        ? _column(_cursor)
        : _view == _View.months
        ? (_cursor.month - 1) % 3
        : (_cursor.year - _baseYear) % 3;
    final page = days && HardwareKeyboard.instance.isShiftPressed ? 12 : _step;
    switch (key) {
      case LogicalKeyboardKey.arrowUp
          when HardwareKeyboard.instance.isAltPressed:
        if (event is KeyDownEvent) _heading();
      case LogicalKeyboardKey.enter ||
          LogicalKeyboardKey.numpadEnter ||
          LogicalKeyboardKey.space:
        if (event is KeyDownEvent) _activate(_cursor);
      case LogicalKeyboardKey.pageUp || LogicalKeyboardKey.pageDown:
        _move(_shift(_cursor, key == LogicalKeyboardKey.pageUp ? -page : page));
      case LogicalKeyboardKey.escape when !days || _anchor != null:
        setState(() {
          if (days) _anchor = null;
          _view = _View.days;
        });
      default:
        final n = switch (key) {
          LogicalKeyboardKey.arrowLeft => -_direction,
          LogicalKeyboardKey.arrowRight => _direction,
          LogicalKeyboardKey.arrowUp => -width,
          LogicalKeyboardKey.arrowDown => width,
          LogicalKeyboardKey.home => -col,
          LogicalKeyboardKey.end => width - 1 - col,
          _ => null,
        };
        if (n == null) return .ignored;
        _move(
          days
              ? _offset(_cursor, n)
              : _shift(_cursor, n * (_view == _View.months ? 1 : 12)),
        );
    }
    return .handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final accent = theme.colors.tone(CColor.accent);
    _labels = CDateLabels.of(context);
    _style = theme.resolveStyle(
      CCalendarStyle(
        foreground: theme.colors.foreground,
        selected: accent.solid,
        onSelected: accent.foreground,
        band: accent.soft,
        today: accent.softForeground,
        textStyle: theme.typography.sm.medium,
      ),
      style: widget.style,
    );
    return Focus(
      canRequestFocus: false,
      includeSemantics: false,
      onKeyEvent: _key,
      child: FocusableActionDetector(
        focusNode: widget.focusNode,
        autofocus: widget.autofocus,
        descendantsAreFocusable: false,
        includeFocusSemantics: false,
        onShowFocusHighlight: (value) => setState(() => _focused = value),
        child: Align(
          heightFactor: 1,
          widthFactor: 1,
          child: SizedBox(
            width: 350,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _header(),
                if (_view == _View.days) ...[
                  _weekdays(),
                  _pages(),
                ] else
                  _choices(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _weekdays() {
    final theme = CTheme.of(context);
    final style = theme.typography.xs.medium.copyWith(
      color: theme.colors.muted,
    );
    final first = _labels.firstWeekday - 1;
    return ExcludeSemantics(
      child: SizedBox(
        height: 36,
        child: Row(
          children: [
            for (var i = 0; i < 7; i++)
              Expanded(
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _labels.shortWeekdays[(first + i) % 7],
                      style: style,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    final years = _view == _View.years;
    final title = switch (_view) {
      _View.days => _labels.monthYear(_cursor),
      _View.months => _labels.formatNumber(_cursor.year),
      _View.years =>
        '${_labels.formatNumber(_baseYear)} – '
            '${_labels.formatNumber(_baseYear + 11)}',
    };
    Widget arrow(int sign) {
      final target = _shift(_cursor, _step * sign);
      final previous = sign < 0;
      final (allowed, label) = switch (_view) {
        _View.days => (
          _index(target) == _index(_clamp(target)),
          previous ? _labels.previousMonth : _labels.nextMonth,
        ),
        _View.months => (
          target.year == _clamp(target).year,
          previous ? _labels.previousYear : _labels.nextYear,
        ),
        _View.years => (
          previous ? _baseYear > _first.year : _baseYear + 11 < _last.year,
          _labels.formatNumber(_clamp(target).year),
        ),
      };
      return CButton.icon(
        semanticLabel: label,
        variant: .ghost,
        style: const CButtonStyle(height: 44),
        onPressed: allowed ? () => _move(target) : null,
        icon: RotatedBox(
          quarterTurns: -sign * _direction,
          child: const GlyphIcon(Glyph.chevron),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              liveRegion: true,
              child: CButton(
                variant: .ghost,
                style: CButtonStyle(
                  height: 44,
                  padding: 10,
                  textStyle: CTheme.of(context).typography.base.semibold,
                ),
                onPressed: _heading,
                trailing: RotatedBox(
                  quarterTurns: years ? 2 : 0,
                  child: const GlyphIcon(Glyph.chevron, size: 16),
                ),
                child: FittedBox(fit: BoxFit.scaleDown, child: Text(title)),
              ),
            ),
          ),
        ),
        arrow(-1),
        arrow(1),
      ],
    );
  }

  Widget _choices() {
    final years = _view == _View.years;
    Widget choice(int i) {
      final d = years
          ? _shift(_cursor, (_baseYear + i - _cursor.year) * 12)
          : _shift(_cursor, i + 1 - _cursor.month);
      final enabled = years
          ? d.year >= _first.year && d.year <= _last.year
          : _index(d) == _index(_clamp(d));
      final current = d == _cursor;
      final name = years ? _labels.formatNumber(d.year) : _labels.months[i];
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.all(3),
          child: FocusRing(
            visible: current && _focused ? 1 : 0,
            radius: 24,
            child: CButton(
              variant: current ? .primary : .ghost,
              expand: true,
              style: const CButtonStyle(padding: 4),
              onPressed: enabled ? () => _activate(d) : null,
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(name)),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 300,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (var row = 0; row < 4; row++)
            Row(children: [for (var i = 0; i < 3; i++) choice(row * 3 + i)]),
        ],
      ),
    );
  }

  Widget _pages() => LayoutBuilder(
    builder: (context, box) {
      final dir = _direction;
      // Leave a gutter between weeks from different months during a swipe.
      final stride = box.maxWidth + 24;
      Widget page(int offset) => AnimatedBuilder(
        key: ValueKey(_index(_cursor) + offset),
        animation: _slide,
        builder: (context, child) => Transform.translate(
          offset: Offset(dir * (offset + _slide.value) * stride, 0),
          child: child,
        ),
        child: ExcludeSemantics(
          excluding: offset != 0,
          child: IgnorePointer(
            ignoring: offset != 0,
            child: _month(_shift(_cursor, offset), box.maxWidth),
          ),
        ),
      );
      return Listener(
        onPointerDown: (_) => Focus.of(context).requestFocus(),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onHorizontalDragStart: (_) => _slide.stop(),
          onHorizontalDragUpdate: (e) => _drag(e.delta.dx / stride),
          onHorizontalDragEnd: (e) => _release(e.primaryVelocity ?? 0),
          onHorizontalDragCancel: () {
            if (_neighbor != 0) _settle();
          },
          child: ClipRect(
            child: Stack(
              children: [page(0), if (_neighbor != 0) page(_neighbor)],
            ),
          ),
        ),
      );
    },
  );

  Widget _month(DateTime month, double width) {
    final first = DateTime(month.year, month.month);
    final origin = _offset(first, -_column(first));
    final today = _day(DateTime.now());
    final start = _anchor ?? widget.range?.start ?? widget.value;
    final a = start == null ? null : _day(start);
    final b = _anchor == null && widget.range != null
        ? _day(widget.range!.end)
        : a;
    final cell = width / 7;
    final diameter = (cell - 4).clamp(0.0, 38.0);
    Widget week(int row) {
      final dates = List.generate(7, (i) => _offset(origin, row * 7 + i));
      bool inside(DateTime d) =>
          a != null && b != null && !d.isBefore(a) && !d.isAfter(b);
      final left = dates.indexWhere(inside);
      final right = dates.lastIndexWhere(inside);
      return SizedBox(
        height: 44,
        child: Stack(
          alignment: Alignment.center,
          children: [
            if (left >= 0 && a != b)
              PositionedDirectional(
                start:
                    left * cell +
                    (dates[left] == a ? (cell - diameter) / 2 : 0),
                end:
                    (6 - right) * cell +
                    (dates[right] == b ? (cell - diameter) / 2 : 0),
                height: diameter,
                child: DecoratedBox(
                  decoration: boxShape(
                    radius: diameter / 2,
                    color: _style.band,
                  ),
                ),
              ),
            Row(
              children: [
                for (final d in dates)
                  Expanded(
                    child: _cell(
                      d,
                      diameter,
                      outside: d.month != month.month,
                      today: d == today,
                      selected: inside(d),
                      endpoint: d == a || d == b,
                    ),
                  ),
              ],
            ),
          ],
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [for (var i = 0; i < 6; i++) week(i)],
    );
  }

  Widget _cell(
    DateTime d,
    double diameter, {
    required bool outside,
    required bool today,
    required bool selected,
    required bool endpoint,
  }) {
    final theme = CTheme.of(context);
    final enabled = !outside && _available(d);
    final focused = !outside && _focused && d == _cursor;
    final ink = endpoint
        ? _style.onSelected
        : today
        ? _style.today
        : _style.foreground;
    return MergeSemantics(
      child: CPressable(
        selected: selected,
        semanticLabel:
            '${_labels.fullDate(d)}${today ? ', ${_labels.today}' : ''}',
        onPressed: enabled ? () => _pick(d) : null,
        builder: (context, state) => Semantics(
          selected: selected,
          focused: focused,
          excludeSemantics: true,
          child: SizedBox(
            height: 44,
            child: Center(
              child: Opacity(
                opacity: outside
                    ? .32
                    : enabled
                    ? 1
                    : theme.disabledOpacity,
                child: FocusRing(
                  visible: focused ? 1 : 0,
                  radius: diameter / 2,
                  gap: 0,
                  child: SizedBox.square(
                    dimension: diameter,
                    child: DecoratedBox(
                      decoration: boxShape(
                        radius: diameter / 2,
                        color: endpoint
                            ? _style.selected
                            : Color.lerp(
                                null,
                                theme.colors.neutral,
                                math.max(state.hover, state.press).clamp(0, 1),
                              ),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              _labels.formatNumber(d.day),
                              style: _style.textStyle!.copyWith(color: ink),
                            ),
                          ),
                          if (today)
                            Positioned(
                              bottom: 3,
                              child: DecoratedBox(
                                decoration: boxShape(radius: 2, color: ink),
                                child: const SizedBox.square(dimension: 4),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
