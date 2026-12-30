import 'package:camber/src/components/checkbox.dart';
import 'package:camber/src/components/swipe_actions.dart';
import 'package:camber/src/components/switch.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/title_row.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CList] and its rows.
@immutable
class CListStyle extends CStyle<CListStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.separator,
    this.radius,
    this.padding,
    this.shadows,
  });

  /// The surface behind the rows.
  final Color? background;

  /// The title color.
  final Color? foreground;

  /// The lines between rows.
  final Color? separator;

  /// The group's corner radius.
  final double? radius;

  /// Space on each side of a row.
  final double? padding;

  /// Shadows behind the group.
  final List<BoxShadow>? shadows;

  @override
  CListStyle merge(CListStyle? other) => other == null
      ? this
      : CListStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          separator: other.separator ?? separator,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    separator,
    radius,
    padding,
    ...?shadows,
  ];
}

CListStyle _resolve(BuildContext context, CListStyle? style) {
  final theme = CTheme.of(context);
  return theme.resolveStyle(
    CListStyle(
      background: theme.colors.surface,
      foreground: theme.colors.foreground,
      separator: theme.colors.separator,
      radius: theme.radii.xl,
      padding: 16,
      shadows: theme.shadows.surface,
    ),
    style: style,
  );
}

/// Groups related settings. For long lists, return plain [CListItem] rows
/// directly from a ListView.builder.
///
/// ```dart
/// CList(header: 'Account', children: [
///   CListItem(title: const Text('Profile'), onPressed: openProfile),
/// ])
/// ```
class CList extends StatelessWidget {
  /// Creates a rounded group with inset separators.
  const new({
    required this.children,
    this.header,
    this.footer,
    this.style,
    super.key,
  });

  /// Rows in reading order, usually [CListItem]s. They can be wrapped, for
  /// example in a `CSwipeActions`.
  final List<Widget> children;

  /// A heading above the group.
  final String? header;

  /// Help text below the group.
  final String? footer;

  /// Changes the look of the group and its rows.
  final CListStyle? style;

  static bool _hasLeading(Widget row) => switch (row) {
    CListItem(:final leading) => leading != null,
    CSwipeActions(:final child) => _hasLeading(child),
    _ => false,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final resolved = _resolve(context, style);
    final caption = theme.typography.sm.copyWith(color: theme.colors.muted);
    final padding = EdgeInsets.symmetric(horizontal: resolved.padding!);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        if (header case final text?)
          Semantics(
            header: true,
            child: Padding(
              padding: padding,
              child: Text(text, style: caption.medium),
            ),
          ),
        DecoratedBox(
          decoration: boxShape(
            radius: resolved.radius!,
            color: resolved.background,
            shadows: resolved.shadows,
          ),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(resolved.radius!),
            child: _Group(
              style: resolved,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, row) in children.indexed) ...[
                    if (index > 0)
                      Padding(
                        padding: EdgeInsetsDirectional.only(
                          start:
                              resolved.padding! + (_hasLeading(row) ? 36 : 0),
                        ),
                        child: ColoredBox(
                          color: resolved.separator!,
                          child: const SizedBox(height: 1),
                        ),
                      ),
                    row,
                  ],
                ],
              ),
            ),
          ),
        ),
        if (footer case final text?)
          Padding(
            padding: padding,
            child: Text(text, style: caption),
          ),
      ],
    );
  }
}

class _Group extends InheritedWidget {
  const new({required this.style, required super.child});
  final CListStyle style;

  @override
  bool updateShouldNotify(_Group oldWidget) => style != oldWidget.style;
}

/// A plain row, or one setting in a [CList]. Give it a trailing [CSwitch]
/// or [CCheckbox] without a label to make the entire row toggle it.
///
/// ```dart
/// CListItem(title: const Text('Alerts'),
///   trailing: CSwitch(value: alerts, onChanged: setAlerts))
/// ```
class CListItem extends StatelessWidget {
  /// Creates a row.
  const new({
    required this.title,
    this.leading,
    this.description,
    this.trailing,
    this.onPressed,
    this.chevron,
    this.enabled = true,
    this.selected = false,
    this.danger = false,
    this.focusNode,
    this.style,
    super.key,
  });

