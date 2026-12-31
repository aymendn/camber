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

  /// Changes the look of this message only.
  final CEmptyStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CEmptyStyle(
        icon: const .new(
          background: .neutral,
          foreground: .muted,
          radius: .md,
          size: Size.square(56),
        ),
        title: theme.text.lg.medium,
        description: theme.text.base,
        maxWidth: 360,
      ),
      this.style,
    );
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: style.maxWidth!),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon case final icon?)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ExcludeSemantics(
                    child: IconTheme.merge(
                      data: const IconThemeData(size: 26),
                      child: CSurface(style: style.icon!, child: icon),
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
                    style: style.description!.copyWith(
                      color: theme.colors.muted,
                    ),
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
}
