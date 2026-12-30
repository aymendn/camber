import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CDialog].
@immutable
class CDialogStyle extends CStyle<CDialogStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.radius,
    this.padding,
    this.maxWidth,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The corner radius.
  final double? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The width on large screens.
  final double? maxWidth;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CDialogStyle merge(CDialogStyle? other) => other == null
      ? this
      : CDialogStyle(
          background: other.background ?? background,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          maxWidth: other.maxWidth ?? maxWidth,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    radius,
    padding,
    maxWidth,
    ...?shadows,
  ];
}

/// Shows a dialog over the page and returns what it is popped with.
///
/// It uses the theme at [context], including scoped overrides, and follows it
/// if it changes while the dialog is open.
///
/// ```dart
/// final confirmed = await showCDialog<bool>(
///   context: context,
///   builder: (context) => CDialog(
///     title: const Text('Delete this file?'),
///     actions: [
///       CButton(
///         variant: .danger,
///         onPressed: () => Navigator.pop(context, true),
///         child: const Text('Delete'),
///       ),
///     ],
///   ),
/// );
/// ```
Future<T?> showCDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool dismissible = true,
  String barrierLabel = 'Dismiss',
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  return navigator.push(
    RawDialogRoute<T>(
      barrierDismissible: dismissible,
      barrierLabel: barrierLabel,
      // Drawn below instead, where it can follow the theme.
      barrierColor: null,
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (context, _, _) => Builder(builder: builder),
      transitionBuilder: (context, animation, _, child) =>
          themes.wrap(_DialogTransition(animation: animation, child: child)),
    ),
  );
}

class _DialogTransition extends StatelessWidget {
  const new({required this.animation, required this.child});

  final Animation<double> animation;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final curved = CurvedAnimation(
      parent: animation,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeInCubic,
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: FadeTransition(
            opacity: animation,
            child: ColoredBox(color: CTheme.of(context).colors.backdrop),
          ),
        ),
        FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: still
                ? const AlwaysStoppedAnimation(1)
                : Tween<double>(begin: .95, end: 1).animate(curved),
            child: SafeArea(
              child: AnimatedPadding(
                duration: const Duration(milliseconds: 120),
                padding:
                    MediaQuery.viewInsetsOf(context) + const EdgeInsets.all(20),
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The content of a dialog. Show it with [showCDialog].
class CDialog extends StatelessWidget {
  /// Creates a dialog.
  const new({
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.style,
    super.key,
  });

  /// What the dialog is about.
  final Widget? title;

  /// More detail.
  final Widget? description;

  /// Any other content. It scrolls if it doesn't fit.
  final Widget? child;

  /// Buttons, in reading order.
  final List<Widget> actions;

  /// Changes the look of this dialog only.
  final CDialogStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CDialogStyle(
        background: colors.overlay,
        radius: theme.radii.xl,
        padding: const EdgeInsets.all(20),
        maxWidth: 420,
        shadows: theme.shadows.overlay,
      ),
      style: this.style,
    );
    final title = this.title;
    final description = this.description;
    final child = this.child;
    final body = theme.typography.base;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style.maxWidth!),
        child: DecoratedBox(
          decoration: boxShape(
            radius: style.radius!,
            color: style.background,
            shadows: style.shadows,
          ),
          child: DefaultTextStyle(
            style: body.copyWith(color: colors.foreground),
            child: IconTheme.merge(
              data: IconThemeData(color: colors.foreground, size: 20),
              child: Padding(
                padding: style.padding!,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (title != null)
                      DefaultTextStyle(
                        style: theme.typography.lg.medium.copyWith(
                          color: colors.foreground,
                        ),
                        child: title,
                      ),
                    if (description != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: DefaultTextStyle(
                          style: body.copyWith(color: colors.muted),
                          child: description,
                        ),
                      ),
                    if (child != null)
                      Flexible(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.only(top: 16),
                          child: child,
                        ),
                      ),
                    if (actions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20),
                        child: Wrap(
                          alignment: WrapAlignment.end,
                          spacing: 8,
                          runSpacing: 8,
                          children: actions,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
