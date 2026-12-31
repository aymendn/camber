// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// Verifies a one-time code, with a timed resend button.
class VerifyCodeScreen extends StatefulWidget {
  const VerifyCodeScreen({
    required this.destination,
    required this.onVerify,
    required this.onResend,
    this.icon,
    this.length = 6,
    this.cooldown = const Duration(seconds: 30),
    super.key,
  });

  /// Where the code was sent, such as an email or phone number.
  final String destination;

  /// Returns what went wrong, or null when the code is accepted.
  final Future<String?> Function(String code) onVerify;
  final Future<void> Function() onResend;
  final Widget? icon;
  final int length;
  final Duration cooldown;

  @override
  State<VerifyCodeScreen> createState() => _VerifyCodeScreenState();
}

class _VerifyCodeScreenState extends State<VerifyCodeScreen> {
  String _code = '';
  String? _error;
  bool _verifying = false;
  int _seconds = 0;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _verify([String? code]) async {
    final value = code ?? _code;
    if (_verifying || value.length < widget.length) return;
    setState(() {
      _verifying = true;
      _error = null;
    });
    final error = await widget.onVerify(value);
    if (!mounted) return;
    setState(() {
      _verifying = false;
      _error = error;
    });
  }

  Future<void> _resend() async {
    await widget.onResend();
    if (!mounted) return;
    _timer?.cancel();
    setState(() => _seconds = widget.cooldown.inSeconds);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _seconds <= 1) {
        timer.cancel();
        if (mounted) setState(() => _seconds = 0);
        return;
      }
      setState(() => _seconds--);
    });
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    style: const CScaffoldStyle(maxWidth: 400),
    align: MainAxisAlignment.center,
    children: [
      if (widget.icon case final icon?)
        Center(
          child: CIconBadge(icon, color: .accent, size: .lg),
        ),
      Text(
        'Check your inbox',
        textAlign: TextAlign.center,
        style: context.text.xxl.semibold,
      ),
      Text(
        'Enter the ${widget.length}-digit code sent to ${widget.destination}.',
        textAlign: TextAlign.center,
        style: context.text.sm.copyWith(color: context.colors.muted),
      ),
      if (_error case final error?)
        CAlert(error, variant: .soft, color: .danger),
      Center(
        child: COtpField(
          length: widget.length,
          enabled: !_verifying,
          onChanged: (value) => setState(() {
            _code = value;
            if (_error != null) _error = null;
          }),
          onCompleted: _verify,
        ),
      ),
      CButton(
        'Verify',
        expand: true,
        loading: _verifying,
        onPressed: _code.length == widget.length ? _verify : null,
      ),
      Center(
        child: CButton(
          _seconds > 0 ? 'Resend in ${_seconds}s' : 'Resend code',
          variant: .ghost,
          size: .sm,
          onPressed: _seconds > 0 ? null : _resend,
        ),
      ),
    ],
  );
}
