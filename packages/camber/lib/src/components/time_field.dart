import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/select.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/time.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/picker_field.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTimePicker].
@immutable
class CTimePickerStyle extends CStyle<CTimePickerStyle> {
  /// Creates a partial style.
  const new({this.item, this.band, this.itemHeight});

  /// Each number. The one in the middle is `selected`.
  final CPartStyle? item;

  /// The bar behind the chosen time.
  final CPartStyle? band;

  /// The height of a number.
  final double? itemHeight;

  @override
  CTimePickerStyle merge(CTimePickerStyle closer) => CTimePickerStyle(
    item: CPartStyle.merge(item, closer.item),
    band: CPartStyle.merge(band, closer.band),
    itemHeight: closer.itemHeight ?? itemHeight,
  );

  @override
  List<Object?> get props => [item, band, itemHeight];
}

/// The look of a [CTimeField].
@immutable
class CTimeFieldStyle extends CStyle<CTimeFieldStyle> {
  /// Creates a partial style.
  const new({this.field, this.picker});

  /// The field. Every kind of field follows [CFieldStyle] in the theme.
  final CFieldStyle? field;

  /// The wheels that open.
  final CTimePickerStyle? picker;

  @override
  CTimeFieldStyle merge(CTimeFieldStyle closer) => CTimeFieldStyle(
    field: closer.field == null
        ? field
        : field?.merge(closer.field!) ?? closer.field,
    picker: closer.picker == null
        ? picker
        : picker?.merge(closer.picker!) ?? closer.picker,
  );

  @override
  List<Object?> get props => [field, picker];
}

/// A field for a time of the day.
///
/// ```dart
/// CTimeField(
///   label: 'Reminder',
///   value: reminder,
///   minuteStep: 5,
///   onChanged: (value) => setState(() => reminder = value),
/// )
/// ```
///
/// It opens a [CTimePicker] in a sheet on phones and in a popover elsewhere.
/// For a day and a time, use `CDateField(time: true)`.
class CTimeField extends StatelessWidget {
  /// Creates a field. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.minuteStep = 1,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.onCleared,
    this.placeholder,
    this.leading,
    this.variant = CFieldVariant.surface,
    this.focusNode,
    this.use24HourFormat,
    this.presentation = CPresentation.adaptive,
    this.style,
    super.key,
  }) : assert(
         minuteStep > 0 && minuteStep <= 60 && 60 % minuteStep == 0,
         'Use a step that divides an hour, such as 5 or 15.',
       );

  /// The chosen time, or null for none.
  final CTime? value;

  /// Called with the newly chosen time.
  final ValueChanged<CTime>? onChanged;

  /// The earliest time that can be chosen.
  final CTime? min;

  /// The latest time that can be chosen.
  final CTime? max;

  /// The minutes between two choices, such as 5 or 15.
  final int minuteStep;

  /// Shown above the field.
  final String? label;

  /// Shown below the field unless there is an error.
  final String? description;

  /// Explains the problem and highlights the field.
  final String? error;

  /// Returns what is wrong with the time, or null. See [CValidators].
  final FormFieldValidator<CTime>? validator;

  /// Shows a button to choose nothing again, and is called when it is pressed.
  final VoidCallback? onCleared;

  /// Shown while nothing is chosen.
  final String? placeholder;

  /// Shown before the time.
  final Widget? leading;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Whether to count 24 hours. By default, it follows the device.
  final bool? use24HourFormat;

  /// Whether the picker opens next to the field or as a sheet.
  final CPresentation presentation;

  /// Changes the look of this field only.
  final CTimeFieldStyle? style;

  @override
  Widget build(BuildContext context) {
    final field = _field();
    final full = use24HourFormat;
    if (full == null) return field;
    // What writes the time asks the device.
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: full),
      child: field,
    );
  }

  Widget _field() => validated<CTime>(
    value: value,
    validator: validator,
    error: error,
    builder: (context, error) {
      final style = CTheme.of(context)
          .style(const CTimeFieldStyle(), this.style);
      final value = this.value;
      return PickerField(
        text: value == null ? null : CLabels.of(context).time(context, value),
        glyph: Glyph.clock,
        enabled: onChanged != null,
        label: label,
        description: description,
        error: error,
        placeholder: placeholder,
        leading: leading,
        variant: variant,
        onCleared: onCleared,
        focusNode: focusNode,
        presentation: presentation,
        style: style.field,
        maxWidth: 280,
        picker: (context, close) =>
            _Picker(field: this, style: style.picker, onDone: close),
      );
    },
  );
}

