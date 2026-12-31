import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/foundation/transition.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/barrier_route.dart';
import 'package:camber/src/primitives/field_action.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/modal_presets.dart';
import 'package:camber/src/primitives/spring_route.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/title_row.dart';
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

/// Internal. The final style of a dialog, and of what looks like one.
CDialogStyle resolveDialogStyle(
  BuildContext context, {
  CDialogStyle? own,
  EdgeInsetsGeometry padding = const EdgeInsets.all(20),
}) {
  final theme = CTheme.of(context);
  final scope = context.dependOnInheritedWidgetOfExactType<_DialogScope>();
  return theme.style(
    CDialogStyle(
      panel: .new(
        background: .overlay,
        foreground: .foreground,
        shadow: .overlay,
        radius: .lg,
        padding: padding,
        text: theme.text.base,
      ),
      title: theme.text.lg.medium,
      description: theme.text.base.copyWith(color: theme.colors.muted),
      maxWidth: 420,
    ),
    own,
    const [],
    scope?.style,
  );
}

/// Hands the style of [CDialog.show] to the dialog.
class _DialogScope extends InheritedWidget {
  const new({required this.style, required super.child});

  final CDialogStyle? style;

  @override
  bool updateShouldNotify(_DialogScope oldWidget) => style != oldWidget.style;
}

class _DialogRoute<T> extends RawDialogRoute<T>
    with SpringRoute<T>, BarrierRoute<T> {
  new({
    required this.transition,
    required this.motion,
    required this.themes,
    required this.style,
    required super.pageBuilder,
    super.barrierDismissible,
    super.barrierLabel,
    super.barrierColor,
    super.settings,
  });

  final CTransition transition;
  final CapturedThemes themes;
  final CDialogStyle? style;

  @override
  final CMotion motion;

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
      style: style,
      child: _DialogScope(style: style, child: child),
    ),
  );
}

class _DialogTransition extends StatelessWidget {
  const new({
    required this.animation,
    required this.springAnimation,
    required this.transition,
    required this.style,
    required this.child,
  });

  final Animation<double> animation;
  final Animation<double> springAnimation;
  final CTransition transition;
  final CDialogStyle? style;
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
                  .style(const CDialogStyle(barrier: CColor.backdrop), style)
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
    this.closeButton = false,
    this.childScrolls = false,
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
    bool useRootNavigator = true,
    CDialogStyle? style,
    RouteSettings? routeSettings,
  }) {
    final navigator = Navigator.of(context, rootNavigator: useRootNavigator);
    return navigator.push(
      _DialogRoute<T>(
        transition: transition ?? motionOf(context).dialog,
        motion: motionOf(context),
        barrierDismissible: dismissible,
        style: style,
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
    bool useRootNavigator = true,
    CTransition? transition,
    CDialogStyle? style,
    RouteSettings? routeSettings,
  }) async {
    final agreed = await show<bool>(
      context,
      dismissible: dismissible,
      transition: transition,
      useRootNavigator: useRootNavigator,
      style: style,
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
    bool useRootNavigator = true,
    CTransition? transition,
    CDialogStyle? style,
    RouteSettings? routeSettings,
  }) => show<void>(
    context,
    dismissible: dismissible,
    transition: transition,
    useRootNavigator: useRootNavigator,
    style: style,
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

  /// Whether there is a close button in the corner.
  final bool closeButton;

  /// Whether [child] scrolls by itself, like a list. It has to shrink to what
  /// it needs, or have a height.
  final bool childScrolls;

  /// Changes the look of this dialog only.
  final CDialogStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = resolveDialogStyle(context, own: this.style);
    final leading = this.leading;
    final title = this.title;
    final description = this.description;
    final child = this.child;
    final align = centered ? TextAlign.center : TextAlign.start;
    final hasText = title != null || description != null;
    final media = MediaQuery.of(context);
    final room =
        media.size.height -
        media.viewInsets.vertical -
        media.padding.vertical -
        40;

    Widget? header;
    if (leading != null || hasText || closeButton) {
      header = Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (leading != null)
            Padding(
              padding: EdgeInsets.only(bottom: hasText ? 16 : 0),
              child: Align(
                alignment: centered
                    ? Alignment.center
                    : AlignmentDirectional.centerStart,
                child: leading,
              ),
            ),
          if (title != null) Text(title, style: style.title, textAlign: align),
          if (description != null)
            Padding(
              padding: EdgeInsets.only(top: title == null ? 0 : 4),
              child: Text(
                description,
                textAlign: align,
                style: style.description,
              ),
            ),
        ],
      );
    }
    if (closeButton) {
      final close = FieldAction(
        glyph: Glyph.close,
        label: CLabels.of(context).close,
        onPressed: () => closeModal(context),
      );
      header = centered || leading != null
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Keeps centered text in the center.
                if (centered) const SizedBox(width: 28),
                Expanded(child: header!),
                close,
              ],
            )
          : TitleRow(title: header!, end: close);
    }

    // Where a header that stays would leave no room, it scrolls along.
    final allScrolls = child == null || !childScrolls && room < 440;
    final gap = header == null ? 0.0 : 16.0;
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
                if (!allScrolls && header != null)
                  ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: room / 2),
                    child: SingleChildScrollView(primary: false, child: header),
                  ),
                if (childScrolls && child != null)
                  Flexible(
                    child: Padding(
                      padding: EdgeInsets.only(top: gap),
                      child: child,
                    ),
                  )
                else if (header != null || child != null)
                  Flexible(
                    child: SingleChildScrollView(
                      primary: false,
                      padding: EdgeInsets.only(top: allScrolls ? 0 : gap),
                      child: allScrolls
                          ? Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              spacing: gap,
                              children: [?header, ?child],
                            )
                          : child,
                    ),
                  ),
                if (actions.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(
                      top: header == null && child == null ? 0 : 20,
                    ),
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
