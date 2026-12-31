import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/menu.dart';
import 'package:camber/src/components/sheet.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/components/text_field.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/menu_panel.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Where choices show up.
enum CPresentation {
  /// In a [sheet] on phones, and in a [menu] on larger screens.
  adaptive,

  /// Next to the field.
  menu,

  /// In a bottom sheet.
  sheet,
}

/// Finds options for what the user typed.
typedef COptionSearch<T extends Object> = FutureOr<List<COption<T>>> Function(
  String query,
);

/// The look of a [CSelect].
///
/// `CFieldStyle` and `CMenuStyle` already apply to it. Use this to make selects
/// different from other fields and menus.
@immutable
class CSelectStyle extends CStyle<CSelectStyle> {
  /// Creates a partial style.
  const new({this.field, this.menu, this.tag, this.sheet, this.searchField});

  /// The field that opens the options.
  final CFieldStyle? field;

  /// The options.
  final CMenuStyle? menu;

  /// Each choice in the field of a [CSelect.multiple].
  final CPartStyle? tag;

  /// The sheet with the options, on a phone.
  final CSheetStyle? sheet;

  /// The field to search in.
  final CFieldStyle? searchField;

  @override
  CSelectStyle merge(CSelectStyle closer) => CSelectStyle(
    field: closer.field == null
        ? field
        : field?.merge(closer.field!) ?? closer.field,
    menu: closer.menu == null ? menu : menu?.merge(closer.menu!) ?? closer.menu,
    tag: CPartStyle.merge(tag, closer.tag),
    sheet: mergeStyle(sheet, closer.sheet),
    searchField: mergeStyle(searchField, closer.searchField),
  );

  @override
  List<Object?> get props => [field, menu, tag, sheet, searchField];
}