class _Picker extends StatefulWidget {
  const new({required this.field, required this.style, required this.onDone});

  final CTimeField field;
  final CTimePickerStyle? style;
  final VoidCallback onDone;

  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late CTime _time = _nearest(
    widget.field.value ?? CTime.now(),
    widget.field.minuteStep,
    widget.field.min,
    widget.field.max,
  );

  /// Whether the time was handed over already. In a sheet, [_Picker.field] is
  /// the one from when it opened.
  bool _told = false;

  void _done() {
    widget.onDone();
    // Whoever only looks at the suggested time wants it too.
    if (widget.field.value == null && !_told) {
      widget.field.onChanged?.call(_time);
    }
  }

  @override
  Widget build(BuildContext context) => CallbackShortcuts(
    bindings: {const SingleActivator(LogicalKeyboardKey.enter): _done},
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CTimePicker(
          autofocus: true,
          value: _time,
          min: widget.field.min,
          max: widget.field.max,
          minuteStep: widget.field.minuteStep,
          use24HourFormat: widget.field.use24HourFormat,
          style: widget.style,
          onChanged: (time) {
            _told = true;
            setState(() => _time = time);
            widget.field.onChanged?.call(time);
          },
        ),
        CButton(CLabels.of(context).done, onPressed: _done),
      ],
    ),
  );
}

/// The time closest to [time] that can be chosen.
CTime _nearest(CTime time, int step, CTime? min, CTime? max) {
  final low = min == null ? 0 : (min.minutes / step).ceil() * step;
  final high = max == null ? 24 * 60 - 1 : (max.minutes ~/ step) * step;
  var minutes = (time.minutes / step).round() * step;
  minutes = minutes.clamp(low, high < low ? low : high);
  // Rounding up may end at midnight, and steps may not divide an hour.
  minutes = minutes.clamp(0, 24 * 60 - 1);
  return CTime(minutes ~/ 60, minutes % 60 ~/ step * step);
}

/// Wheels to pick a time of the day, in the page.
///
/// ```dart
/// CTimePicker(
///   value: time,
///   onChanged: (value) => setState(() => time = value),
/// )
/// ```
///
/// It has 12 or 24 hours, like the device. With the keyboard, the up and down
/// arrows turn a wheel, and the digits jump to a number.
class CTimePicker extends StatefulWidget {
  /// Creates a picker. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    this.min,
    this.max,
    this.minuteStep = 1,
    this.rows = 5,
    this.autofocus = false,
    this.use24HourFormat,
    this.style,
    super.key,
  }) : assert(
         minuteStep > 0 && minuteStep <= 60 && 60 % minuteStep == 0,
         'Use a step that divides an hour, such as 5 or 15.',
       ),
       assert(rows > 0 && rows % 2 == 1, 'Use an odd number of rows.');

  /// The chosen time.
  final CTime value;

  /// Called when a wheel stops at another time.
  final ValueChanged<CTime>? onChanged;

  /// The earliest time that can be chosen.
  final CTime? min;

  /// The latest time that can be chosen.
  final CTime? max;

  /// The minutes between two choices, such as 5 or 15.
  final int minuteStep;

  /// How many numbers are visible in each wheel. An odd number.
  final int rows;

  /// Whether to count 24 hours. By default, it follows the device.
  final bool? use24HourFormat;

  /// Whether to take the keyboard focus when first shown.
  final bool autofocus;

  /// Changes the look of this picker only.
  final CTimePickerStyle? style;

  @override
  State<CTimePicker> createState() => _CTimePickerState();
}

class _CTimePickerState extends State<CTimePicker> {
  /// What the wheels show, which can be ahead of the value.
  late CTime _shown = widget.value;

  @override
  void didUpdateWidget(CTimePicker oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _shown = widget.value;
  }

  void _turn(CTime time) => setState(() => _shown = time);

  void _stopped() {
    final time = _nearest(_shown, widget.minuteStep, widget.min, widget.max);
    // Turns back when it went too far.
    if (time != _shown) setState(() => _shown = time);
    if (time != widget.value) widget.onChanged?.call(time);
  }

  bool _allowed(CTime time) =>
      (widget.min == null || time.compareTo(widget.min!) >= 0) &&
      (widget.max == null || time.compareTo(widget.max!) <= 0);

  /// Whether any minute of [hour] can be chosen.
  bool _hourAllowed(int hour) =>
      (widget.min == null || hour >= widget.min!.hour) &&
      (widget.max == null || hour <= widget.max!.hour);

