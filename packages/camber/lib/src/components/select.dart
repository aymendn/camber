import 'dart:async';

import 'package:camber/src/components/menu.dart';
import 'package:camber/src/components/sheet.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/menu_panel.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Where the options of a [CSelect] show up.
enum CSelectPresentation {
  /// In a [sheet] on phones, and in a [menu] on larger screens.
  adaptive,

  /// Next to the field.
  menu,

  /// In a bottom sheet.
  sheet,
}

/// One option of a [CSelect].
@immutable
class CSelectOption<T> {
  /// Creates an option.
  const new({
    required this.value,
    required this.label,
    this.leading,
    this.description,
    this.enabled = true,
  });

  /// What this option stands for.
  final T value;

  /// The text to show, search and read out.
  final String label;

  /// Shown before the label, such as an icon or flag.
  final Widget? leading;

  /// Shown below the label, while choosing.
  final String? description;

  /// Whether this option can be chosen.
  final bool enabled;
}

/// Lets the user choose one of many options.
///
/// ```dart
/// CSelect<String>(
///   label: 'Country',
///   placeholder: 'Choose one',
///   value: country,
///   onChanged: (value) => setState(() => country = value),
///   options: const [
///     CSelectOption(value: 'jp', label: 'Japan'),
///     CSelectOption(value: 'ma', label: 'Morocco'),
///   ],
/// );
/// ```
///
/// With the keyboard, the arrows move between options and typing jumps to one.
class CSelect<T> extends StatefulWidget {
  /// Creates a select. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.options,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.variant = CTextFieldVariant.primary,
    this.presentation = CSelectPresentation.adaptive,
    this.searchable = false,
    this.searchPlaceholder = 'Search',
    this.emptyLabel = 'No results',
    this.focusNode,
    this.style,
    this.menuStyle,
    super.key,
  });

  /// The chosen option, or null for none.
  final T? value;

  /// Called with the newly chosen option.
  final ValueChanged<T>? onChanged;

  /// What to choose from.
  final List<CSelectOption<T>> options;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the current choice. Also highlights the field.
  final String? error;

  /// Shown while nothing is chosen.
  final String? placeholder;

  /// Shown before the text. Replaced by the one of the chosen option, if it has
  /// one.
  final Widget? leading;

  /// How the field sits on the page.
  final CTextFieldVariant variant;

  /// Where the options show up.
  final CSelectPresentation presentation;

  /// Whether to show a search field above the options.
  final bool searchable;

  /// Shown while the search field is empty.
  final String searchPlaceholder;

  /// Shown when the search finds nothing.
  final String emptyLabel;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this field only. Themes set it together with the one
  /// of text fields, so that they always match.
  final CTextFieldStyle? style;

  /// Changes the look of the options.
  final CMenuStyle? menuStyle;

  @override
  State<CSelect<T>> createState() => _CSelectState<T>();
}

class _CSelectState<T> extends State<CSelect<T>> {
  final _popup = CPopupController();
  bool _sheetOpen = false;

  CSelectOption<T>? get _selected {
    for (final option in widget.options) {
      if (option.value == widget.value) return option;
    }
    return null;
  }

  bool get _usesSheet => switch (widget.presentation) {
    CSelectPresentation.menu => false,
    CSelectPresentation.sheet => true,
    CSelectPresentation.adaptive => MediaQuery.sizeOf(context).width < 600,
  };

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  void _choose(T value) {
    if (value != widget.value) widget.onChanged?.call(value);
  }