/// Lets the user choose from many options.
///
/// ```dart
/// CSelect(
///   label: 'Country',
///   placeholder: 'Choose one',
///   value: country,
///   onChanged: (value) => setState(() => country = value),
///   options: const [
///     COption('Japan', value: 'jp'),
///     COption('Morocco', value: 'ma'),
///   ],
/// )
/// ```
///
/// With the keyboard, the arrows move between options and typing jumps to one.
class CSelect<T extends Object> extends StatefulWidget {
  /// Creates a select. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.options,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.placeholder,
    this.leading,
    this.searchable = false,
    this.onSearch,
    this.searchFilter,
    this.searchDebounce = const Duration(milliseconds: 250),
    this.optionBuilder,
    this.selectedBuilder,
    this.loading = false,
    this.optionsError,
    this.onRetry,
    this.onCleared,
    this.footer,
    this.variant = CFieldVariant.surface,
    this.presentation = CPresentation.adaptive,
    this.focusNode,
    this.style,
    super.key,
  }) : maxVisibleTags = null,
       _values = null,
       _onAllChanged = null,
       _allValidator = null,
       max = null;

  /// Creates a select where any number of options can be chosen, up to [max].
  const new multiple({
    required Set<T> value,
    required ValueChanged<Set<T>>? onChanged,
    required this.options,
    this.label,
    this.description,
    this.error,
    FormFieldValidator<Set<T>>? validator,
    this.placeholder,
    this.leading,
    this.searchable = false,
    this.onSearch,
    this.searchFilter,
    this.searchDebounce = const Duration(milliseconds: 250),
    this.optionBuilder,
    this.selectedBuilder,
    this.loading = false,
    this.optionsError,
    this.onRetry,
    this.onCleared,
    this.footer,
    this.max,
    this.maxVisibleTags,
    this.variant = CFieldVariant.surface,
    this.presentation = CPresentation.adaptive,
    this.focusNode,
    this.style,
    super.key,
  }) : value = null,
       onChanged = null,
       validator = null,
       _values = value,
       _onAllChanged = onChanged,
       _allValidator = validator;

  /// The chosen option, or null for none.
  final T? value;

  /// Called with the newly chosen option.
  final ValueChanged<T>? onChanged;

  final Set<T>? _values;
  final ValueChanged<Set<T>>? _onAllChanged;
  final FormFieldValidator<Set<T>>? _allValidator;

  /// What to choose from.
  final List<COption<T>> options;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the current choice. Also highlights the field.
  final String? error;

  /// Returns what is wrong with the choice, or null. See [CValidators].
  final FormFieldValidator<T>? validator;

  /// Shown while nothing is chosen.
  final String? placeholder;

  /// Shown before the text. Replaced by the one of the chosen option, if it has
  /// one.
  final Widget? leading;

  /// Whether to show a search field above the options.
  final bool searchable;

  /// Finds options somewhere else, such as on your server. Implies
  /// [searchable].
  ///
  /// It waits until the user stops typing, and drops answers that come too
  /// late. While nothing is typed, [options] are shown, or what this returns
  /// for an empty text if there are none. If it throws, the menu shows an error
  /// with a retry button.
  final COptionSearch<T>? onSearch;

  /// Whether an option matches what was typed, when [searchable]. By default,
  /// its label has to contain it.
  final bool Function(COption<T> option, String query)? searchFilter;

  /// How long to wait for the next letter before calling [onSearch].
  final Duration searchDebounce;

  /// Builds an option in the list, in place of its label and description.
  /// Screen readers still say those.
  final Widget Function(BuildContext context, COption<T> option)? optionBuilder;

  /// Builds what the field shows for the selected options.
  final Widget Function(BuildContext context, List<COption<T>> selected)?
  selectedBuilder;

  /// Whether [options] are currently loading. Shows a spinner in the field and
  /// inside the options panel.
  final bool loading;

  /// Shown inside the options panel when loading [options] failed.
  final String? optionsError;

  /// Called from the retry button when [optionsError] is shown.
  final FutureOr<void> Function()? onRetry;

  /// Shows a button to choose nothing again, and is called when it is pressed.
  final VoidCallback? onCleared;

  /// Shown below the options, such as a `CMenuItem('Create new…')`.
  final Widget? footer;

  /// The most options that can be chosen.
  final int? max;

  /// How many selected options to show. The rest becomes a number.
  final int? maxVisibleTags;

  /// How the field sits on the page.
  final CFieldVariant variant;

  /// Where the options show up.
  final CPresentation presentation;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this select only.
  final CSelectStyle? style;

  bool get _multiple => _values != null;
  bool get _enabled => _multiple ? _onAllChanged != null : onChanged != null;
  bool get _searchable => searchable || onSearch != null;
  Set<T> get _chosen => _values ?? {?value};

  @override
  State<CSelect<T>> createState() => _CSelectState<T>();
}

class _SelectBox<T extends Object> extends ChangeNotifier {
  new(this.value);

  CSelect<T> value;
  bool _scheduled = false;

  void update(CSelect<T> next, {required bool notify}) {
    value = next;
    if (!notify || !hasListeners || _scheduled) return;
    _scheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scheduled = false;
      if (hasListeners) notifyListeners();
    });
  }
}

class _CSelectState<T extends Object> extends State<CSelect<T>> {
  final _popup = CPopupController();
  late final _selectBox = _SelectBox<T>(widget);
  bool _sheetOpen = false;

  /// Options that a search found. The chosen one may not be in the list
  /// anymore, but still has a label.
  final Map<T, COption<T>> _found = {};

  @override
  void didUpdateWidget(CSelect<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    _selectBox.update(widget, notify: _sheetOpen);
  }

  List<COption<T>> get _selected => [
    for (final value in widget._chosen)
      ?widget.options.where((o) => o.value == value).firstOrNull ??
          _found[value],
  ];

  bool get _usesSheet => switch (widget.presentation) {
    CPresentation.menu => false,
    CPresentation.sheet => true,
    CPresentation.adaptive => MediaQuery.sizeOf(context).width < 600,
  };

  @override
  void dispose() {
    _selectBox.dispose();
    _popup.dispose();
    super.dispose();
  }