  bool _halfAllowed({required bool afternoon}) =>
      (widget.min == null || afternoon || widget.min!.hour < 12) &&
      (widget.max == null || !afternoon || widget.max!.hour >= 12);

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final style = theme.style(
      CTimePickerStyle(
        item: .new(
          foreground: .muted,
          text: theme.text.lg.medium.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          selected: const .new(foreground: .foreground),
        ),
        band: const .new(background: .neutral, radius: .md),
        itemHeight: 40,
      ),
      widget.style,
    );
    final height = MediaQuery.textScalerOf(context).scale(style.itemHeight!);
    final full =
        widget.use24HourFormat ?? MediaQuery.alwaysUse24HourFormatOf(context);
    final step = widget.minuteStep;
    final hour = _shown.hour;
    final afternoon = hour >= 12;
    String two(int value) =>
        labels.formatNumber(value).padLeft(2, labels.formatNumber(0));

    _Wheel wheel({
      required String label,
      required List<String> items,
      required int index,
      required ValueChanged<int> onTurned,
      required bool Function(int index) allowed,
      List<int> numbers = const [],
      bool loops = true,
      bool autofocus = false,
    }) => _Wheel(
      key: ValueKey(label),
      label: label,
      items: items,
      numbers: numbers,
      index: index,
      loops: loops,
      rows: widget.rows,
      height: height,
      style: style.item!,
      autofocus: autofocus,
      allowed: allowed,
      onTurned: widget.onChanged == null ? null : onTurned,
      onStopped: _stopped,
    );

