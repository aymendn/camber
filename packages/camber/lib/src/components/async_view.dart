import 'dart:async';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/empty.dart';
import 'package:camber/src/components/skeleton.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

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
/// [child]. Transitions respect reduced motion and stop outgoing views from
/// catching taps or focus.
class CAsyncView extends StatelessWidget {
  /// Creates an async view.
  const new({
    this.loading = false,
    this.error,
    this.onRetry,
    this.empty,
    this.skeleton,
    this.errorBuilder,
    this.child,
    super.key,
  });

  /// Whether data is loading. Shows [skeleton] inside a [CSkeletonGroup], or a
  /// centered [CSpinner].
  final bool loading;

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

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final ms = still ? 0 : CSpring.press.resolve(motionOf(context)).ms;
    final duration = Duration(milliseconds: ms);

    final (_AsyncKind kind, Widget active) = switch ((loading, error, empty)) {
      (true, _, _) => (
        _AsyncKind.loading,
        skeleton != null
            ? CSkeletonGroup(child: skeleton!)
            : const Center(
                child: Padding(padding: EdgeInsets.all(24), child: CSpinner()),
              ),
      ),
      (false, final String message, _) => (
        _AsyncKind.error,
        errorBuilder != null
            ? errorBuilder!(context, message, onRetry)
            : _defaultError(context, message),
      ),
      (false, null, final Widget placeholder) => (
        _AsyncKind.empty,
        placeholder,
      ),
      (false, null, null) => (
        _AsyncKind.content,
        child ?? const SizedBox.shrink(),
      ),
    };

    return AnimatedSize(
      duration: duration,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: AnimatedSwitcher(
        duration: duration,
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        layoutBuilder: (currentChild, previousChildren) => Stack(
          alignment: Alignment.center,
          fit: StackFit.passthrough,
          children: [
            for (final previous in previousChildren)
              IgnorePointer(
                child: ExcludeFocus(child: ExcludeSemantics(child: previous)),
              ),
            ?currentChild,
          ],
        ),
        child: KeyedSubtree(key: ValueKey(kind), child: active),
      ),
    );
  }

  Widget _defaultError(BuildContext context, String message) {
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
      ),
      actions: [
        if (onRetry case final retry?)
          CButton(labels.retry, variant: CVariant.soft, onPressed: retry),
      ],
    );
  }
}

enum _AsyncKind { loading, error, empty, content }
