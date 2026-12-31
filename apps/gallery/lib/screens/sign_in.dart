// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// Signs in with an email and a password.
class SignInScreen extends StatefulWidget {
  const SignInScreen({
    required this.onSignIn,
    required this.onSignUp,
    required this.onForgotPassword,
    super.key,
  });

  /// Returns what went wrong, or null after signing in.
  final Future<String?> Function(String email, String password) onSignIn;
  final VoidCallback onSignUp;
  final VoidCallback onForgotPassword;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  String _email = '';
  String _password = '';
  String? _error;

  Future<void> _submit() async {
    setState(() => _error = null);
    final error = await widget.onSignIn(_email, _password);
    if (mounted) setState(() => _error = error);
  }

  @override
  Widget build(BuildContext context) => CForm(
    onSubmit: _submit,
    child: CScaffold(
      style: const CScaffoldStyle(maxWidth: 400),
      align: MainAxisAlignment.center,
      children: [
        Text('Welcome back', style: context.text.xxl.semibold),
        Text(
          'Sign in to go on.',
          style: TextStyle(color: context.colors.muted),
        ),
        if (_error case final error?) CAlert(error, color: .danger),
        CTextField(
          label: 'Email',
          keyboardType: TextInputType.emailAddress,
          textInputAction: .next,
          autofillHints: const [AutofillHints.email],
          validator: CValidators.all([
            CValidators.required(),
            CValidators.email(),
          ]),
          onChanged: (value) => _email = value,
        ),
        CTextField.password(
          validator: CValidators.required('Enter your password'),
          onChanged: (value) => _password = value,
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: CButton(
            'Forgot password?',
            variant: .ghost,
            size: .sm,
            onPressed: widget.onForgotPassword,
          ),
        ),
        const CButton.submit('Sign in'),
        const CSeparator(label: 'or'),
        CButton(
          'Create an account',
          variant: .soft,
          expand: true,
          onPressed: widget.onSignUp,
        ),
      ],
    ),
  );
}
