import 'package:camber/src/components/calendar.dart';
import 'package:camber/src/components/popover.dart';
import 'package:camber/src/components/sheet.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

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
class CDateField extends StatefulWidget {
  /// Picks a day. A null callback disables the field.
  const new({
    required this.value,
    required this.onChanged,
    this.firstDate,
    this.lastDate,
    this.isUnavailable,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.variant = CTextFieldVariant.primary,
    this.focusNode,
    this.style,
    this.calendarStyle,
    super.key,
  }) : range = null,
       onRangeChanged = null,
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
    this.placeholder,
    this.leading,
    this.variant = CTextFieldVariant.primary,
    this.focusNode,
    this.style,
    this.calendarStyle,
    super.key,
  }) : value = null,
       onChanged = null,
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

  /// The earliest allowed day, inclusive.
  final DateTime? firstDate;

  /// The latest allowed day, inclusive.
  final DateTime? lastDate;

  /// Days that cannot be chosen or crossed.
  final bool Function(DateTime day)? isUnavailable;

  /// Shown above the field.
  final String? label;

  /// Shown below the field unless there is an error.
  final String? description;

  /// Explains the problem and highlights the field.
  final String? error;

  /// Shown while nothing is chosen.
  final String? placeholder;

  /// Shown before the date.
  final Widget? leading;

  /// How the field sits on the page.
  final CTextFieldVariant variant;

  /// Controls keyboard focus on the field.
  final FocusNode? focusNode;

  /// Changes the look of the field, together with text fields and selects.
  final CTextFieldStyle? style;

  /// Changes the look of the calendar.
  final CCalendarStyle? calendarStyle;

  @override
  State<CDateField> createState() => _CDateFieldState();
}

class _CDateFieldState extends State<CDateField> {
  final _popup = CPopupController();
  bool _sheetOpen = false;

  bool get _enabled =>
      widget.onChanged != null || widget.onRangeChanged != null;

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  Widget _calendar(ValueChanged<CDateRange> choose) => widget._range
      ? CCalendar.range(
          autofocus: true,
          value: widget.range,
          onChanged: choose,
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          isUnavailable: widget.isUnavailable,
          style: widget.calendarStyle,
        )
      : CCalendar(
          autofocus: true,
          value: widget.value,
          onChanged: (d) => choose((start: d, end: d)),
          firstDate: widget.firstDate,
          lastDate: widget.lastDate,
          isUnavailable: widget.isUnavailable,
          style: widget.calendarStyle,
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

  Future<void> _open() async {
    if (_sheetOpen) return;
    if (MediaQuery.sizeOf(context).width >= 600) return _popup.toggle();
    setState(() => _sheetOpen = true);
    final title = widget.label ?? widget.placeholder;
    final result = await showCSheet<CDateRange>(
      context: context,
      builder: (context) => CSheet(
        title: title == null ? null : Text(title),
        childPadding: const EdgeInsets.symmetric(horizontal: 6),
        child: _calendar((value) => Navigator.pop(context, value)),
      ),
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    if (result != null) _choose(result);
  }

  @override
  Widget build(BuildContext context) {
    final style = resolveFieldStyle(context, widget.variant, widget.style);
    final danger = widget.error == null
        ? null
        : CTheme.of(context).colors.tone(CColor.danger).solid;
    return FieldFrame(
      enabled: _enabled,
      label: widget.label,
      description: widget.description,
      error: widget.error,
      child: CPopover(
        controller: _popup,
        align: .start,
        gap: 6,
        style: const CPopoverStyle(maxWidth: 374, padding: EdgeInsets.all(12)),
        builder: (context, popup) => ListenableBuilder(
          listenable: popup,
          builder: (context, _) => CallbackShortcuts(
            bindings: {
              if (_enabled && !popup.isOpen)
                for (final key in [
                  LogicalKeyboardKey.arrowDown,
                  LogicalKeyboardKey.arrowUp,
                ])
                  SingleActivator(key): _open,
            },
            child: _trigger(context, style, danger, popup.isOpen || _sheetOpen),
          ),
        ),
        content: (context) => _calendar((value) {
          _popup.close();
          _choose(value);
        }),
      ),
    );
  }

  Widget _trigger(
    BuildContext context,
    CTextFieldStyle style,
    Color? danger,
    bool open,
  ) {
    final labels = CDateLabels.of(context);
    final range = widget.range;
    final selected = range == null
        ? widget.value == null
              ? null
              : labels.date(widget.value!)
        : labels.range(range);
    final leading = widget.leading;
    final text = selected ?? widget.placeholder ?? '';
    return MergeSemantics(
      child: Semantics(
        label: widget.label,
        value: selected ?? widget.placeholder,
        expanded: open,
        child: CPressable(
          focusNode: widget.focusNode,
          pressedScale: .995,
          onPressed: !_enabled ? null : _open,
          builder: (context, state) => FieldRing(
            visible: open || state.states.contains(WidgetState.focused),
            radius: style.radius!,
            color: danger,
            child: DecoratedBox(
              decoration: boxShape(
                radius: style.radius!,
                color: style.background,
                border: danger == null
                    ? style.border
                    : BorderSide(color: danger),
                shadows: style.shadows,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: style.height!),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: style.padding!,
                    vertical: 4,
                  ),
                  child: IconTheme.merge(
                    data: IconThemeData(color: style.placeholder, size: 20),
                    child: Row(
                      spacing: 10,
                      children: [
                        ?leading,
                        Expanded(
                          child: ExcludeSemantics(
                            child: Text(
                              text,
                              maxLines: widget._range ? 2 : 1,
                              overflow: TextOverflow.ellipsis,
                              style: style.textStyle!.copyWith(
                                color: selected == null
                                    ? style.placeholder
                                    : style.foreground,
                              ),
                            ),
                          ),
                        ),
                        SpringBuilder(
                          target: open ? 1 : 0,
                          builder: (context, value, child) => Transform.rotate(
                            angle: value * 3.1416,
                            child: child,
                          ),
                          child: const GlyphIcon(Glyph.chevron, size: 18),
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
    );
  }
}
