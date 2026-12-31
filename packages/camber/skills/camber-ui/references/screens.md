# Ready-made screens

Copy a whole screen into your app and make it yours.

These are plain widgets that take their data and actions as parameters. Copy one into a file of your app and change what you like.

## Sign in

Checks the fields, shows progress while it waits, and shows what your server answers.

```dart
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
          validator: CValidators.email(),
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
```

## Settings

A profile, dark mode, switches, a language and a question before signing out.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// The settings of an app, saved as they change.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    required this.name,
    required this.email,
    required this.onEditProfile,
    required this.onSignOut,
    super.key,
  });

  final String name;
  final String email;
  final VoidCallback onEditProfile;
  final Future<void> Function() onSignOut;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _messages = true;
  bool _news = false;
  String _language = 'en';

  Future<void> _signOut() async {
    final sure = await CDialog.confirm(
      context,
      title: 'Sign out?',
      description: 'You can sign in again at any time.',
      confirm: 'Sign out',
    );
    if (sure) await widget.onSignOut();
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Settings',
    spacing: 28,
    children: [
      CList(
        children: [
          CListItem(
            widget.name,
            description: widget.email,
            leading: CAvatar(widget.name),
            onPressed: widget.onEditProfile,
          ),
        ],
      ),
      CTabs<CThemeMode>(
        expand: true,
        value: context.themeMode,
        onChanged: (mode) => context.themeMode = mode,
        tabs: const [
          CTab('System', value: .system),
          CTab('Light', value: .light),
          CTab('Dark', value: .dark),
        ],
      ),
      CList(
        header: 'Notifications',
        children: [
          CListItem(
            'Messages',
            trailing: CSwitch(
              semanticLabel: 'Messages',
              value: _messages,
              onChanged: (value) => setState(() => _messages = value),
            ),
          ),
          CListItem(
            'News and offers',
            trailing: CSwitch(
              semanticLabel: 'News and offers',
              value: _news,
              onChanged: (value) => setState(() => _news = value),
            ),
          ),
        ],
      ),
      CSelect(
        label: 'Language',
        value: _language,
        onChanged: (value) => setState(() => _language = value),
        options: const [
          COption('English', value: 'en'),
          COption('Français', value: 'fr'),
          COption('العربية', value: 'ar'),
        ],
      ),
      CButton(
        'Sign out',
        variant: .soft,
        color: .danger,
        onPressed: _signOut,
        loading: false,
      ),
    ],
  );
}
```

## Dashboard

Numbers in two or four columns, and a table that can be sorted and filtered.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef Metric = ({String name, String value, String change, bool good});
typedef Order = ({String id, String customer, bool paid, double total});

/// Numbers at a glance, and the latest orders below them.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.metrics,
    required this.orders,
    required this.onOrderPressed,
    required this.onRefresh,
    super.key,
  });

  final List<Metric> metrics;
  final List<Order> orders;
  final ValueChanged<Order> onOrderPressed;
  final Future<void> Function() onRefresh;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _unpaidOnly = false;

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Overview',
    onRefresh: widget.onRefresh,
    style: const CScaffoldStyle(maxWidth: 1000),
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 560 ? 2 : 4;
          final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final metric in widget.metrics)
                SizedBox(width: width, child: _MetricCard(metric)),
            ],
          );
        },
      ),
      CTabs(
        value: _unpaidOnly,
        onChanged: (value) => setState(() => _unpaidOnly = value),
        tabs: [
          const CTab('All orders', value: false),
          CTab(
            'Unpaid',
            value: true,
            badge: widget.orders.where((order) => !order.paid).length,
          ),
        ],
      ),
      CTable<Order>(
        rows: [
          for (final order in widget.orders)
            if (!_unpaidOnly || !order.paid) order,
        ],
        onRowPressed: widget.onOrderPressed,
        empty: const CEmpty(
          'No orders here',
          description: 'New orders show up as soon as they come in.',
        ),
        columns: [
          CColumn(
            'Customer',
            flex: 2,
            sortBy: (order) => order.customer,
            cell: (order) => Text(order.customer),
          ),
          CColumn(
            'Status',
            cell: (order) => CChip(
              order.paid ? 'Paid' : 'Open',
              color: order.paid ? .success : .warning,
            ),
          ),
          CColumn(
            'Total',
            align: .end,
            sortBy: (order) => order.total,
            cell: (order) => Text('\$${order.total.toStringAsFixed(2)}'),
          ),
        ],
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.metric);

  final Metric metric;

  @override
  Widget build(BuildContext context) => CCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          metric.name,
          style: context.text.sm.copyWith(color: context.colors.muted),
        ),
        Text(metric.value, style: context.text.xl),
        Text(
          metric.change,
          style: context.text.sm.copyWith(
            color: metric.good ? context.colors.success : context.colors.danger,
          ),
        ),
      ],
    ),
  );
}
```
