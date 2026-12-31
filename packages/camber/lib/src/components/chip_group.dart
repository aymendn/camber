import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/chip.dart';
import 'package:camber/src/components/form.dart';
import 'package:camber/src/components/skeleton.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/primitives/field_frame.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/scroll.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// How the chips in a [CChipGroup] are laid out.
enum CChipGroupLayout {
  /// Flows onto new lines when there is no more room.
  wrap,

  /// Stays on one scrolling row, with faded edges when more chips are off
  /// screen.
  scroll,
}

/// The look of a [CChipGroup].
@immutable
class CChipGroupStyle extends CStyle<CChipGroupStyle> {
  /// Creates a partial style.
  const new({this.chip, this.gap});

  /// Applied to every chip in the group.
  final CChipStyle? chip;

  /// The space between chips.
  final double? gap;

  @override
  CChipGroupStyle merge(CChipGroupStyle closer) => CChipGroupStyle(
    chip: closer.chip == null ? chip : chip?.merge(closer.chip!) ?? closer.chip,
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [chip, gap];
}

/// A group of filter or choice chips, with single or multiple selection,
/// wrapping or horizontal scrolling, loading skeletons and form validation.
///
/// ```dart
/// CChipGroup(
///   label: 'Category',
///   value: category,
///   onChanged: (value) => setState(() => category = value),
///   options: const [
///     COption('All', value: 'all'),
///     COption('Design', value: 'design'),
///     COption('Code', value: 'code'),
///   ],
/// )
/// ```
///
/// Use [CChipGroup.multiple] to pick several options at once.
class CChipGroup<T extends Object> extends StatelessWidget {
  /// Creates a single-choice chip group. Disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.options,
    this.onCleared,
    this.label,
    this.description,
    this.error,
    this.validator,
    this.variant = CVariant.soft,
    this.color,
    this.size = CSize.md,
    this.layout = CChipGroupLayout.wrap,
    this.loading = false,
    this.optionsError,
    this.onRetry,
    this.semanticLabel,
    this.style,
    super.key,
  }) : _values = null,
       _onAllChanged = null,
       _allValidator = null,
       max = null;

  /// Creates a multi-choice chip group, up to [max] selections.
  const new multiple({
    required Set<T> value,
    required ValueChanged<Set<T>>? onChanged,
    required this.options,
    this.max,
    this.label,
    this.description,
    this.error,
    FormFieldValidator<Set<T>>? validator,
    this.variant = CVariant.soft,
    this.color,
    this.size = CSize.md,
    this.layout = CChipGroupLayout.wrap,
    this.loading = false,
    this.optionsError,
    this.onRetry,
    this.semanticLabel,
    this.style,
    super.key,
  }) : assert(max == null || max > 0, 'max must be positive.'),
       value = null,
       onChanged = null,
       onCleared = null,
       validator = null,
       _values = value,
       _onAllChanged = onChanged,
       _allValidator = validator;

  /// The chosen option, or null for none.
  final T? value;

  /// Called with the newly chosen option.
  final ValueChanged<T>? onChanged;

  /// Called when the user presses the already-selected chip to clear it.
  final VoidCallback? onCleared;

  final Set<T>? _values;
  final ValueChanged<Set<T>>? _onAllChanged;
  final FormFieldValidator<Set<T>>? _allValidator;

  /// What to choose from.
  final List<COption<T>> options;

  /// The most options that can be chosen in [CChipGroup.multiple].
  final int? max;

  /// Shown above the chips.
  final String? label;

  /// Shown below the chips, unless there is an [error].
  final String? description;

  /// What is wrong with the current choice.
  final String? error;

  /// Returns what is wrong with the choice, or null. See [CValidators].
  final FormFieldValidator<T>? validator;

  /// How much each chip stands out.
  final CVariant variant;

  /// The accent of chosen chips. The theme accent by default.
  final CColor? color;

  /// The size of each chip.
  final CSize size;

  /// Whether chips wrap across lines or scroll on a single row.
  final CChipGroupLayout layout;

  /// Shows loading placeholders in place of the chips.
  final bool loading;

  /// Shown with a retry button when loading the [options] failed.
  final String? optionsError;

  /// Called when the user presses retry after [optionsError].
  final FutureOr<void> Function()? onRetry;

  /// Names the group for screen readers.
  final String? semanticLabel;

  /// Changes the look of this group only.
  final CChipGroupStyle? style;

  bool get _multiple => _values != null;
  bool get _enabled => _multiple ? _onAllChanged != null : onChanged != null;

  bool _isSelected(T item) =>
      _multiple ? _values!.contains(item) : value == item;

  void _press(T item) {
    if (_multiple) {
      final next = {..._values!};
      if (!next.remove(item)) {
        if (max != null && next.length >= max!) return;
        next.add(item);
      }
      _onAllChanged!(next);
      return;
    }
    if (value == item) {
      onCleared?.call();
    } else {
      onChanged!(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_multiple) {
      return validated<Set<T>>(
        value: _values,
        validator: _allValidator,
        error: error,
        builder: _build,
      );
    }
    return validated<T>(
      value: value,
      validator: validator,
      error: error,
      builder: _build,
    );
  }

  Widget _build(BuildContext context, String? error) {
    final theme = CTheme.of(context);
    final style = theme.style(const CChipGroupStyle(gap: 8), this.style);
    final gap = style.gap!;

    Widget content;
    if (loading) {
      content = _skeletons(gap);
    } else if (optionsError != null) {
      content = _errorRow(context, optionsError!);
    } else {
      final atMax = _multiple && max != null && _values!.length >= max!;
      final chipStyle = style.chip;
      final selectedStyle = color == null
          ? chipStyle
          : (chipStyle ?? const CChipStyle()).merge(
              CChipStyle(selected: CStateStyle(color: color)),
            );

      final chips = [
        for (final option in options)
          _chip(
            theme.disabledOpacity,
            option,
            selected: _isSelected(option.value),
            atMax: atMax,
            chipStyle: selectedStyle,
          ),
      ];
      content = _arrange(chips, gap);
    }

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel ?? label,
      child: CFieldFrame(
        label: label,
        description: description,
        error: error,
        enabled: _enabled || loading || optionsError != null,
        child: content,
      ),
    );
  }

  Widget _chip(
    double disabledOpacity,
    COption<T> option, {
    required bool selected,
    required bool atMax,
    required CChipStyle? chipStyle,
  }) {
    final canPress = _enabled && option.enabled && (!atMax || selected);
    final dim = _enabled && (!option.enabled || (atMax && !selected));
    final chip = CChip(
      option.label,
      variant: variant,
      size: size,
      leading: option.leading,
      selected: selected,
      style: chipStyle,
      onPressed: canPress ? () => _press(option.value) : null,
    );
    return dim ? Opacity(opacity: disabledOpacity, child: chip) : chip;
  }

  Widget _arrange(List<Widget> children, double gap) => switch (layout) {
    CChipGroupLayout.wrap => Wrap(
      spacing: gap,
      runSpacing: gap,
      children: children,
    ),
    CChipGroupLayout.scroll => CScrollRow(
      spacing: gap,
      shadow: true,
      children: children,
    ),
  };

  Widget _skeletons(double gap) {
    final (height, radius) = switch (size) {
      CSize.sm => (24.0, const CRadius.scaled(.5)),
      CSize.md => (30.0, const CRadius.scaled(2 / 3)),
      CSize.lg => (36.0, CRadius.lg),
    };
    const widths = [72.0, 96.0, 64.0, 84.0];
    return CSkeletonGroup(
      child: _arrange([
        for (final width in widths)
          CSkeleton(width: width, height: height, radius: radius),
      ], gap),
    );
  }

  Widget _errorRow(BuildContext context, String message) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final danger = theme.colors.tone(CColor.danger);
    final text = message.trim().isEmpty ? labels.loadFailed : message;
    return Row(
      spacing: 8,
      children: [
        GlyphIcon(Glyph.alert, size: 18, color: danger.softForeground),
        Expanded(
          child: Text(
            text,
            style: theme.text.sm.copyWith(color: danger.softForeground),
          ),
        ),
        if (onRetry case final retry?)
          CButton(
            labels.retry,
            variant: CVariant.soft,
            size: CSize.sm,
            onPressed: retry,
          ),
      ],
    );
  }
}
