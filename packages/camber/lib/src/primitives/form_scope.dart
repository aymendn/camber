// Internal, not exported.
// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter/widgets.dart';

/// The nearest `CForm`.
class FormScope extends InheritedWidget {
  const new({required this.submit, required super.child, super.key});

  final Future<void> Function() submit;

  static FormScope? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FormScope>();

  @override
  bool updateShouldNotify(FormScope oldWidget) => false;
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
