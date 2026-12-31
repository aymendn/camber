import 'package:camber/src/components/tooltip.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/option.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CToggleGroup].
@immutable
class CToggleGroupStyle extends CStyle<CToggleGroupStyle> {
  /// Creates a partial style.
  const new({this.group, this.item, this.gap});

  /// The box around the items.
  final CPartStyle? group;

  /// Each item. It is `selected` while it is on.
  final CPartStyle? item;

  /// The space between items.
  final double? gap;

  @override
  CToggleGroupStyle merge(CToggleGroupStyle closer) => CToggleGroupStyle(
    group: CPartStyle.merge(group, closer.group),
    item: CPartStyle.merge(item, closer.item),
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [group, item, gap];
}

/// A row of buttons that stay on, such as bold, italic and underline.
///
/// ```dart
/// CToggleGroup(
///   value: formats,
///   onChanged: (value) => setState(() => formats = value),
///   compact: true,
///   options: const [
///     COption('Bold', value: Format.bold, leading: Icon(boldIcon)),
///     COption('Italic', value: Format.italic, leading: Icon(italicIcon)),
///   ],
/// )
/// ```
///
/// Any number of them can be on. To choose exactly one, use a `CTabs` or a
/// `CRadioGroup`.
class CToggleGroup<T extends Object> extends StatelessWidget {
  /// Creates a group. It is disabled while [onChanged] is null.
  const new({
    required this.value,
    required this.onChanged,
    required this.options,
    this.compact = false,
    this.color,
    this.size = CSize.md,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The options that are on.
  final Set<T> value;

  /// Called with all options that are on now.
  final ValueChanged<Set<T>>? onChanged;

  /// What can be turned on.
  final List<COption<T>> options;

  /// Whether to show only the icon of each option. Its label becomes a tooltip,
  /// and is still read out.
  final bool compact;

  /// The color of what is on. The accent unless set.
  final CColor? color;

  /// How large it is.
  final CSize size;

  /// Names the group for screen readers.
  final String? semanticLabel;

  /// Changes the look of this group only.
  final CToggleGroupStyle? style;

  void _toggle(T option) {
    final next = {...value};
    if (!next.remove(option)) next.add(option);
    onChanged!(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(color ?? CColor.accent);
    final height = theme.scaled(switch (size) {
      CSize.sm => 32,
      CSize.md => 40,
      CSize.lg => 48,
    });
    final style = theme.style(
      CToggleGroupStyle(
        item: .new(
          radius: size == CSize.sm ? .sm : .md,
          padding: .symmetric(horizontal: compact ? 0 : 12),
          text: size == CSize.sm
              ? theme.text.sm.medium
              : theme.text.base.medium,
          selected: .new(
            background: .from(tone.soft),
            foreground: .from(tone.softForeground),
          ),
        ),
        gap: 4,
      ),
      this.style,
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: CSurface(
        style: style.group ?? const .new(),
        child: Wrap(
          spacing: style.gap!,
          runSpacing: style.gap!,
          children: [
            for (final option in options)
              _item(context, option, style.item!, height),
          ],
        ),
      ),
    );
  }

  Widget _item(
    BuildContext context,
    COption<T> option,
    CPartStyle style,
    double height,
  ) {
    final on = value.contains(option.value);
    assert(
      !compact || option.leading != null,
      'A compact group needs an icon for "${option.label}".',
    );
    final item = MergeSemantics(
      child: Semantics(
        toggled: on,
        label: compact ? option.label : null,
        child: CPressable(
          selected: on,
          onPressed: onChanged == null || !option.enabled
              ? null
              : () => _toggle(option.value),
          builder: (context, state) => CSurface(
            style: style,
            state: state,
            child: SizedBox(
              height: height,
              width: compact ? height : null,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 8,
                children: [
                  if (option.leading case final icon?)
                    IconTheme.merge(
                      data: IconThemeData(size: size == CSize.sm ? 16 : 20),
                      child: icon,
                    ),
                  if (!compact)
                    Flexible(
                      child: Text(
                        option.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return compact
        ? CTooltip(option.label, excludeFromSemantics: true, child: item)
        : item;
  }
}
