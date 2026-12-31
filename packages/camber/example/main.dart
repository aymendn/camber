import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const ExampleApp());

/// A sign up flow in two pages.
class ExampleApp extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => const CApp(home: SignUpPage());
}

class SignUpPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  String? _country;
  bool _updates = true;

  Future<void> _submit() async {
    // Your server goes here. The button shows progress meanwhile.
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    Navigator.push(
      context,
      CPageRoute<void>(builder: (_) => const CodePage()),
    ).ignore();
  }

  @override
  Widget build(BuildContext context) => CForm(
    onSubmit: _submit,
    child: CScaffold(
      title: 'Create an account',
      footer: const CButton.submit('Continue'),
      children: [
        CTextField(
          label: 'Email',
          placeholder: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          validator: CValidators.all([
            CValidators.required(),
            CValidators.email(),
          ]),
        ),
        CSelect(
          label: 'Country',
          placeholder: 'Choose one',
          searchable: true,
          value: _country,
          validator: CValidators.required('Choose a country'),
          onChanged: (value) => setState(() => _country = value),
          options: const [
            COption('Brazil', value: 'br'),
            COption('Japan', value: 'jp'),
            COption('Morocco', value: 'ma'),
            COption('Norway', value: 'no'),
          ],
        ),
        CCheckbox(
          label: 'Send me product updates',
          value: _updates,
          onChanged: (value) => setState(() => _updates = value),
        ),
        CTabs<CThemeMode>(
          value: context.themeMode,
          onChanged: (mode) => context.themeMode = mode,
          expand: true,
          tabs: const [
            CTab('System', value: .system),
            CTab('Light', value: .light),
            CTab('Dark', value: .dark),
          ],
        ),
      ],
    ),
  );
}

class CodePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Check your email',
    children: [
      COtpField(
        label: 'Enter the code',
        description: 'Any six digits will do.',
        autofocus: true,
        onCompleted: (code) {
          Navigator.pop(context);
          CToast.show(context, 'Account created', color: .success);
        },
      ),
    ],
  );
}
