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
```

## Verify code

A one-time code field with validation errors and a timed resend button.

```dart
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
```

## Onboarding

A multi-step welcome flow with step dots and directional transitions.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef OnboardingStep = ({String title, String description, Widget visual});

/// Walks through a short sequence of steps before entering an app.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    required this.steps,
    required this.onFinished,
    this.onSkip,
    super.key,
  });

  final List<OnboardingStep> steps;
  final VoidCallback onFinished;
  final VoidCallback? onSkip;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  int _step = 0;

  bool get _last => _step == widget.steps.length - 1;

  void _next() {
    if (_last) {
      widget.onFinished();
    } else {
      setState(() => _step++);
    }
  }

  @override
  Widget build(BuildContext context) => CScaffold(
    style: const CScaffoldStyle(maxWidth: 440),
    appBar: CAppBar(
      '',
      size: .compact,
      actions: [
        if (!_last && widget.onSkip != null)
          CButton('Skip', variant: .ghost, size: .sm, onPressed: widget.onSkip),
      ],
    ),
    align: MainAxisAlignment.center,
    footer: Row(
      spacing: 12,
      children: [
        if (_step > 0)
          CButton(
            'Back',
            variant: .soft,
            onPressed: () => setState(() => _step--),
          ),
        Expanded(
          child: CButton(
            _last ? 'Get started' : 'Continue',
            expand: true,
            onPressed: _next,
          ),
        ),
      ],
    ),
    children: [
      CStepFlow(
        step: _step,
        children: [
          for (final step in widget.steps)
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 16,
              children: [
                step.visual,
                Text(
                  step.title,
                  textAlign: TextAlign.center,
                  style: context.text.xxl.semibold,
                ),
                Text(
                  step.description,
                  textAlign: TextAlign.center,
                  style: context.text.base.copyWith(
                    color: context.colors.muted,
                  ),
                ),
              ],
            ),
        ],
      ),
      Center(
        child: CStepper.dots(
          step: _step,
          count: widget.steps.length,
          onChanged: (value) => setState(() => _step = value),
        ),
      ),
    ],
  );
}
```

## Paginated search

Search input, scrollable category chips, skeleton placeholders, and guarded load-more pagination.

```dart
import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef SearchEntry = ({
  String id,
  String title,
  String subtitle,
  String category,
  String badge,
});

typedef SearchPage = ({List<SearchEntry> items, bool hasMore});

/// Search, category filter, skeleton loading, and guarded infinite scroll.
class PaginatedSearchScreen extends StatefulWidget {
  const PaginatedSearchScreen({
    required this.title,
    required this.categories,
    required this.onLoad,
    required this.onItemPressed,
    super.key,
  });

  final String title;
  final List<COption<String>> categories;
  final Future<SearchPage> Function(String query, String? category, int page)
  onLoad;
  final ValueChanged<SearchEntry> onItemPressed;

  @override
  State<PaginatedSearchScreen> createState() => _PaginatedSearchScreenState();
}

class _PaginatedSearchScreenState extends State<PaginatedSearchScreen> {
  final List<SearchEntry> _items = [];
  String _query = '';
  String? _category;
  int _page = 0;
  int _generation = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _loadMoreError = null;
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    try {
      final result = await widget.onLoad(_query, _category, 0);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _page = 1;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = 'Could not load results.';
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final generation = _generation;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final result = await widget.onLoad(_query, _category, _page);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(result.items);
        _page++;
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loadingMore = false;
        _loadMoreError = 'Could not load more items.';
      });
    }
  }

  void _search(String value) {
    _query = value;
    unawaited(_reload());
  }

  void _selectCategory(String? value) {
    _category = value;
    unawaited(_reload());
  }

  @override
  Widget build(BuildContext context) => CScaffold.list(
    title: widget.title,
    style: const CScaffoldStyle(maxWidth: 720),
    onRefresh: _reload,
    header: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CTextField.search(placeholder: 'Search', onChanged: _search),
        CChipGroup<String>(
          value: _category,
          options: widget.categories,
          layout: .scroll,
          onChanged: _selectCategory,
          onCleared: () => _selectCategory(null),
        ),
      ],
    ),
    itemCount: _items.length,
    itemBuilder: (context, index) {
      final item = _items[index];
      return CCard(
        onPressed: () => widget.onItemPressed(item),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(item.title, style: context.text.base.semibold),
                  Text(
                    item.subtitle,
                    style: context.text.sm.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            CChip(item.badge, size: .sm),
          ],
        ),
      );
    },
    empty: CAsyncView(
      loading: _loading,
      error: _error,
      onRetry: _reload,
      empty: const CEmpty(
        'No results',
        description: 'Try another search or clear the filter.',
      ),
      skeleton: const Column(
        spacing: 12,
        children: [_ResultSkeleton(), _ResultSkeleton(), _ResultSkeleton()],
      ),
      child: const SizedBox.shrink(),
    ),
    onLoadMore: _items.isEmpty ? null : _loadMore,
    hasMore: _hasMore && _loadMoreError == null,
    listFooter: _loadMoreError != null
        ? CAlert(
            _loadMoreError!,
            variant: .soft,
            color: .danger,
            trailing: CButton(
              'Retry',
              size: .sm,
              color: .danger,
              onPressed: _loadMore,
            ),
          )
        : _loadingMore
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CSpinner(size: .sm)),
          )
        : null,
  );
}

class _ResultSkeleton extends StatelessWidget {
  const _ResultSkeleton();

  @override
  Widget build(BuildContext context) => const CCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        CSkeleton(width: 160, height: 16),
        CSkeleton(width: 240, height: 13),
      ],
    ),
  );
}
```