  void _choose(Set<T> values) {
    if (widget._multiple) return widget._onAllChanged?.call(values);
    final value = values.first;
    if (value != widget.value) widget.onChanged?.call(value);
  }

  void _untag(T value) =>
      widget._onAllChanged?.call({...widget._chosen}..remove(value));

  Future<void> _open(CMenuStyle style, CSelectStyle own) async {
    if (!_usesSheet) return _popup.toggle();
    setState(() => _sheetOpen = true);
    final long = widget._searchable || widget.options.length > 8;
    final chosen = await CSheet.show<Set<T>>(
      context,
      detents: long ? const [.fraction(.6), .fraction(1)] : const [.fit],
      style: own.sheet,
      builder: (context) => _Options(
        selectBox: _selectBox,
        style: style,
        searchStyle: own.searchField,
        sheet: true,
        found: _found,
        onChosen: widget._multiple
            ? _choose
            : (values) => Navigator.pop(context, values),
        close: () => Navigator.pop(context),
      ),
    );
    if (!mounted) return;
    setState(() => _sheetOpen = false);
    if (chosen != null) _choose(chosen);
  }

  @override
  Widget build(BuildContext context) => widget._multiple
      ? validated<Set<T>>(
          value: widget._values,
          validator: widget._allValidator,
          error: widget.error,
          builder: _build,
        )
      : validated<T>(
          value: widget.value,
          validator: widget.validator,
          error: widget.error,
          builder: _build,
        );

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CSelectStyle(
        tag: .new(
          background: .neutral,
          radius: .sm,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          text: theme.text.sm.medium,
        ),
      ),
      widget.style,
    );
    final field = resolveFieldStyle(
      context,
      widget.variant,
      outer: style.field,
    );
    final menu = resolveMenuStyle(context, outer: style.menu);

    return CFieldFrame(
      enabled: widget._enabled,
      label: widget.label,
      labelStyle: field.label,
      description: widget.description,
      error: error,
      child: CPopup(
        controller: _popup,
        matchWidth: true,
        bindings: {...menuKeys, if (!widget._searchable) ...menuEdgeKeys},
        maxWidth: menu.maxWidth!,
        maxHeight: menu.maxHeight!,
        builder: (context, popup) => CallbackShortcuts(
          bindings: {
            if (widget._enabled && !popup.isOpen)
              for (final key in [
                LogicalKeyboardKey.arrowDown,
                LogicalKeyboardKey.arrowUp,
              ])
                SingleActivator(key): () => _open(menu, style),
          },
          child: ListenableBuilder(
            listenable: popup,
            builder: (context, _) => _trigger(
              context,
              field,
              style.tag!,
              wrong: error != null,
              open: popup.isOpen || _sheetOpen,
              onPressed: () => _open(menu, style),
            ),
          ),
        ),
        content: (context) => _Options(
          selectBox: _selectBox,
          style: menu,
          searchStyle: style.searchField,
          sheet: false,
          found: _found,
          onChosen: (values) {
            if (!widget._multiple) _popup.close();
            _choose(values);
          },
          close: _popup.close,
        ),
      ),
    );
  }

  Widget _trigger(
    BuildContext context,
    CFieldStyle style,
    CPartStyle tag, {
    required bool wrong,
    required bool open,
    required VoidCallback onPressed,
  }) {
    final selected = _selected;
    final tags = widget._multiple && selected.isNotEmpty;
    final shown = selected.take(widget.maxVisibleTags ?? selected.length);
    final labels = CLabels.of(context);
    final rest = selected.length - shown.length;
    final leading =
        (widget._multiple ? null : selected.firstOrNull?.leading) ??
        widget.leading;
    final text = selected.isEmpty
        ? widget.placeholder ?? ''
        : selected.map((option) => option.label).join(', ');
    final clear =
        widget.onCleared != null && widget._enabled && selected.isNotEmpty;

    final field = MergeSemantics(
      child: Semantics(
        label: widget.label,
        value: text,
        expanded: open,
        child: CPressable(
          focusNode: widget.focusNode,
          pressedScale: .995,
          onPressed: widget._enabled ? onPressed : null,
          builder: (context, state) => FieldBox(
            style: style,
            focused: open || state.states.contains(WidgetState.focused),
            enabled: widget._enabled,
            error: wrong,
            child: Row(
              spacing: 10,
              children: [
                ?leading,
                Expanded(
                  child: ExcludeSemantics(
                    child: selected.isNotEmpty && widget.selectedBuilder != null
                        ? widget.selectedBuilder!(context, selected)
                        : tags
                        ? Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final option in shown) _tag(option, tag),
                                if (rest > 0)
                                  CSurface(
                                    style: tag,
                                    child: Text(
                                      '+${labels.formatNumber(rest)}',
                                    ),
                                  ),
                              ],
                            ),
                          )
                        : Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: selected.isEmpty
                                ? TextStyle(
                                    color: style.placeholder!.of(context),
                                  )
                                : null,
                          ),
                  ),
                ),
                if (clear) const SizedBox(width: 18),
                if (widget.loading)
                  const CSpinner(size: CSize.sm)
                else
                  CSpringBuilder(
                    target: open ? 1 : 0,
                    builder: (context, value, child) =>
                        Transform.rotate(angle: value * 3.1416, child: child),
                    child: const GlyphIcon(Glyph.chevron, size: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
    if (!clear) return field;
    // On top of the field instead of inside, so that they are two buttons for
    // screen readers as well.
    return Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        field,
        Padding(
          padding: beforeEndIcon(context, style.padding!),
          child: FieldAction(
            glyph: Glyph.close,
            label: CLabels.of(context).clear,
            onPressed: widget.onCleared,
          ),
        ),
      ],
    );
  }

  Widget _tag(COption<T> option, CPartStyle style) => CSurface(
    style: style,
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        Flexible(child: Text(option.label)),
        // For a pointer. With a keyboard or a screen reader, the list is where
        // options are turned off.
        if (widget._enabled)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => _untag(option.value),
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 4),
              child: GlyphIcon(Glyph.close, size: 14),
            ),
          ),
      ],
    ),
  );
}

