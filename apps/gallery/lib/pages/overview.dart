import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const overviewPage = GalleryPage(
  id: 'overview',
  title: 'Overview',
  summary: 'Components together, the way an app would use them.',
  builder: _build,
);

Widget _build(BuildContext context) => LayoutBuilder(
  builder: (context, constraints) {
    const left = [_SignIn(), _Plan()];
    const right = [_Profile(), _Preferences(), _Upload()];
    Widget column(List<Widget> children) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: children,
    );
    if (constraints.maxWidth < 560) return column([...left, ...right]);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        Expanded(child: column(left)),
        Expanded(child: column(right)),
      ],
    );
  },
);

class _Heading extends StatelessWidget {
  const new(this.title, this.description);

  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.typography.lg.medium.copyWith(
            color: theme.colors.foreground,
          ),
        ),
        Text(
          description,
          style: theme.typography.sm.copyWith(color: theme.colors.muted),
        ),
      ],
    );
  }
}

class _SignIn extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CCard(
    style: const CCardStyle(padding: EdgeInsets.all(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        const _Heading('Create an account', 'Start your free trial today.'),
        CTextField(
          variant: CTextFieldVariant.secondary,
          label: 'Email',
          placeholder: 'you@example.com',
          keyboardType: TextInputType.emailAddress,
          leading: DemoIcon.mail.widget,
        ),
        const CTextField(
          variant: CTextFieldVariant.secondary,
          label: 'Password',
          placeholder: 'At least 8 characters',
          obscureText: true,
        ),
        Stateful<bool>(
          initial: true,
          builder: (value, onChanged) => CCheckbox(
            value: value,
            onChanged: onChanged,
            label: const Text('Send me product updates'),
          ),
        ),
        CButton(
          expand: true,
          onPressed: () {},
          child: const Text('Create account'),
        ),
        CButton(
          expand: true,
          variant: CButtonVariant.outline,
          onPressed: () {},
          child: const Text('I have an account'),
        ),
      ],
    ),
  );
}

class _Plan extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CCard(
    style: const CCardStyle(padding: EdgeInsets.all(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const _Heading('Plan', 'You can change this any time.'),
        Stateful<String>(
          initial: 'pro',
          builder: (value, onChanged) => CRadioGroup<String>(
            value: value,
            onChanged: onChanged,
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CRadio(
                  value: 'starter',
                  label: Text('Starter'),
                  description: Text('For trying things out'),
                ),
                CRadio(
                  value: 'pro',
                  label: Text('Pro'),
                  description: Text('For people who ship'),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class _Profile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return CCard(
      child: Row(
        spacing: 12,
        children: [
          const CAvatar(name: 'Lina Haddad', color: CColor.accent),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Lina Haddad',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  'Designer',
                  style: theme.typography.sm.copyWith(
                    color: theme.colors.muted,
                  ),
                ),
              ],
            ),
          ),
          const CChip(color: CColor.success, child: Text('Active')),
        ],
      ),
    );
  }
}

class _Preferences extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CCard(
    style: const CCardStyle(padding: EdgeInsets.all(20)),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        Stateful<int>(
          initial: 0,
          builder: (value, onChanged) => CTabs<int>(
            expand: true,
            value: value,
            onChanged: onChanged,
            tabs: const [
              CTab(value: 0, child: Text('Alerts')),
              CTab(value: 1, child: Text('Sound')),
            ],
          ),
        ),
        Stateful<bool>(
          initial: true,
          builder: (value, onChanged) => CSwitch(
            value: value,
            onChanged: onChanged,
            label: const Text('Notifications'),
            description: const Text('Messages and mentions'),
          ),
        ),
        const CSeparator(),
        Stateful<bool>(
          initial: false,
          builder: (value, onChanged) => CSwitch(
            value: value,
            onChanged: onChanged,
            label: const Text('Weekly summary'),
            description: const Text('Every Monday morning'),
          ),
        ),
        const CSeparator(),
        Stateful<double>(
          initial: .6,
          builder: (value, onChanged) => CSlider(
            semanticLabel: 'Volume',
            value: value,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  );
}

class _Upload extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CAlert(
    color: CColor.warning,
    title: const Text('Storage almost full'),
    description: const Text('Free up space or upgrade.'),
    action: CButton(
      size: CSize.sm,
      variant: CButtonVariant.secondary,
      onPressed: () {},
      child: const Text('Upgrade'),
    ),
  );
}
