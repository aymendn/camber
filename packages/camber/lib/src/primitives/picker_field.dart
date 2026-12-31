// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'package:camber/src/components/field_style.dart';
import 'package:camber/src/components/popover.dart';
import 'package:camber/src/components/select.dart';
import 'package:camber/src/components/sheet.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// A field that opens a picker, in a sheet on phones and a popover elsewhere.
class PickerField extends StatefulWidget {
  const new({
    required this.text,
    required this.glyph,
    required this.enabled,
    required this.picker,
    required this.maxWidth,
    required this.variant,
    this.maxLines = 1,
    this.label,
    this.description,
    this.error,
    this.placeholder,
    this.leading,
    this.onCleared,
    this.focusNode,
    this.presentation = CPresentation.adaptive,
    this.style,
    super.key,
  });

  /// What is chosen, or null for nothing.
  final String? text;
  final Glyph glyph;
  final bool enabled;

  /// Builds what opens. The callback closes it.
  final Widget Function(BuildContext context, VoidCallback close) picker;
  final double maxWidth;
  final CFieldVariant variant;
  final int maxLines;
  final String? label;
  final String? description;
  final String? error;
  final String? placeholder;
  final Widget? leading;
  final VoidCallback? onCleared;
  final FocusNode? focusNode;

  /// Whether it opens next to the field or as a sheet.
  final CPresentation presentation;
  final CFieldStyle? style;

  @override
  State<PickerField> createState() => _PickerFieldState();
}

class _PickerFieldState extends State<PickerField> {
  final _popup = CPopupController();
  bool _sheetOpen = false;

  @override
  void dispose() {
    _popup.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_sheetOpen) return;
    final sheet = switch (widget.presentation) {
      CPresentation.menu => false,
      CPresentation.sheet => true,
      CPresentation.adaptive => MediaQuery.sizeOf(context).width < 600,
    };
    if (!sheet) return _popup.toggle();
    setState(() => _sheetOpen = true);
    final title = widget.label ?? widget.placeholder;
    await CSheet.show<void>(
      context,
      builder: (context) => CSheet(
        title: title,
        // A small phone needs all of its width for the days.
        childPadding: EdgeInsets.symmetric(
          horizontal: MediaQuery.sizeOf(context).width < 360 ? 6 : 16,
        ),
        child: widget.picker(context, () => Navigator.pop(context)),
      ),
    );
    if (mounted) setState(() => _sheetOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    final style = resolveFieldStyle(
      context,
      widget.variant,
      outer: widget.style,
    );
    return CFieldFrame(
      enabled: widget.enabled,
      label: widget.label,
      labelStyle: style.label,
      description: widget.description,
      error: widget.error,
      child: CPopover(
        controller: _popup,
        align: .start,
        gap: 6,
        style: CPopoverStyle(
          maxWidth: widget.maxWidth,
          maxHeight: 640,
          panel: const .new(padding: EdgeInsets.all(12)),
        ),
        builder: (context, popup) => ListenableBuilder(
          listenable: popup,
          builder: (context, _) => CallbackShortcuts(
            bindings: {
              if (widget.enabled && !popup.isOpen)
                for (final key in [
                  LogicalKeyboardKey.arrowDown,
                  LogicalKeyboardKey.arrowUp,
                ])
                  SingleActivator(key): _open,
            },
            child: _trigger(context, style, open: popup.isOpen || _sheetOpen),
          ),
        ),
        content: (context) => widget.picker(context, _popup.close),
      ),
    );
  }

  Widget _trigger(
    BuildContext context,
    CFieldStyle style, {
    required bool open,
  }) {
    final text = widget.text;
    final clear = widget.onCleared != null && widget.enabled && text != null;
    final field = MergeSemantics(
      child: Semantics(
        label: widget.label,
        value: text ?? widget.placeholder,
        expanded: open,
        child: CPressable(
          focusNode: widget.focusNode,
          pressedScale: .995,
          onPressed: widget.enabled ? _open : null,
          builder: (context, state) => FieldBox(
            style: style,
            focused: open || state.states.contains(WidgetState.focused),
            enabled: widget.enabled,
            error: widget.error != null,
            child: Row(
              spacing: 10,
              children: [
                ?widget.leading,
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(
                      text ?? widget.placeholder ?? '',
                      maxLines: widget.maxLines,
                      overflow: TextOverflow.ellipsis,
                      style: text == null
                          ? TextStyle(color: style.placeholder!.of(context))
                          : null,
                    ),
                  ),
                ),
                if (clear) const SizedBox(width: 18),
                GlyphIcon(widget.glyph, size: 18),
              ],
            ),
          ),
        ),
      ),
    );
    if (!clear) return field;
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
}
