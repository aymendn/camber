// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:camber/src/components/icon_badge.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:flutter/widgets.dart';

/// The default badge for a status dialog or sheet.
Widget statusBadge(CColor color) => CIconBadge(
  GlyphIcon(switch (color) {
    CColor.success => Glyph.check,
    CColor.warning || CColor.danger => Glyph.alert,
    _ => Glyph.info,
  }),
  color: color,
  size: CSize.lg,
);

/// Runs an optional async modal action, locking dismissal while it is in
/// flight and popping [result] only if it succeeds.
class AsyncModal<T> extends StatefulWidget {
  const new({
    required this.onConfirm,
    required this.result,
    required this.builder,
    super.key,
  });

  final FutureOr<void> Function()? onConfirm;
  final T result;
  final Widget Function(
    BuildContext context, {
    required bool busy,
    required VoidCallback onAgree,
    required VoidCallback? onDismiss,
  })
  builder;

  @override
  State<AsyncModal<T>> createState() => _AsyncModalState<T>();
}

class _AsyncModalState<T> extends State<AsyncModal<T>> {
  bool _busy = false;

  Future<void> _confirm() async {
    if (_busy) return;
    final action = widget.onConfirm;
    if (action == null) {
      Navigator.pop(context, widget.result);
      return;
    }
    var succeeded = false;
    try {
      final result = action();
      if (result is Future<void>) {
        if (mounted) setState(() => _busy = true);
        await result;
      }
      succeeded = true;
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running onConfirm'),
        ),
      );
    } finally {
      if (mounted) {
        if (succeeded) {
          Navigator.pop(context, widget.result);
        } else if (_busy) {
          setState(() => _busy = false);
        }
      }
    }
  }

  void _cancel() {
    if (!_busy) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: widget.builder(
      context,
      busy: _busy,
      onAgree: _confirm,
      onDismiss: _busy ? null : _cancel,
    ),
  );
}