  /// An icon or avatar before the title.
  final Widget? leading;

  /// The main label.
  final Widget title;

  /// Supporting text below the title.
  final Widget? description;

  /// A short value, switch or checkbox.
  final Widget? trailing;

  /// Opens the destination. A trailing toggle supplies its own action.
  final VoidCallback? onPressed;

  /// Defaults to true for destinations and false for actions marked [danger].
  final bool? chevron;

  /// Whether the row accepts input.
  final bool enabled;

  /// Whether to highlight this choice.
  final bool selected;

  /// Marks a destructive action.
  final bool danger;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this row.
  final CListStyle? style;

  @override
  Widget build(BuildContext context) {
    final group = context.dependOnInheritedWidgetOfExactType<_Group>();
    final resolved = group?.style.merge(style) ?? _resolve(context, style);
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final control = trailing;
    final toggle = control is CSwitch || control is CCheckbox;
    final action = switch (control) {
      CSwitch(:final value, :final onChanged) =>
        onChanged == null ? null : () => onChanged(!value),
      CCheckbox(:final value, :final onChanged) =>
        onChanged == null ? null : () => onChanged(!(value ?? false)),
      _ => onPressed,
    };
    final active = enabled && (!toggle || action != null);
    final tone = colors.tone(danger ? CColor.danger : CColor.accent);
    final ink = danger || selected ? tone.softForeground : resolved.foreground!;
    final showArrow = chevron ?? (!toggle && onPressed != null && !danger);
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DefaultTextStyle(
          style: theme.typography.base.copyWith(color: ink),
          child: title,
        ),
        if (description case final description?)
          DefaultTextStyle(
            style: theme.typography.sm.copyWith(color: colors.muted),
            child: description,
          ),
      ],
    );
    final content = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: resolved.padding!,
          vertical: toggle ? 6 : 12,
        ),
        child: IconTheme.merge(
          data: IconThemeData(color: ink, size: 21),
          child: Row(
            spacing: 12,
            children: [
              if (leading case final icon?)
                ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 24),
                  child: Center(widthFactor: 1, child: icon),
                ),
              Expanded(
                child: control == null || toggle
                    ? text
                    : TitleRow(
                        title: text,
                        end: DefaultTextStyle(
                          style: theme.typography.sm.copyWith(
                            color: colors.muted,
                          ),
                          textAlign: TextAlign.end,
                          child: control,
                        ),
                      ),
              ),
              if (toggle)
                ExcludeFocus(
                  child: IgnorePointer(child: ExcludeSemantics(child: control)),
                ),
              if (showArrow)
                RotatedBox(
                  quarterTurns: Directionality.of(context) == TextDirection.rtl
                      ? 1
                      : 3,
                  child: GlyphIcon(
                    Glyph.chevron,
                    size: 18,
                    color: colors.muted,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    final base = selected ? tone.soft : const Color(0x00000000);
    final interactive = toggle || onPressed != null;
    return MergeSemantics(
      child: Semantics(
        selected: selected ? true : null,
        toggled: control is CSwitch ? control.value : null,
        checked: control is CCheckbox ? control.value ?? false : null,
        mixed: control is CCheckbox && control.value == null ? true : null,
        child: Opacity(
          opacity: enabled ? 1 : theme.disabledOpacity,
          child: interactive
              ? CPressable(
                  button: !toggle,
                  pressedScale: 1,
                  focusNode: focusNode,
                  onPressed: active ? action : null,
                  builder: (context, state) => FocusRing(
                    visible: state.focus,
                    radius: theme.radii.lg,
                    gap: -3,
                    child: ColoredBox(
                      color: Color.alphaBlend(
                        ink.withValues(
                          alpha: (.05 * state.hover + .09 * state.press).clamp(
                            0,
                            1,
                          ),
                        ),
                        base,
                      ),
                      child: content,
                    ),
                  ),
                )
              : ColoredBox(color: base, child: content),
        ),
      ),
    );
  }
}
