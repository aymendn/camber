import 'dart:math' as math;

import 'package:camber/src/components/avatar.dart';
import 'package:camber/src/components/checkbox.dart';
import 'package:camber/src/components/icon_badge.dart';
import 'package:camber/src/components/swipe_actions.dart';
import 'package:camber/src/components/switch.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/focus_ring.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/title_row.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:camber/src/theme/theme_data.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CList] and its rows.
@immutable
class CListStyle extends CStyle<CListStyle> {
  /// Creates a partial style.
  const new({
    this.group,
    this.item,
    this.separator,
    this.title,
    this.description,
    this.header,
  });

  /// The box around the rows.
  final CPartStyle? group;

  /// Each row.
  final CPartStyle? item;

  /// The lines between rows. Use [CColor.transparent] to remove them.
  final CColor? separator;

  /// The font of titles.
  final TextStyle? title;

  /// The font of descriptions and trailing text.
  final TextStyle? description;

  /// The font of the heading above the group.
  final TextStyle? header;

  @override
  CListStyle merge(CListStyle closer) => CListStyle(
    group: CPartStyle.merge(group, closer.group),
    item: CPartStyle.merge(item, closer.item),
    separator: closer.separator ?? separator,
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    header: header?.merge(closer.header) ?? closer.header,
  );

  @override
  List<Object?> get props => [
    group,
    item,
    separator,
    title,
    description,
    header,
  ];
}

CListStyle _resolve(BuildContext context, CListStyle? style) {
  final theme = CTheme.of(context);
  return theme.style(
    CListStyle(
      group: const .new(
        background: .surface,
        foreground: .foreground,
        shadow: .surface,
        radius: .lg,
      ),
      item: .new(
        padding: .symmetric(horizontal: 16, vertical: theme.scaled(12)),
      ),
      separator: CColor.separator,
      title: theme.text.base,
      description: theme.text.sm.copyWith(color: theme.colors.muted),
      header: theme.text.sm.medium.copyWith(color: theme.colors.muted),
    ),
    style,
  );
}

/// Groups related settings. For long lists, return plain [CListItem] rows
/// directly from a ListView.builder.
///
/// ```dart
/// CList(header: 'Account', children: [
///   CListItem('Profile', onPressed: openProfile),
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

  /// How far the text of a row is behind its start.
  static double _inset(CThemeValues theme, Widget row) => switch (row) {
    CListItem(:final leading?) => 12 + math.max(24, _width(theme, leading)),
    CSwipeActions(:final child) => _inset(theme, child),
    _ => 0,
  };

  static double _width(CThemeValues theme, Widget leading) => switch (leading) {
    CAvatar(:final size, :final style) => theme.style(
      CAvatarStyle(
        size: switch (size) {
          CSize.sm => 40,
          CSize.md => 48,
          CSize.lg => 64,
        },
      ),
      style,
      [size],
    ).size!,
    CIconBadge(:final size, :final variant, :final style) => theme.style(
      CIconBadgeStyle(
        size: theme.scaled(switch (size) {
          CSize.sm => 36,
          CSize.md => 44,
          CSize.lg => 56,
        }),
      ),
      style,
      [size, variant],
    ).size!,
    SizedBox(:final width?) when width.isFinite => width,
    _ => 0,
  };

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final resolved = _resolve(context, style);
    final caption = theme.text.sm.copyWith(color: theme.colors.muted);
    final inset = (resolved.item!.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final padding = EdgeInsets.only(left: inset.left, right: inset.right);
    final start = Directionality.of(context) == TextDirection.ltr
        ? inset.left
        : inset.right;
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
              child: Text(text, style: resolved.header),
            ),
          ),
        if (children.isNotEmpty)
          CSurface(
            style: resolved.group!,
            clip: true,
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
                          start: start + _inset(theme, row),
                        ),
                        child: ColoredBox(
                          color: resolved.separator!.or(.separator).of(context),
                          child: const SizedBox(height: 1),
                        ),
                      ),
                    row,
                  ],
                ],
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
/// CListItem(
///   'Alerts',
///   trailing: CSwitch(value: alerts, onChanged: setAlerts),
/// )
/// ```
class CListItem extends StatelessWidget {
  /// Creates a row.
  const new(
    String this.title, {
    this.leading,
    this.description,
    this.trailing,
    this.onPressed,
    this.chevron,
    this.enabled = true,
    this.selected = false,
    this.color,
    this.focusNode,
    this.style,
    super.key,
  }) : _child = null;

