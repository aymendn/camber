import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/text_selection.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// How a [CTextField] sits on the page.
enum CTextFieldVariant {
  /// Raised, for forms on the page.
  primary,

  /// A translucent inset, for forms inside cards and dialogs.
  secondary,
}

/// The look of a [CTextField].
@immutable
class CTextFieldStyle extends CStyle<CTextFieldStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.placeholder,
    this.border,
    this.radius,
    this.height,
    this.padding,
    this.textStyle,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The text being edited.
  final Color? foreground;

  /// The placeholder and the icons.
  final Color? placeholder;

  /// The outline.
  final BorderSide? border;

  /// The corner radius.
  final double? radius;

  /// The height of a single line field. Grows if large text needs more room.
  final double? height;

  /// The space on the left and right.
  final double? padding;

  /// The text. Its color is ignored in favor of [foreground].
  final TextStyle? textStyle;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CTextFieldStyle merge(CTextFieldStyle? other) => other == null
      ? this
      : CTextFieldStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          placeholder: other.placeholder ?? placeholder,
          border: other.border ?? border,
          radius: other.radius ?? radius,
          height: other.height ?? height,
          padding: other.padding ?? padding,
          textStyle: textStyle?.merge(other.textStyle) ?? other.textStyle,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    placeholder,
    border,
    radius,
    height,
    padding,
    textStyle,
    ...?shadows,
  ];
}

/// Lets the user type text.
class CTextField extends StatefulWidget {
  /// Creates a text field.
  const new({
    this.controller,
    this.focusNode,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.trailing,
    this.variant = CTextFieldVariant.primary,
    this.enabled = true,
    this.readOnly = false,
    this.obscureText = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.onChanged,
    this.onSubmitted,
    this.style,
    super.key,
  });

  /// Holds the text. The field makes its own if there is none.
  final TextEditingController? controller;

  /// Controls the keyboard focus.
  final FocusNode? focusNode;

  /// Shown above the field.
  final String? label;

  /// Shown below the field, unless there is an [error].
  final String? description;

  /// What is wrong with the current text. Also highlights the field.
  final String? error;

  /// Shown while the field is empty.
  final String? placeholder;

  /// Shown before the text, usually an icon.
  final Widget? leading;

  /// Shown after the text, such as an icon or a small button.
  final Widget? trailing;

  /// How the field sits on the page.
  final CTextFieldVariant variant;

  /// Whether the field can be used.
  final bool enabled;

  /// Whether the text can be selected but not changed.
  final bool readOnly;

  /// Whether to hide the text, for passwords.
  final bool obscureText;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// How many lines to show before scrolling. Null for no limit.
  final int? maxLines;

  /// Which keyboard to show.
  final TextInputType? keyboardType;

  /// The action button on the keyboard.
  final TextInputAction? textInputAction;

  /// When the keyboard switches to capitals.
  final TextCapitalization textCapitalization;

  /// What the system can fill in, such as [AutofillHints.email].
  final Iterable<String>? autofillHints;

  /// Restricts or formats what is typed.
  final List<TextInputFormatter>? inputFormatters;

  /// Called on every edit.
  final ValueChanged<String>? onChanged;

  /// Called when the user is done typing.
  final ValueChanged<String>? onSubmitted;

  /// Changes the look of this field only.
  final CTextFieldStyle? style;

  @override
  State<CTextField> createState() => _CTextFieldState();
}

