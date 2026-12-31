import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/transition.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/barrier_route.dart';
import 'package:camber/src/primitives/modal_presets.dart';
import 'package:camber/src/primitives/spring_route.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CDialog].
@immutable
class CDialogStyle extends CStyle<CDialogStyle> {
  /// Creates a partial style.
  const new({
    this.panel,
    this.title,
    this.description,
    this.barrier,
    this.maxWidth,
  });

  /// The dialog itself.
  final CPartStyle? panel;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// The color over the page behind. Set it in the theme, because it is there
  /// before the dialog is.
  final CColor? barrier;

  /// The width on large screens.
  final double? maxWidth;

  @override
  CDialogStyle merge(CDialogStyle closer) => CDialogStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    barrier: closer.barrier ?? barrier,
    maxWidth: closer.maxWidth ?? maxWidth,
  );

  @override
  List<Object?> get props => [panel, title, description, barrier, maxWidth];
}

class _DialogRoute<T> extends RawDialogRoute<T>
    with SpringRoute<T>, BarrierRoute<T> {
  new({
    required this.transition,
    required this.themes,
    required super.pageBuilder,
    super.barrierDismissible,
    super.barrierLabel,
    super.barrierColor,
    super.settings,
  });

  final CTransition transition;
  final CapturedThemes themes;

  @override
  CSpring get spring => transition.spring;

  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => themes.wrap(
    _DialogTransition(
      animation: animation,
      springAnimation: springAnimation,
      transition: transition,
      child: child,
    ),
  );
}

class _DialogTransition extends StatelessWidget {
  const new({
    required this.animation,
    required this.springAnimation,
    required this.transition,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> springAnimation;
  final CTransition transition;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        IgnorePointer(
          child: FadeTransition(
            opacity: animation,
            child: ColoredBox(
              color: CTheme.of(context)
                  .style(const CDialogStyle(barrier: CColor.backdrop))
                  .barrier!
                  .of(context),
            ),
          ),
        ),
        transition.build(
          context,
          springAnimation,
          SafeArea(
            child: AnimatedPadding(
              duration: const Duration(milliseconds: 120),
              padding:
                  MediaQuery.viewInsetsOf(context) + const EdgeInsets.all(20),
              child: Center(child: child),
            ),
          ),
        ),
      ],
    );
  }
}

/// A question or a short task, on top of the page.
///
/// ```dart
/// if (await CDialog.confirm(context, title: 'Delete this file?')) delete();
///
/// CDialog.show<void>(
///   context,
///   builder: (context) => CDialog(
///     title: 'Rename',
///     child: CTextField(label: 'Name', controller: name),
///     actions: [CButton('Save', onPressed: () => Navigator.pop(context))],
///   ),
/// );
/// ```
class CDialog extends StatelessWidget {
  /// Creates the content. Open it with [show].
  const new({
    this.leading,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.centered = false,
    this.style,
    super.key,
  });