## Selection list

A list with a contextual selection bar, checkboxes, and async bulk deletion.

```dart
import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef SelectableEntry = ({
  String id,
  String title,
  String detail,
  String group,
});

/// A list with a contextual selection bar and async bulk deletion.
class SelectionListScreen extends StatefulWidget {
  const SelectionListScreen({
    required this.title,
    required this.items,
    required this.onDelete,
    required this.onItemPressed,
    super.key,
  });

  final String title;
  final List<SelectableEntry> items;
  final Future<void> Function(Set<String> ids) onDelete;
  final ValueChanged<SelectableEntry> onItemPressed;

  @override
  State<SelectionListScreen> createState() => _SelectionListScreenState();
}

class _SelectionListScreenState extends State<SelectionListScreen> {
  final Set<String> _selected = {};

  bool get _selecting => _selected.isNotEmpty;

  bool get _allSelected =>
      widget.items.isNotEmpty && _selected.length == widget.items.length;

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _selectAll() => setState(() {
    _selected
      ..clear()
      ..addAll(widget.items.map((item) => item.id));
  });

  void _clear() => setState(_selected.clear);

  Future<void> _confirmDelete() async {
    final ids = Set<String>.of(_selected);
    final count = ids.length;
    final deleted = await CDialog.confirm(
      context,
      title: count == 1 ? 'Delete 1 item?' : 'Delete $count items?',
      description: 'Removed entries cannot be recovered.',
      confirm: 'Delete',
      color: .danger,
      onConfirm: () => widget.onDelete(ids),
    );
    if (!deleted || !mounted) return;
    setState(() => _selected.removeAll(ids));
    CToast.show(
      context,
      count == 1 ? 'Deleted 1 item' : 'Deleted $count items',
      variant: .soft,
      color: .success,
    );
  }

  @override
  Widget build(BuildContext context) => CScaffold.list(
    style: const CScaffoldStyle(maxWidth: 760),
    appBar: _selecting
        ? CAppBar(
            '${_selected.length} selected',
            size: .compact,
            leading: CButton(
              'Done',
              variant: .ghost,
              size: .sm,
              onPressed: _clear,
            ),
            actions: [
              CButton(
                _allSelected ? 'None' : 'All',
                variant: .ghost,
                size: .sm,
                onPressed: _allSelected ? _clear : _selectAll,
              ),
              CButton(
                'Delete',
                variant: .soft,
                size: .sm,
                color: .danger,
                onPressed: _confirmDelete,
              ),
            ],
          )
        : CAppBar(
            widget.title,
            actions: [
              if (widget.items.isNotEmpty)
                CButton(
                  'Select',
                  variant: .ghost,
                  size: .sm,
                  onPressed: _selectAll,
                ),
            ],
          ),
    spacing: 4,
    itemCount: widget.items.length,
    itemBuilder: (context, index) {
      final item = widget.items[index];
      final selected = _selected.contains(item.id);
      return CListItem(
        item.title,
        description: item.detail,
        selected: selected,
        leading: CCheckbox(
          semanticLabel: 'Select ${item.title}',
          value: selected,
          onChanged: (_) => _toggle(item.id),
        ),
        trailing: CChip(item.group, size: .sm),
        onPressed: () {
          if (_selecting) {
            _toggle(item.id);
          } else {
            widget.onItemPressed(item);
          }
        },
      );
    },
    empty: const CEmpty(
      'All clear',
      description: 'Items you add will appear here.',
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
