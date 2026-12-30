import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

void main() => runApp(const ExampleApp());

/// A sign up flow in two pages.
class ExampleApp extends StatefulWidget {
  const new({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  final _themes = CThemeController();

  @override
  void dispose() {
    _themes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => WidgetsApp(
    title: 'Camber example',
    color: const Color(0xFF2954F5),
    pageRouteBuilder: CPageRoute.from,
    builder: (context, child) => CThemeRoot(controller: _themes, child: child!),
    home: const SignUpPage(),
  );
}

class SignUpPage extends StatefulWidget {
  const new({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  String? _country;
  bool _updates = true;

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Create an account',
    children: [
      const CTextField(
        label: 'Email',
        placeholder: 'you@example.com',
        keyboardType: TextInputType.emailAddress,
      ),
      CSelect<String>(
        label: 'Country',
        placeholder: 'Choose one',
        searchable: true,
        value: _country,
        onChanged: (value) => setState(() => _country = value),
        options: const [
          CSelectOption(value: 'br', label: 'Brazil'),
          CSelectOption(value: 'jp', label: 'Japan'),
          CSelectOption(value: 'ma', label: 'Morocco'),
          CSelectOption(value: 'no', label: 'Norway'),
        ],
      ),
      CCheckbox(
        value: _updates,
        onChanged: (value) => setState(() => _updates = value),
        label: const Text('Send me product updates'),
      ),
      CButton(
        onPressed: () => Navigator.push(
          context,
          CPageRoute<void>(builder: (context) => const CodePage()),
        ),
        child: const Text('Continue'),
      ),
      CButton(
        variant: CButtonVariant.ghost,
        onPressed: () => showCSheet<void>(
          context: context,
          builder: (context) =>
              const CSheet(title: Text('Appearance'), child: _Appearance()),
        ),
        child: const Text('Appearance'),
      ),
    ],
  );
}

class CodePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => _Page(
    title: 'Check your email',
    children: [
      COtpField(
        label: 'Enter the code',
        description: 'Any six digits will do.',
        autofocus: true,
        onCompleted: (code) {
          Navigator.pop(context);
          showCToast(
            context: context,
            toast: const CToast(
              color: CColor.success,
              title: Text('Account created'),
            ),
          );
        },
      ),
    ],
  );
}

class _Appearance extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final themes = CThemeController.of(context);
    return CTabs<CThemeMode>(
      value: themes.mode,
      onChanged: (mode) => themes.mode = mode,
      tabs: const [
        CTab(value: CThemeMode.system, child: Text('System')),
        CTab(value: CThemeMode.light, child: Text('Light')),
        CTab(value: CThemeMode.dark, child: Text('Dark')),
      ],
    );
  }
}

class _Page extends StatelessWidget {
  const new({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return ColoredBox(
      color: theme.colors.background,
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                spacing: 16,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: theme.typography.xl.semibold),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
