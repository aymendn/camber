import 'dart:math' as math;

import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CCalendar].
@immutable
class CCalendarStyle extends CStyle<CCalendarStyle> {
  /// Creates a partial style.
  const new({this.day, this.today, this.range, this.header, this.weekday});

  /// Each day. Its `selected` state is for the chosen ones.
  final CPartStyle? day;

  /// The number and dot of today.
  final CColor? today;

  /// The fill between two chosen days.
  final CColor? range;

  /// The font of the month.
  final TextStyle? header;

  /// The font of the names of days.
  final TextStyle? weekday;

  @override
  CCalendarStyle merge(CCalendarStyle closer) => CCalendarStyle(
    day: CPartStyle.merge(day, closer.day),
    today: closer.today ?? today,
    range: closer.range ?? range,
    header: header?.merge(closer.header) ?? closer.header,
    weekday: weekday?.merge(closer.weekday) ?? closer.weekday,
  );

  @override
  List<Object?> get props => [day, today, range, header, weekday];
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
    this.displayedMonth,
    this.onMonthChanged,
    this.dayBuilder,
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
    this.displayedMonth,
    this.onMonthChanged,
    this.dayBuilder,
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

  /// Any day of the month to show. By default, it starts with the one of the
  /// value. Changing it turns the page.
  final DateTime? displayedMonth;

  /// Called with the first day of the month that came into view.
  final ValueChanged<DateTime>? onMonthChanged;

  /// Builds the content of a day around its number, for example to add a dot.
  final Widget Function(BuildContext context, DateTime day, Widget number)?
  dayBuilder;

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
  late CLabels _labels;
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
    final month = widget.displayedMonth;
    _cursor = month == null || _index(month) == _index(_initial)
        ? _initial
        : _clamp(DateTime(month.year, month.month));
  }

  /// Tells which month is on screen, if that is not the one of [before].
  void _report(DateTime before) {
    if (_index(before) == _index(_cursor)) return;
    widget.onMonthChanged?.call(DateTime(_cursor.year, _cursor.month));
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
    final month = widget.displayedMonth;
    if (month != null &&
        month != oldWidget.displayedMonth &&
        _index(month) != _index(_cursor)) {
      _cursor = _clamp(DateTime(month.year, month.month));
    }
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
    final before = _cursor;
    final delta = _index(next) - _index(_cursor);
    setState(() {
      _cursor = next;
      if (_view == _View.days && delta.abs() == 1) {
        _neighbor = -delta;
        _slide.value = (_slide.value + delta).clamp(-1, 1);
      }
    });
    if (_neighbor != 0) _settle();
    _report(before);
  }

  void _settle() {
    _slide.springTo(
      context,
      0,
      spring: CSpring.move,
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
    final before = _cursor;
    setState(() {
      _cursor = _clamp(d);
      _view = _view == _View.years ? _View.months : _View.days;
    });
    _report(before);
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
    _labels = CLabels.of(context);
    _style = theme.style(
      CCalendarStyle(
        day: .new(
          foreground: .foreground,
          radius: .full,
          text: theme.text.sm.medium,
          hovered: const .new(background: .neutral),
          selected: .new(
            background: .from(accent.solid),
            foreground: .from(accent.foreground),
          ),
        ),
        today: .from(accent.softForeground),
        range: .from(accent.soft),
        header: theme.text.base.semibold,
        weekday: theme.text.xs.medium.copyWith(color: theme.colors.muted),
      ),
      widget.style,
    );
    return Align(
      heightFactor: 1,
      widthFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 350),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _header(),
            // The buttons above are reached with Tab, the days with the arrows.
            Focus(
              canRequestFocus: false,
              includeSemantics: false,
              onKeyEvent: _key,
              child: FocusableActionDetector(
                focusNode: widget.focusNode,
                autofocus: widget.autofocus,
                descendantsAreFocusable: false,
                includeFocusSemantics: false,
                onShowFocusHighlight: (value) =>
                    setState(() => _focused = value),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_view == _View.days) ...[
                      _weekdays(),
                      _pages(),
                    ] else
                      _choices(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _weekdays() {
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
                      style: _style.weekday,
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
        RotatedBox(
          quarterTurns: -sign * _direction,
          child: const GlyphIcon(Glyph.chevron),
        ),
        label: label,
        style: const CButtonStyle(height: 44),
        onPressed: allowed ? () => _move(target) : null,
      );
    }

    return Row(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Semantics(
              liveRegion: true,
              child: CButton.custom(
                variant: .ghost,
                style: CButtonStyle(
                  height: 44,
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  text: _style.header,
                ),
                onPressed: _heading,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 8,
                  children: [
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(title),
                      ),
                    ),
                    RotatedBox(
                      quarterTurns: years ? 2 : 0,
                      child: const GlyphIcon(Glyph.chevron, size: 16),
                    ),
                  ],
                ),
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
    final theme = CTheme.of(context);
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
            radius: theme.radius,
            child: CButton.custom(
              variant: current ? .filled : .ghost,
              expand: true,
              style: const CButtonStyle(padding: EdgeInsets.all(4)),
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
      // The days around the month belong to other pages.
      bool inside(DateTime d) =>
          a != null &&
          b != null &&
          d.month == month.month &&
          !d.isBefore(a) &&
          !d.isAfter(b);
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
                child: CSurface(
                  style: .new(
                    background: _style.range,
                    radius: _style.day!.radius,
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
                      endpoint: inside(d) && (d == a || d == b),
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
    final ink = today && !endpoint ? _style.today!.of(context) : null;
    final number = FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(_labels.formatNumber(d.day), style: TextStyle(color: ink)),
    );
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
                  corners: _style.day!.radius!.of(context),
                  gap: 0,
                  child: SizedBox.square(
                    dimension: diameter,
                    child: CSurface(
                      style: _style.day!,
                      ring: false,
                      state: endpoint
                          ? const CPressState(selected: 1)
                          : CPressState(hover: state.hover, press: state.press),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (outside || widget.dayBuilder == null)
                            number
                          else
                            widget.dayBuilder!(context, d, number),
                          if (today)
                            Positioned(
                              bottom: 3,
                              child: Builder(
                                builder: (context) => DecoratedBox(
                                  decoration: boxShape(
                                    radius: 2,
                                    color:
                                        ink ??
                                        DefaultTextStyle.of(context)
                                            .style
                                            .color,
                                  ),
                                  child: const SizedBox.square(dimension: 4),
                                ),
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