/// The options, in a menu or in a sheet.
class _Options<T extends Object> extends StatefulWidget {
  const new({
    required this.selectBox,
    required this.style,
    required this.searchStyle,
    required this.sheet,
    required this.found,
    required this.onChosen,
    required this.close,
  });

  final _SelectBox<T> selectBox;
  final CMenuStyle style;
  final CFieldStyle? searchStyle;
  final bool sheet;
  final Map<T, COption<T>> found;
  final ValueChanged<Set<T>> onChosen;
  final VoidCallback close;

  @override
  State<_Options<T>> createState() => _OptionsState<T>();
}

class _OptionsState<T extends Object> extends State<_Options<T>> {
  final Map<T, FocusNode> _nodes = {};
  final GlobalKey _chosenKey = GlobalKey();
  final _searchFocus = FocusNode();

  // A sheet doesn't rebuild with the select, so it listens for updates.
  late Set<T> _chosen = {...widget.selectBox.value._chosen};

  String _query = '';
  List<COption<T>>? _results;
  bool _loading = false;
  bool _searchError = false;
  int _search = 0;
  Timer? _waiting;

  String _typed = '';
  Timer? _typing;

  CSelect<T> get _select => widget.selectBox.value;

  @override
  void initState() {
    super.initState();
    widget.selectBox.addListener(_selectUpdated);
    if (_select.onSearch != null && _select.options.isEmpty) {
      unawaited(_find('', notify: false));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final chosen = _chosenKey.currentContext;
      if (chosen != null) Scrollable.ensureVisible(chosen, alignment: .5);
      if (widget.sheet || _select._searchable) return;
      final usable = _select.options.where((option) => option.enabled);
      final value =
          _select.options
              .where((o) => o.enabled && _chosen.contains(o.value))
              .firstOrNull
              ?.value ??
          usable.firstOrNull?.value;
      if (value != null) _node(value).requestFocus();
    });
  }

  void _selectUpdated() {
    if (!mounted) return;
    setState(() => _chosen = {..._select._chosen});
  }

  @override
  void didUpdateWidget(_Options<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectBox != widget.selectBox) {
      oldWidget.selectBox.removeListener(_selectUpdated);
      widget.selectBox.addListener(_selectUpdated);
    }
    _chosen = {..._select._chosen};
  }

  @override
  void dispose() {
    widget.selectBox.removeListener(_selectUpdated);
    _waiting?.cancel();
    _typing?.cancel();
    _searchFocus.dispose();
    for (final node in _nodes.values) {
      node.dispose();
    }
    super.dispose();
  }

  FocusNode _node(T value) =>
      _nodes.putIfAbsent(value, () => FocusNode(debugLabel: '$value'));

  List<COption<T>> get _options {
    if (_results case final results?) return results;
    final query = _query.trim().toLowerCase();
    if (query.isEmpty || _select.onSearch != null) return _select.options;
    final filter = _select.searchFilter;
    if (filter != null) {
      return [
        for (final option in _select.options)
          if (filter(option, _query.trim())) option,
      ];
    }
    return [
      for (final option in _select.options)
        if (option.label.toLowerCase().contains(query)) option,
    ];
  }

  void _queryChanged(String query) {
    setState(() {
      _query = query;
      _searchError = false;
    });
    if (_select.onSearch == null) return;
    _waiting?.cancel();
    if (query.trim().isEmpty && _select.options.isNotEmpty) {
      _search++;
      return setState(() {
        _results = null;
        _loading = false;
        _searchError = false;
      });
    }
    setState(() => _loading = true);
    _waiting = Timer(_select.searchDebounce, () => _find(query));
  }

  Future<void> _find(String query, {bool notify = true}) async {
    final search = ++_search;
    if (notify) {
      setState(() {
        _loading = true;
        _searchError = false;
      });
    } else {
      _loading = true;
      _searchError = false;
    }
    final List<COption<T>> results;
    try {
      results = await _select.onSearch!(query.trim());
    } on Object {
      if (!mounted || search != _search) return;
      setState(() {
        _loading = false;
        _searchError = true;
        _results = null;
      });
      return;
    }
    if (!mounted || search != _search) return;
    setState(() {
      _loading = false;
      _searchError = false;
      _results = results;
      for (final option in results) {
        widget.found[option.value] = option;
      }
    });
  }

  void _press(T value) {
    if (_select._multiple) {
      final chosen = {..._chosen};
      if (!chosen.remove(value)) chosen.add(value);
      setState(() => _chosen = chosen);
      widget.onChosen({...chosen});
    } else {
      widget.onChosen({value});
    }
  }

  /// Jumps to the option that starts with what is typed.
  KeyEventResult _type(FocusNode _, KeyEvent event) {
    if (_select._searchable &&
        event is! KeyUpEvent &&
        event.logicalKey == LogicalKeyboardKey.arrowUp &&
        (_firstNode?.hasPrimaryFocus ?? false)) {
      _searchFocus.requestFocus();
      return KeyEventResult.handled;
    }
    final character = event.character;
    if (_select._searchable ||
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
    for (final option in _select.options) {
      if (option.enabled && option.label.toLowerCase().startsWith(_typed)) {
        _node(option.value).requestFocus();
        break;
      }
    }
    return KeyEventResult.handled;
  }

  /// The options that can be focused, from top to bottom.
  FocusNode? get _firstNode {
    for (final option in _searchError ? <COption<T>>[] : _options) {
      final node = _nodes[option.value];
      if (node != null && node.canRequestFocus) return node;
    }
    return null;
  }

  Widget _searchField({required bool autofocus}) => CallbackShortcuts(
    // Straight to the options, not to the button that clears the text.
    bindings: {
      const SingleActivator(LogicalKeyboardKey.arrowDown): () =>
          _firstNode?.requestFocus(),
    },
    child: CTextField.search(
      autofocus: autofocus,
      focusNode: _searchFocus,
      style: widget.searchStyle,
      trailing: (_loading || _select.loading)
          ? const CSpinner(size: CSize.sm)
          : null,
      onChanged: _queryChanged,
      onSubmitted: (_) {
        final first = _options.where((option) => option.enabled).firstOrNull;
        if (first != null && _query.isNotEmpty && !_loading && !_searchError) {
          _press(first.value);
        }
      },
    ),
  );

  List<Widget> _rows(BuildContext context) {
    final labels = CLabels.of(context);
    final loading = _loading || _select.loading;
    final externalError = !_searchError && _results == null
        ? _select.optionsError
        : null;
    final errorMessage = _searchError ? labels.loadFailed : externalError;
    final retry = _searchError ? () => _find(_query) : _select.onRetry;
    final showOptions = !_searchError && externalError == null;
    final options = showOptions ? _options : <COption<T>>[];
    final full =
        _select._multiple &&
        _select.max != null &&
        _chosen.length >= _select.max!;
    final first = options
        .where((option) => _chosen.contains(option.value))
        .firstOrNull;
    final itemPadding = widget.style.item!.padding!;
    return [
      if (loading && options.isEmpty)
        Padding(
          padding: itemPadding,
          child: Row(
            spacing: 10,
            children: [
              const CSpinner(size: CSize.sm),
              Expanded(
                child: Text(
                  labels.loading,
                  style: TextStyle(color: context.colors.muted),
                ),
              ),
            ],
          ),
        )
      else if (errorMessage != null)
        Padding(
          padding: itemPadding,
          child: Row(
            spacing: 10,
            children: [
              GlyphIcon(
                Glyph.alert,
                size: 18,
                color: context.colors.tone(CColor.danger).softForeground,
              ),
              Expanded(
                child: Text(
                  errorMessage.trim().isEmpty
                      ? labels.loadFailed
                      : errorMessage,
                  style: TextStyle(color: context.colors.muted),
                ),
              ),
              if (retry != null)
                CButton(
                  labels.retry,
                  size: CSize.sm,
                  variant: CVariant.soft,
                  onPressed: retry,
                ),
            ],
          ),
        )
      else if (options.isEmpty)
        CSurface(
          style: .new(padding: itemPadding),
          child: Text(
            labels.noResults,
            style: TextStyle(color: context.colors.muted),
          ),
        ),
      for (final option in options)
        KeyedSubtree(
          key: option == first ? _chosenKey : ValueKey<T>(option.value),
          child: MenuRow(
            style: MenuScope.styleOf(context),
            focusNode: _node(option.value),
            leading: option.leading,
            label: option.label,
            description: option.description,
            enabled:
                option.enabled && (!full || _chosen.contains(option.value)),
            selected: _chosen.contains(option.value),
            exclusive: !_select._multiple,
            onPressed: () => _press(option.value),
            child: _select.optionBuilder?.call(context, option),
          ),
        ),
      ?_select.footer,
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.sheet) {
      final padding = (widget.style.panel!.padding ?? EdgeInsets.zero).resolve(
        Directionality.of(context),
      );
      return MenuScope(
        style: widget.style,
        close: widget.close,
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: _type,
          child: Builder(
            builder: (context) => MenuPanel(
              style: widget.style,
              header: _select._searchable
                  ? Padding(
                      padding: padding.copyWith(bottom: 0),
                      child: _searchField(autofocus: true),
                    )
                  : null,
              children: _rows(context),
            ),
          ),
        ),
      );
    }
    return MenuScope(
      // Taller rows, which are easier to hit with a thumb.
      style: widget.style.merge(
        const CMenuStyle(
          item: .new(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 12),
          ),
        ),
      ),
      close: widget.close,
      child: CSheet(
        title: _select.label ?? _select.placeholder,
        header: _select._searchable ? _searchField(autofocus: false) : null,
        // Lines the labels up with the title, and leaves room for the
        // highlight.
        childPadding: const EdgeInsets.symmetric(horizontal: 10),
        child: CallbackShortcuts(
          bindings: menuKeys,
          child: Builder(
            builder: (context) => Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _type,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: _rows(context),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