  Future<void> _open() async {
    if (!_usesSheet) return _popup.toggle();
    setState(() => _sheetOpen = true);
    final long = widget.searchable || widget.options.length > 8;
    final chosen = await showCSheet<(T,)>(
      context: context,
      detents: long ? const [.fraction(.6), .fraction(1)] : const [.fit],
      builder: (context) => _SheetOptions(
        select: widget,
        onChosen: (value) => Navigator.pop(context, (value,)),
      ),
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    if (chosen != null) _choose(chosen.$1);
  }

  @override
  Widget build(BuildContext context) {
    final style = resolveFieldStyle(context, widget.variant, widget.style);
    final menuStyle = resolveMenuStyle(context, widget.menuStyle);
    final danger = widget.error == null
        ? null
        : CTheme.of(context).colors.tone(CColor.danger).solid;

    return FieldFrame(
      enabled: widget.onChanged != null,
      label: widget.label,
      description: widget.description,
      error: widget.error,
      child: Popup(
        controller: _popup,
        matchWidth: true,
        bindings: {...menuKeys, if (!widget.searchable) ...menuEdgeKeys},
        maxWidth: menuStyle.maxWidth!,
        maxHeight: menuStyle.maxHeight!,
        builder: (context, popup) => CallbackShortcuts(
          bindings: {
            if (widget.onChanged != null && !popup.isOpen)
              for (final key in [
                LogicalKeyboardKey.arrowDown,
                LogicalKeyboardKey.arrowUp,
              ])
                SingleActivator(key): _open,
          },
          child: ListenableBuilder(
            listenable: popup,
            builder: (context, _) =>
                _trigger(context, style, danger, popup.isOpen || _sheetOpen),
          ),
        ),
        panel: (context) => _MenuOptions(
          select: widget,
          style: menuStyle,
          onChosen: (value) {
            _popup.close();
            _choose(value);
          },
        ),
      ),
    );
  }

  Widget _trigger(
    BuildContext context,
    CTextFieldStyle style,
    Color? danger,
    bool open,
  ) {
    final selected = _selected;
    final leading = selected?.leading ?? widget.leading;
    final text = selected?.label ?? widget.placeholder ?? '';
    return MergeSemantics(
      child: Semantics(
        label: widget.label,
        value: selected?.label ?? widget.placeholder,
        expanded: open,
        child: CPressable(
          focusNode: widget.focusNode,
          pressedScale: .995,
          onPressed: widget.onChanged == null ? null : _open,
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
                              maxLines: 1,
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

/// Filters the options, and scrolls to the chosen one when they first show.
mixin _Options<T, W extends StatefulWidget> on State<W> {
  CSelect<T> get select;
  ValueChanged<T> get onChosen;

  final Map<T, FocusNode> _nodes = {};
  final GlobalKey _chosenKey = GlobalKey();
  String _query = '';

  List<CSelectOption<T>> get found {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return select.options;
    return [
      for (final option in select.options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  CSelectOption<T>? get chosen => select.options
      .where((option) => option.value == select.value)
      .firstOrNull;

  FocusNode node(T value) =>
      _nodes.putIfAbsent(value, () => FocusNode(debugLabel: '$value'));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final chosen = _chosenKey.currentContext;
      if (chosen != null) Scrollable.ensureVisible(chosen, alignment: .5);
      onReady();
    });
  }

  /// Called once the options are on screen.
  void onReady() {}

  @override
  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  Widget searchField({required bool autofocus}) => CTextField(
    variant: CTextFieldVariant.secondary,
    placeholder: select.searchPlaceholder,
    autofocus: autofocus,
    leading: const GlyphIcon(Glyph.search, size: 18),
    textInputAction: TextInputAction.search,
    onChanged: (value) => setState(() => _query = value),
    onSubmitted: (_) {
      final first = found.where((option) => option.enabled).firstOrNull;
      if (first != null && _query.isNotEmpty) onChosen(first.value);
    },
  );

  List<Widget> rows(CMenuStyle style) {
    final options = found;
    final theme = CTheme.of(context);
    if (options.isEmpty) {
      return [
        Padding(
          padding: style.itemPadding!,
          child: Text(
            select.emptyLabel,
            style: theme.typography.base.copyWith(color: theme.colors.muted),
          ),
        ),
      ];
    }
    return [
      for (final option in options)
        KeyedSubtree(
          key: option.value == select.value
              ? _chosenKey
              : ValueKey<T>(option.value),
          child: MenuRow(
            style: style,
            focusNode: node(option.value),
            leading: option.leading,
            description: option.description == null
                ? null
                : Text(option.description!),
            enabled: option.enabled,
            selected: option.value == select.value,
            exclusive: true,
            onPressed: () => onChosen(option.value),
            child: Text(option.label),
          ),
        ),
    ];
  }
}

class _MenuOptions<T> extends StatefulWidget {
  const new({
    required this.select,
    required this.style,
    required this.onChosen,
  });

  final CSelect<T> select;
  final CMenuStyle style;
  final ValueChanged<T> onChosen;

  @override
  State<_MenuOptions<T>> createState() => _MenuOptionsState<T>();
}

class _MenuOptionsState<T> extends State<_MenuOptions<T>>
    with _Options<T, _MenuOptions<T>> {
  String _typed = '';
  Timer? _typing;

  @override
  CSelect<T> get select => widget.select;

  @override
  ValueChanged<T> get onChosen => widget.onChosen;

  @override
  void onReady() {
    if (select.searchable) return;
    final first = select.options.where((option) => option.enabled).firstOrNull;
    final value = chosen?.value ?? first?.value;
    if (value is T) node(value).requestFocus();
  }

  @override
  void dispose() {
    _typing?.cancel();
    super.dispose();
  }

  /// Jumps to the option that starts with what is typed.
  KeyEventResult _type(FocusNode _, KeyEvent event) {
    final character = event.character;
    if (select.searchable ||
        event is KeyUpEvent ||
        character == null ||
        character.codeUnitAt(0) < 0x20 ||
        character == ' ' && _typed.isEmpty ||
        HardwareKeyboard.instance.isControlPressed ||
        HardwareKeyboard.instance.isMetaPressed) {
      return KeyEventResult.ignored;
    }
    _typing?.cancel();
    _typing = Timer(const Duration(milliseconds: 800), () => _typed = '');
    _typed += character.toLowerCase();
    for (final option in select.options) {
      if (option.enabled && option.label.toLowerCase().startsWith(_typed)) {
        node(option.value).requestFocus();
        break;
      }
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) => Focus(
    canRequestFocus: false,
    skipTraversal: true,
    onKeyEvent: _type,
    child: MenuPanel(
      style: widget.style,
      header: select.searchable
          ? Padding(
              padding: EdgeInsets.all(widget.style.padding!)
                  .copyWith(bottom: 0),
              child: searchField(autofocus: true),
            )
          : null,
      children: rows(widget.style),
    ),
  );
}

class _SheetOptions<T> extends StatefulWidget {
  const new({required this.select, required this.onChosen});

  final CSelect<T> select;
  final ValueChanged<T> onChosen;

  @override
  State<_SheetOptions<T>> createState() => _SheetOptionsState<T>();
}

class _SheetOptionsState<T> extends State<_SheetOptions<T>>
    with _Options<T, _SheetOptions<T>> {
  @override
  CSelect<T> get select => widget.select;

  @override
  ValueChanged<T> get onChosen => widget.onChosen;

  @override
  Widget build(BuildContext context) {
    final style = resolveMenuStyle(context, select.menuStyle);
    final title = select.label ?? select.placeholder;
    return CSheet(
      title: title == null ? null : Text(title),
      description: select.searchable
          ? Padding(
              padding: const EdgeInsets.only(top: 6),
              child: searchField(autofocus: false),
            )
          : null,
      // Lines the labels up with the title, and leaves room for the highlight.
      childPadding: const EdgeInsets.symmetric(horizontal: 10),
      child: CallbackShortcuts(
        bindings: menuKeys,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows(
            style.merge(
              const CMenuStyle(
                itemPadding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
