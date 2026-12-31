// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/widgets.dart';

/// The nearest `CForm`.
class FormScope extends InheritedWidget {
  const new({
    required this.submit,
    required this.submitting,
    required super.child,
    super.key,
  });

  final Future<void> Function() submit;

  /// Whether a submit is still running, whoever started it.
  final bool submitting;

  /// Like [maybeOf], and rebuilds when a submit starts or ends.
  static bool submittingOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FormScope>()?.submitting ??
      false;

  static FormScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FormScope>();

  @override
  bool updateShouldNotify(FormScope oldWidget) =>
      submitting != oldWidget.submitting;
}

/// Runs what may be async, once at a time.
mixin AsyncAction<W extends StatefulWidget> on State<W> {
  bool _running = false;

  /// Whether a future is being waited for.
  bool get busy => _busy;
  bool _busy = false;

  Future<void> run(FutureOr<void> Function() action) async {
    if (_running) return;
    _running = true;
    try {
      final result = action();
      if (result is Future<void>) {
        if (mounted) setState(() => _busy = true);
        await result;
      }
    } on Object catch (error, stack) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'camber',
          context: ErrorDescription('while running $W.onPressed'),
        ),
      );
    } finally {
      _running = false;
      if (mounted && _busy) setState(() => _busy = false);
    }
  }
}