  /// Opens a dialog and returns what it is popped with.
  ///
  /// It uses the theme at [context], including the parts of it that a [CTheme]
  /// changes, and follows it while the dialog is open.
  ///
  /// Pass a [transition] to change how it arrives. `CMotion.dialog` in the
  /// theme changes all of them.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
    CTransition? transition,
    bool dismissible = true,
    RouteSettings? routeSettings,
  }) {
    final navigator = Navigator.of(context, rootNavigator: true);
    return navigator.push(
      _DialogRoute<T>(
        transition: transition ?? motionOf(context).dialog,
        barrierDismissible: dismissible,
        barrierLabel: CLabels.of(context).dismiss,
        // Drawn below instead, where it can follow the theme.
        barrierColor: null,
        settings: routeSettings,
        pageBuilder: (context, _, _) => Builder(builder: builder),
        themes: InheritedTheme.capture(from: context, to: navigator.context),
      ),
    );
  }

  /// Asks something, and returns whether the user agreed.
  ///
  /// Pass [onConfirm] to run work before closing. While it runs, the confirm
  /// button shows a spinner, cancel is disabled and the dialog can't be
  /// dismissed.
  ///
  /// ```dart
  /// final delete = await CDialog.confirm(
  ///   context,
  ///   title: 'Delete this file?',
  ///   description: 'You can not undo this.',
  ///   confirm: 'Delete',
  ///   color: .danger,
  /// );
  /// ```
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    String? description,
    Widget? leading,
    String? confirm,
    String? cancel,
    CColor? color,
    bool centered = false,
    FutureOr<void> Function()? onConfirm,
    bool dismissible = true,
    CTransition? transition,
    RouteSettings? routeSettings,
  }) async {
    final agreed = await show<bool>(
      context,
      dismissible: dismissible,
      transition: transition,
      routeSettings: routeSettings,
      builder: (context) => AsyncModal<bool>(
        onConfirm: onConfirm,
        result: true,
        builder:
            (context, {required busy, required onAgree, required onDismiss}) =>
                CDialog(
                  leading: leading,
                  title: title,
                  description: description,
                  centered: centered,
                  actions: [
                    CButton(
                      cancel ?? CLabels.of(context).cancel,
                      variant: CVariant.soft,
                      onPressed: onDismiss == null
                          ? null
                          : () => Navigator.pop(context, false),
                    ),
                    CButton(
                      confirm ?? CLabels.of(context).ok,
                      color: color,
                      loading: busy,
                      onPressed: onAgree,
                    ),
                  ],
                ),
      ),
    );
    return agreed ?? false;
  }

  /// Shows the result of an action, with a tinted badge and one button.
  ///
  /// ```dart
  /// await CDialog.status(
  ///   context,
  ///   title: 'Payment sent',
  ///   description: 'A receipt is on its way.',
  ///   color: .success,
  /// );
  /// ```
  static Future<void> status(
    BuildContext context, {
    required String title,
    String? description,
    CColor color = CColor.neutral,
    Widget? leading,
    String? confirm,
    FutureOr<void> Function()? onConfirm,
    bool centered = true,
    bool dismissible = true,
    CTransition? transition,
    RouteSettings? routeSettings,
  }) => show<void>(
    context,
    dismissible: dismissible,
    transition: transition,
    routeSettings: routeSettings,
    builder: (context) => AsyncModal<void>(
      onConfirm: onConfirm,
      result: null,
      builder:
          (context, {required busy, required onAgree, required onDismiss}) =>
              CDialog(
                leading: leading ?? statusBadge(color),
                title: title,
                description: description,
                centered: centered,
                actions: [
                  CButton(
                    confirm ?? CLabels.of(context).ok,
                    color: color == CColor.danger ? CColor.danger : null,
                    loading: busy,
                    onPressed: onAgree,
                  ),
                ],
              ),
    ),
  );

  /// Shown above the title, usually a `CIconBadge`.
  final Widget? leading;

  /// What the dialog is about.
  final String? title;

  /// More detail.
  final String? description;

  /// Any other content. It scrolls if it doesn't fit.
  final Widget? child;

  /// Buttons, in reading order.
  final List<Widget> actions;

  /// Whether to center the icon, title, description and actions.
  final bool centered;

  /// Changes the look of this dialog only.
  final CDialogStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.style(
      CDialogStyle(
        panel: .new(
          background: .overlay,
          foreground: .foreground,
          shadow: .overlay,
          radius: .lg,
          padding: const .all(20),
          text: theme.text.base,
        ),
        title: theme.text.lg.medium,
        description: theme.text.base,
        maxWidth: 420,
      ),
      this.style,
    );
    final leading = this.leading;
    final title = this.title;
    final description = this.description;
    final child = this.child;
    final align = centered ? TextAlign.center : TextAlign.start;

    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style.maxWidth!),
        child: CSurface(
          style: style.panel!,
          child: IconTheme.merge(
            data: const IconThemeData(size: 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (leading != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Align(
                      alignment: centered
                          ? Alignment.center
                          : AlignmentDirectional.centerStart,
                      child: leading,
                    ),
                  ),
                if (title != null)
                  Text(title, style: style.title, textAlign: align),
                if (description != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      description,
                      textAlign: align,
                      style: style.description!.copyWith(color: colors.muted),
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
                      alignment: centered
                          ? WrapAlignment.center
                          : WrapAlignment.end,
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
    );
  }
}
