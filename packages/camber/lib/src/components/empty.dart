import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CEmpty].
@immutable
class CEmptyStyle extends CStyle<CEmptyStyle> {
  /// Creates a partial style.
  const new({this.icon, this.title, this.description, this.maxWidth});

  /// The box around the icon.
  /// A size of [Size.zero] makes the box as large as the icon.
  final CPartStyle? icon;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// The width of the text on large screens.
  final double? maxWidth;

  @override
  CEmptyStyle merge(CEmptyStyle closer) => CEmptyStyle(
    icon: CPartStyle.merge(icon, closer.icon),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    maxWidth: closer.maxWidth ?? maxWidth,
  );

  @override
  List<Object?> get props => [icon, title, description, maxWidth];
}

/// Says why there is nothing here, and what to do about it.
///
/// ```dart
/// CEmpty(
///   'No orders yet',
///   description: 'They show up here as soon as someone buys something.',
///   icon: const Icon(boxIcon),
///   actions: [CButton('Share your shop', onPressed: share)],
/// )
/// ```
///
/// It fits the `empty` of a `CScaffold.list` and of a `CTable`.
class CEmpty extends StatelessWidget {
  /// Creates a message in the middle of its space.
  const new(
    this.title, {
    this.description,
    this.icon,
    this.actions = const [],
    this.size = CSize.md,
    this.color,
    this.style,
    super.key,
  });

  /// What is missing.
  final String title;

  /// Why, or what to do about it.
  final String? description;

  /// A picture of what is missing.
  final Widget? icon;

  /// Buttons to do something about it.
  final List<Widget> actions;

  /// How much room it takes. A small one fits in a card or menu.
  final CSize size;

  /// Tints the icon. Gray by default.
  final CColor? color;

  /// Changes the look of this message only.
  final CEmptyStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final (box, glyph, space, heading, text) = switch (size) {
      CSize.sm => (40.0, 20.0, 16.0, theme.text.base, theme.text.sm),
      CSize.md => (56.0, 26.0, 24.0, theme.text.lg, theme.text.base),
      CSize.lg => (72.0, 34.0, 32.0, theme.text.xl, theme.text.base),
    };
    final tint = CVariant.soft.paint(theme.colors, color);
    final style = theme.style(
      CEmptyStyle(
        icon: .new(
          background: tint.background,
          foreground: color == null ? .muted : tint.foreground,
          radius: .md,
          size: Size.square(box),
        ),
        title: heading.medium,
        description: text.copyWith(color: theme.colors.muted),
        maxWidth: 360,
      ),
      this.style,
    );
    final icons = style.icon!;
    return Center(
      child: Padding(
        padding: EdgeInsets.all(space),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: style.maxWidth!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon case final icon?)
                Padding(
                  padding: EdgeInsets.only(bottom: space * 2 / 3),
                  child: ExcludeSemantics(
                    child: IconTheme.merge(
                      data: IconThemeData(size: glyph),
                      child: CSurface(
                        style: icons.size == Size.zero
                            ? _natural(icons)
                            : icons,
                        child: icon,
                      ),
                    ),
                  ),
                ),
              Text(title, style: style.title, textAlign: TextAlign.center),
              if (description case final description?)
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    description,
                    textAlign: TextAlign.center,
                    style: style.description,
                  ),
                ),
              if (actions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: actions,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static CPartStyle _natural(CPartStyle part) => .new(
    background: part.background,
    foreground: part.foreground,
    border: part.border,
    shadow: part.shadow,
    radius: part.radius,
    padding: part.padding,
    text: part.text,
  );
}