class _CTextFieldState extends State<CTextField>
    implements TextSelectionGestureDetectorBuilderDelegate {
  static final _selectionControls = CamberSelectionControls();

  late final _gestures = TextSelectionGestureDetectorBuilder(delegate: this);
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  @override
  final GlobalKey<EditableTextState> editableTextKey = GlobalKey();

  @override
  bool get forcePressEnabled => false;

  @override
  bool get selectionEnabled => widget.enabled;

  bool _showHandles = false;

  @override
  void dispose() {
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _selectionChanged(
    TextSelection selection,
    SelectionChangedCause? cause,
  ) {
    final show =
        isTouchPlatform &&
        cause != SelectionChangedCause.keyboard &&
        _controller.text.isNotEmpty &&
        (cause == SelectionChangedCause.longPress ||
            cause == SelectionChangedCause.drag ||
            !selection.isCollapsed ||
            cause == SelectionChangedCause.tap);
    if (show != _showHandles) setState(() => _showHandles = show);
    if (cause == SelectionChangedCause.longPress) {
      editableTextKey.currentState?.bringIntoView(selection.base);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final type = theme.typography;
    final danger = colors.tone(CColor.danger);
    final error = widget.error;
    final primary = widget.variant == CTextFieldVariant.primary;
    final style = theme.resolveStyle(
      CTextFieldStyle(
        background: primary ? colors.field : colors.fill,
        foreground: colors.foreground,
        placeholder: colors.muted,
        border: BorderSide.none,
        radius: theme.radii.field,
        height: 48,
        padding: 14,
        textStyle: type.base,
        shadows: primary ? theme.shadows.field : const [],
      ),
      when: [widget.variant],
      style: widget.style,
    );
    final label = widget.label;
    final below = error ?? widget.description;

    return Opacity(
      opacity: widget.enabled ? 1 : theme.disabledOpacity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          if (label != null)
            // The field itself carries the label for screen readers.
            ExcludeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  label,
                  style: type.base.medium.copyWith(
                    color: error == null
                        ? colors.foreground
                        : danger.softForeground,
                  ),
                ),
              ),
            ),
          ListenableBuilder(
            listenable: _focusNode,
            builder: (context, child) => SpringBuilder(
              target: _focusNode.hasFocus ? 1 : 0,
              builder: (context, focus, child) => FocusRing(
                visible: focus,
                radius: style.radius!,
                gap: -1,
                color: error == null ? null : danger.solid,
                child: child!,
              ),
              child: child,
            ),
            child: _field(context, style, error == null ? null : danger.solid),
          ),
          if (below != null)
            Semantics(
              liveRegion: error != null,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  below,
                  style: type.sm.copyWith(
                    color: error == null ? colors.muted : danger.softForeground,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _field(BuildContext context, CTextFieldStyle style, Color? danger) {
    final colors = CTheme.of(context).colors;
    final text = style.textStyle!.copyWith(color: style.foreground);
    final multiline = widget.maxLines != 1;
    final leading = widget.leading;
    final trailing = widget.trailing;
    final placeholder = widget.placeholder;

    final editable = RepaintBoundary(
      child: UnmanagedRestorationScope(
        child: EditableText(
          key: editableTextKey,
          controller: _controller,
          focusNode: _focusNode,
          readOnly: widget.readOnly || !widget.enabled,
          obscureText: widget.obscureText,
          autofocus: widget.autofocus,
          maxLines: widget.maxLines,
          minLines: multiline ? 3 : null,
          keyboardType: widget.keyboardType,
          textInputAction: widget.textInputAction,
          textCapitalization: widget.textCapitalization,
          autofillHints: widget.autofillHints,
          inputFormatters: widget.inputFormatters,
          onChanged: widget.onChanged,
          onSubmitted: widget.onSubmitted,
          onSelectionChanged: _selectionChanged,
          selectionControls: isTouchPlatform ? _selectionControls : null,
          showSelectionHandles: _showHandles,
          contextMenuBuilder: buildContextMenu,
          rendererIgnoresPointer: true,
          style: text,
          cursorColor: danger ?? colors.accent,
          backgroundCursorColor: colors.muted,
          cursorRadius: const Radius.circular(2),
          cursorOpacityAnimates: true,
          selectionColor: (danger ?? colors.accent).withValues(alpha: .28),
          keyboardAppearance: colors.brightness,
        ),
      ),
    );

    return MouseRegion(
      cursor: widget.enabled
          ? SystemMouseCursors.text
          : SystemMouseCursors.basic,
      child: IgnorePointer(
        ignoring: !widget.enabled,
        child: TextFieldTapRegion(
          child: Semantics(
            container: true,
            label: widget.label,
            enabled: widget.enabled,
            child: _gestures.buildGestureDetector(
              behavior: HitTestBehavior.opaque,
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
                      vertical: multiline ? 12 : 4,
                    ),
                    child: IconTheme.merge(
                      data: IconThemeData(color: style.placeholder, size: 20),
                      child: Row(
                        crossAxisAlignment: multiline
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        spacing: 10,
                        children: [
                          ?leading,
                          Expanded(
                            child: Stack(
                              children: [
                                if (placeholder != null)
                                  ValueListenableBuilder(
                                    valueListenable: _controller,
                                    builder: (context, value, child) =>
                                        Visibility.maintain(
                                          visible: value.text.isEmpty,
                                          child: child!,
                                        ),
                                    child: Text(
                                      placeholder,
                                      maxLines: multiline ? null : 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: text.copyWith(
                                        color: style.placeholder,
                                      ),
                                    ),
                                  ),
                                editable,
                              ],
                            ),
                          ),
                          ?trailing,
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
