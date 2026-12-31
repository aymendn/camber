import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/empty.dart';
import 'package:camber/src/components/progress.dart';
import 'package:camber/src/components/skeleton.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/sheet_layout.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/view_switch.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CAsyncView].
@immutable
class CAsyncViewStyle extends CStyle<CAsyncViewStyle> {
  /// Creates a partial style.
  const new({this.spinner, this.error, this.progress, this.padding});

  /// The spinner, when there is no skeleton.
  final CSpinnerStyle? spinner;

  /// The default error message.
  final CEmptyStyle? error;

  /// The bar above the content while it refreshes.
  final CProgressStyle? progress;

  /// The space around the spinner.
  final EdgeInsetsGeometry? padding;

  @override
  CAsyncViewStyle merge(CAsyncViewStyle closer) {
    S? on<S extends CStyle<S>>(S? a, S? b) =>
        a == null || b == null ? b ?? a : a.merge(b);
    return CAsyncViewStyle(
      spinner: on(spinner, closer.spinner),
      error: on(error, closer.error),
      progress: on(progress, closer.progress),
      padding: closer.padding ?? padding,
    );
  }

  @override
  List<Object?> get props => [spinner, error, progress, padding];
}

/// Shows loading, error, empty or loaded content without coupling to a state
/// management package.
///
/// ```dart
/// CAsyncView(
///   loading: loading,
///   error: error,
///   onRetry: reload,
///   empty: orders.isEmpty ? const CEmpty('No orders yet') : null,
///   skeleton: const OrderListSkeleton(),
///   child: OrderList(orders),
/// )
/// ```
///
/// States take precedence in the order [loading], [error], [empty], then
/// [child]. To load again without hiding what is there, use [refreshing]
/// instead of [loading]. Transitions respect reduced motion and stop outgoing
/// views from catching taps or focus.
class CAsyncView extends StatelessWidget {
  /// Creates an async view.
  const new({
    this.loading = false,
    this.refreshing = false,
    this.error,
    this.onRetry,
    this.empty,
    this.skeleton,
    this.errorBuilder,
    this.child,
    this.childBuilder,
    this.style,
    super.key,
  }) : assert(
         child == null || childBuilder == null,
         'Use either child or childBuilder.',
       );

  /// Whether data is loading. Shows [skeleton] inside a [CSkeletonGroup], or a
  /// centered [CSpinner].
  final bool loading;

  /// Whether newer data is on its way. Keeps the current state, with a thin bar
  /// above it. Ignored while [loading] is true.
  final bool refreshing;

  /// What went wrong when loading failed. Ignored while [loading] is true.
  final String? error;

  /// Retries loading from the default error view or [errorBuilder]. Returning
  /// a future shows progress on the retry button automatically.
  final FutureOr<void> Function()? onRetry;

  /// Shown when there is nothing to display. Ignored while [loading] is true
  /// or [error] is set.
  final Widget? empty;

  /// Placeholder layout shown while [loading] is true, wrapped in a
  /// [CSkeletonGroup] so all placeholders animate in phase.
  final Widget? skeleton;

  /// Replaces the default error view when [error] is non-null.
  final Widget Function(
    BuildContext context,
    String error,
    FutureOr<void> Function()? retry,
  )?
  errorBuilder;

  /// The loaded content.
  final Widget? child;

  /// Builds the loaded content, only once there is some. Use it instead of
  /// [child] when building needs the data.
  final WidgetBuilder? childBuilder;

  /// Changes the look of this view only.
  final CAsyncViewStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = CTheme.of(
      context,
    ).style(const CAsyncViewStyle(padding: EdgeInsets.all(24)), this.style);

    final (_AsyncKind kind, Widget active) = switch ((loading, error, empty)) {
      (true, _, _) => (
        _AsyncKind.loading,
        skeleton != null
            ? CSkeletonGroup(child: skeleton!)
            : Center(
                child: Padding(
                  padding: style.padding!,
                  child: CSpinner(style: style.spinner),
                ),
              ),
      ),
      (false, final String message, _) => (
        _AsyncKind.error,
        Semantics(
          container: true,
          liveRegion: true,
          explicitChildNodes: true,
          child: errorBuilder != null
              ? errorBuilder!(context, message, onRetry)
              : _defaultError(context, message, style.error),
        ),
      ),
      (false, null, final Widget placeholder) => (
        _AsyncKind.empty,
        placeholder,
      ),
      (false, null, null) => (
        _AsyncKind.content,
        child ??
            (childBuilder == null
                ? const SizedBox.shrink()
                : Builder(builder: childBuilder!)),
      ),
    };

    final view = ViewSwitch<_AsyncKind>(
      activeKey: kind,
      direction: 0,
      spring: CSpring.press,
      animateSize: !SheetMeasureScope.of(context),
      child: active,
    );
    return Stack(
      fit: StackFit.passthrough,
      children: [
        view,
        PositionedDirectional(
          top: 0,
          start: 0,
          end: 0,
          child: IgnorePointer(
            child: CSpringBuilder(
              target: refreshing && !loading ? 1 : 0,
              builder: (context, value, bar) => value <= 0
                  ? const SizedBox.shrink()
                  : Opacity(opacity: value.clamp(0, 1), child: bar),
              child: CProgress(
                value: null,
                size: CSize.sm,
                semanticLabel: CLabels.of(context).loading,
                style: const CProgressStyle(thickness: 2)
                    .merge(style.progress ?? const CProgressStyle()),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _defaultError(BuildContext context, String message, CEmptyStyle? own) {
    final labels = CLabels.of(context);
    final danger = CTheme.of(context).colors.tone(CColor.danger);
    final title = message.trim().isEmpty ? labels.loadFailed : message;
    return CEmpty(
      title,
      icon: const GlyphIcon(Glyph.alert),
      style: CEmptyStyle(
        icon: .new(
          background: .from(danger.soft),
          foreground: .from(danger.softForeground),
        ),
      ).merge(own ?? const CEmptyStyle()),
      actions: [
        if (onRetry case final retry?)
          CButton(labels.retry, variant: CVariant.soft, onPressed: retry),
      ],
    );
  }
}

enum _AsyncKind { loading, error, empty, content }