    final wheels = [
      wheel(
        label: labels.hour,
        autofocus: widget.autofocus,
        items: [
          for (var i = 0; i < (full ? 24 : 12); i++)
            if (full) two(i) else labels.formatNumber(i == 0 ? 12 : i),
        ],
        numbers: [
          if (full) 0 else 12,
          for (var i = 1; i < (full ? 24 : 12); i++) i,
        ],
        index: full ? hour : hour % 12,
        allowed: (i) => _hourAllowed(full || !afternoon ? i : i + 12),
        onTurned: (i) =>
            _turn(CTime(full || !afternoon ? i : i + 12, _shown.minute)),
      ),
      wheel(
        label: labels.minute,
        items: [for (var i = 0; i < 60; i += step) two(i)],
        numbers: [for (var i = 0; i < 60; i += step) i],
        index: _shown.minute ~/ step,
        allowed: (i) => _allowed(CTime(hour, i * step)),
        onTurned: (i) => _turn(CTime(hour, i * step)),
      ),
      if (!full)
        wheel(
          label: '${labels.am} / ${labels.pm}',
          loops: false,
          items: [labels.am, labels.pm],
          index: afternoon ? 1 : 0,
          allowed: (i) => _halfAllowed(afternoon: i == 1),
          onTurned: (i) => _turn(CTime(hour % 12 + i * 12, _shown.minute)),
        ),
    ];
    final colon = ExcludeSemantics(
      child: CSurface(
        style: style.item!,
        state: const CPressState(selected: 1),
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 2,
          child: const Text(':'),
        ),
      ),
    );
    return Opacity(
      opacity: widget.onChanged == null ? theme.disabledOpacity : 1,
      child: SizedBox(
        height: height * widget.rows,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CSurface(
              style: style.band!,
              child: SizedBox(height: height, width: double.infinity),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                // Hours come before minutes in every language.
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    for (final (index, wheel) in wheels.indexed) ...[
                      if (index == 1) colon,
                      Expanded(child: wheel),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Wheel extends StatefulWidget {
  const new({
    required this.label,
    required this.items,
    required this.numbers,
    required this.index,
    required this.loops,
    required this.rows,
    required this.height,
    required this.style,
    required this.autofocus,
    required this.allowed,
    required this.onTurned,
    required this.onStopped,
    super.key,
  });

  final String label;
  final List<String> items;

  /// What the items say, for typing. Empty if those are no numbers.
  final List<int> numbers;
  final int index;
  final bool loops;
  final int rows;
  final double height;
  final CPartStyle style;
  final bool autofocus;
  final bool Function(int index) allowed;
  final ValueChanged<int>? onTurned;
  final VoidCallback onStopped;

  @override
  State<_Wheel> createState() => _WheelState();
}

class _WheelState extends State<_Wheel> {
  late final _scroll = FixedExtentScrollController(initialItem: widget.index);
  bool _focused = false;

  /// Whether the wheel turns because of something else than the user.
  int _following = 0;

  String _typed = '';
  Timer? _typing;

  int get _count => widget.items.length;

  @override
  void didUpdateWidget(_Wheel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_scroll.hasClients && _scroll.selectedItem % _count != widget.index) {
      // After this build, because it scrolls.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_goTo(widget.index, follow: true));
      });
    }
  }

  @override
  void dispose() {
    _typing?.cancel();
    _scroll.dispose();
    super.dispose();
  }

  /// Turns to [index] the short way around.
  Future<void> _goTo(int index, {bool follow = false}) async {
    if (!_scroll.hasClients) return;
    final now = _scroll.selectedItem;
    var by = index - now % _count;
    if (widget.loops && by.abs() > _count / 2) by -= _count * by.sign;
    if (by == 0) return;
    if (follow) _following++;
    final movement = CSpring.press.resolve(motionOf(context));
    if (movement.ms == 0 || MediaQuery.disableAnimationsOf(context)) {
      _scroll.jumpToItem(now + by);
    } else {
      await _scroll.animateToItem(
        now + by,
        duration: Duration(milliseconds: movement.ms),
        curve: Curves.easeOutCubic,
      );
    }
    if (follow) _following--;
  }

  void _move(int by) {
    if (widget.onTurned == null) return;
    final next = widget.index + by;
    if (!widget.loops && (next < 0 || next >= _count)) return;
    unawaited(_goTo(next % _count));
  }

  /// A typed digit, also from another script.
  int? _digit(String? character) {
    if (character == null) return null;
    final latin = int.tryParse(character);
    if (latin != null) return latin;
    final labels = CLabels.of(context);
    for (var i = 0; i < 10; i++) {
      if (labels.formatNumber(i) == character) return i;
    }
    return null;
  }

  KeyEventResult _key(FocusNode _, KeyEvent event) {
    final digit = event is KeyDownEvent && widget.numbers.isNotEmpty
        ? _digit(event.character)
        : null;
    if (digit == null || widget.onTurned == null) return KeyEventResult.ignored;
    _typing?.cancel();
    _typing = Timer(const Duration(seconds: 1), () => _typed = '');
    int find(String text) => widget.numbers.indexOf(int.parse(text));
    var index = find('$_typed$digit');
    _typed = index < 0 ? '$digit' : '$_typed$digit';
    if (index < 0) index = find(_typed);
    if (index >= 0) unawaited(_goTo(index));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTurned != null;
    String at(int by) => widget.items[(widget.index + by) % _count];
    final wheel = NotificationListener<ScrollEndNotification>(
      onNotification: (_) {
        if (_following == 0) widget.onStopped();
        return true;
      },
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: {...PointerDeviceKind.values},
        ),
        child: ListWheelScrollView.useDelegate(
          controller: _scroll,
          itemExtent: widget.height,
          diameterRatio: 1.4,
          physics: enabled
              ? const FixedExtentScrollPhysics()
              : const NeverScrollableScrollPhysics(),
          onSelectedItemChanged: (index) {
            if (_following > 0) return;
            CTheme.of(context).haptics.play(CHaptic.selection);
            widget.onTurned?.call(index % _count);
          },
          childDelegate: widget.loops
              ? ListWheelChildLoopingListDelegate(children: _items())
              : ListWheelChildListDelegate(children: _items()),
        ),
      ),
    );
    return Semantics(
      container: true,
      label: widget.label,
      value: at(0),
      increasedValue: at(1),
      decreasedValue: at(-1),
      onIncrease: enabled ? () => _move(1) : null,
      onDecrease: enabled ? () => _move(-1) : null,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
          const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        },
        child: Focus(
          canRequestFocus: enabled,
          autofocus: widget.autofocus,
          onKeyEvent: _key,
          onFocusChange: (value) => setState(() => _focused = value),
          child: ExcludeSemantics(
            child: Stack(
              alignment: Alignment.center,
              children: [
                wheel,
                if (_focused &&
                    FocusManager.instance.highlightMode ==
                        FocusHighlightMode.traditional)
                  IgnorePointer(
                    child: FocusRing(
                      visible: 1,
                      radius: CTheme.of(context).radius * 7 / 12,
                      gap: 0,
                      child: SizedBox(
                        height: widget.height,
                        width: double.infinity,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _items() => [
    for (final (index, item) in widget.items.indexed)
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.onTurned == null ? null : () => unawaited(_goTo(index)),
        child: Center(
          child: Opacity(
            opacity: widget.allowed(index) ? 1 : .35,
            child: CSurface(
              style: widget.style,
              state: CPressState(selected: index == widget.index ? 1 : 0),
              child: MediaQuery.withClampedTextScaling(
                maxScaleFactor: 2,
                child: Text(item, maxLines: 1),
              ),
            ),
          ),
        ),
      ),
  ];
}