  /// Creates a row with any content.
  const new custom({
    required Widget this._child,
    this.leading,
    this.trailing,
    this.onPressed,
    this.chevron,
    this.enabled = true,
    this.selected = false,
    this.color,
    this.focusNode,
    this.style,
    super.key,
  }) : title = null,
       description = null;

  final Widget? _child;

  /// An icon or avatar before the title.
  final Widget? leading;

  /// The main label.
  final String? title;

  /// Supporting text below the title.
  final String? description;

  /// A short value such as `Text('On')`, a switch or a checkbox.
  final Widget? trailing;

  /// Opens the destination. A trailing toggle supplies its own action.
  final VoidCallback? onPressed;

  /// Whether to show an arrow. By default, if the row can be pressed and has
  /// no [color] of its own.
  final bool? chevron;

  /// Whether the row accepts input.
  final bool enabled;

  /// Whether to highlight this choice.
  final bool selected;

  /// What the row means, such as [CColor.danger] for a destructive action.
  final CColor? color;

  /// Controls keyboard focus.
  final FocusNode? focusNode;

  /// Changes the look of this row.
  final CListStyle? style;

  @override
  Widget build(BuildContext context) {
    final group = context.dependOnInheritedWidgetOfExactType<_Group>();
    final resolved = switch (group?.style) {
      null => _resolve(context, style),
      final shared => style == null ? shared : shared.merge(style!),
    };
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
    final color = this.color;
    final tone = colors.tone(color ?? CColor.accent);
    final showArrow =
        chevron ?? (!toggle && onPressed != null && color == null);
    final item = CPartStyle.merge(
      .new(
        selected: .new(
          background: .from(tone.soft),
          foreground: .from(tone.softForeground),
        ),
      ),
      resolved.item,
    )!;
    final inset = (item.padding ?? EdgeInsets.zero).resolve(
      Directionality.of(context),
    );
    final look = withoutPadding(
      color == null
          ? item
          : CPartStyle.merge(
              item,
              .new(foreground: .from(tone.softForeground)),
            )!,
    );
    final text =
        _child ??
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title!, style: resolved.title),
            if (description case final description?)
              Text(description, style: resolved.description),
          ],
        );
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: theme.scaled(56)),
      child: Padding(
        // The control is taller than the text already.
        padding: toggle
            ? inset.copyWith(top: inset.top / 2, bottom: inset.bottom / 2)
            : inset,
        child: IconTheme.merge(
          data: const IconThemeData(size: 21),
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
                          style: resolved.description!,
                          textAlign: TextAlign.end,
                          child: control,
                        ),
                      ),
              ),
              if (toggle)
                ExcludeFocus(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      // The row fades already.
                      child: enabled
                          ? control
                          : CTheme(
                              data: const CThemeData(disabledOpacity: 1),
                              child: control!,
                            ),
                    ),
                  ),
                ),
              if (showArrow) SideArrow(size: 18, color: colors.muted),
            ],
          ),
        ),
      ),
    );
    final interactive = toggle || onPressed != null;
    final faded = {if (!enabled) WidgetState.disabled};
    return MergeSemantics(
      child: Semantics(
        selected: selected ? true : null,
        enabled: enabled ? null : false,
        toggled: control is CSwitch ? control.value : null,
        checked: control is CCheckbox ? control.value ?? false : null,
        mixed: control is CCheckbox && control.value == null ? true : null,
        child: interactive
            ? CPressable(
                button: !toggle,
                haptic: toggle ? CHaptic.selection : CHaptic.none,
                selected: selected ? true : null,
                pressedScale: 1,
                focusNode: focusNode,
                onPressed: active ? action : null,
                builder: (context, state) => FocusRing(
                  visible: state.focus,
                  corners: (item.radius ?? const .scaled(.5)).of(context),
                  gap: -3,
                  child: CSurface(
                    style: look,
                    ring: false,
                    state: state.copyWith(states: faded),
                    child: content,
                  ),
                ),
              )
            : CSurface(
                style: look,
                state: CPressState(states: faded, selected: selected ? 1 : 0),
                child: content,
              ),
      ),
    );
  }
}
