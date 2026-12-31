import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/screens/dashboard.dart';
import 'package:camber_gallery/screens/onboarding.dart';
import 'package:camber_gallery/screens/paginated_search.dart';
import 'package:camber_gallery/screens/selection_list.dart';
import 'package:camber_gallery/screens/settings.dart';
import 'package:camber_gallery/screens/sign_in.dart';
import 'package:camber_gallery/screens/verify_code.dart';
import 'package:flutter/widgets.dart';

const screensPage = GalleryPage(
  id: 'screens',
  title: 'Screens',
  summary: 'Whole screens to start from. The docs have their code.',
  builder: _screens,
);

const List<Metric> _metrics = [
  (name: 'Revenue', value: r'$12,480', change: '+8.2%', good: true),
  (name: 'Orders', value: '342', change: '+4.1%', good: true),
  (name: 'Visitors', value: '8,120', change: '-1.6%', good: false),
  (name: 'Refunds', value: '3', change: '-2', good: true),
];

const List<Order> _orders = [
  (id: '1042', customer: 'Ana Silva', paid: true, total: 128),
  (id: '1041', customer: 'Kenji Mori', paid: false, total: 42.5),
  (id: '1040', customer: 'Sara Haddad', paid: true, total: 310),
  (id: '1039', customer: 'Lars Berg', paid: false, total: 19.9),
];

const List<COption<String>> _categories = [
  COption('Design', value: 'design'),
  COption('Engineering', value: 'engineering'),
  COption('Operations', value: 'operations'),
];

const List<SearchEntry> _catalog = [
  (
    id: '1',
    title: 'Design tokens',
    subtitle: 'Colors, radius, and motion across platforms.',
    category: 'design',
    badge: 'Design',
  ),
  (
    id: '2',
    title: 'Release checklist',
    subtitle: 'Pre-flight steps before shipping a build.',
    category: 'operations',
    badge: 'Ops',
  ),
  (
    id: '3',
    title: 'Offline cache',
    subtitle: 'Keep reads fast without a network connection.',
    category: 'engineering',
    badge: 'Eng',
  ),
  (
    id: '4',
    title: 'Icon guidelines',
    subtitle: 'Stroke weights and optical alignment.',
    category: 'design',
    badge: 'Design',
  ),
  (
    id: '5',
    title: 'Pagination contract',
    subtitle: 'Cursor responses and retry semantics.',
    category: 'engineering',
    badge: 'Eng',
  ),
  (
    id: '6',
    title: 'Incident runbook',
    subtitle: 'Escalation paths and status updates.',
    category: 'operations',
    badge: 'Ops',
  ),
  (
    id: '7',
    title: 'Accessibility audit',
    subtitle: 'Screen readers, focus order, and contrast.',
    category: 'design',
    badge: 'Design',
  ),
  (
    id: '8',
    title: 'Metrics pipeline',
    subtitle: 'Structured events and latency alerts.',
    category: 'engineering',
    badge: 'Eng',
  ),
];

const List<SelectableEntry> _rules = [
  (
    id: 'r1',
    title: 'news.example.com',
    detail: 'Blocked on weekdays · 09:00–17:00',
    group: 'Focus',
  ),
  (
    id: 'r2',
    title: 'social.example.com',
    detail: 'Blocked all day',
    group: 'Focus',
  ),
  (
    id: 'r3',
    title: 'video.example.com',
    detail: 'Allowed after 18:00',
    group: 'Evening',
  ),
  (
    id: 'r4',
    title: 'forum.example.com',
    detail: 'Blocked on weekdays',
    group: 'Work',
  ),
];

Future<void> _wait() => Future.delayed(const Duration(seconds: 1));

Widget _screens(BuildContext context) => demos([
  Demo(
    title: 'Sign in',
    note: 'Any email works. The password is “camber”.',
    child: Phone(
      height: 620,
      child: Builder(
        builder: (context) => SignInScreen(
          onSignIn: (email, password) async {
            await _wait();
            if (password != 'camber') return 'Wrong email or password';
            if (context.mounted) CToast.show(context, 'Hello, $email');
            return null;
          },
          onSignUp: () {},
          onForgotPassword: () {},
        ),
      ),
    ),
  ),
  Demo(
    title: 'Verify code',
    note: 'Enter 123456 to succeed, or any other 6 digits to see an error.',
    child: Phone(
      height: 540,
      child: Builder(
        builder: (context) => VerifyCodeScreen(
          destination: 'ana@example.com',
          icon: DemoIcon.mail.widget,
          onVerify: (code) async {
            await _wait();
            if (code != '123456') return 'That code is not valid.';
            if (context.mounted) {
              CToast.show(context, 'Verified', variant: .soft, color: .success);
            }
            return null;
          },
          onResend: () async {
            if (context.mounted) {
              CToast.show(context, 'Code sent again');
            }
          },
        ),
      ),
    ),
  ),
  Demo(
    title: 'Onboarding',
    note: 'Step dots and directional transitions.',
    child: Phone(
      height: 540,
      child: Builder(
        builder: (context) => OnboardingScreen(
          steps: [
            (
              title: 'Stay in flow',
              description:
                  'Group tasks, notes, and schedules '
                  'in one calm workspace.',
              visual: CIconBadge(
                DemoIcon.bolt.widget,
                color: .accent,
                size: .lg,
              ),
            ),
            (
              title: 'Find anything fast',
              description:
                  'Filter projects with instant search '
                  'and keyboard shortcuts.',
              visual: CIconBadge(
                DemoIcon.search.widget,
                color: .success,
                size: .lg,
              ),
            ),
            (
              title: 'Ready when you are',
              description:
                  'Everything syncs quietly in the background '
                  'across devices.',
              visual: CIconBadge(
                DemoIcon.star.widget,
                color: .warning,
                size: .lg,
              ),
            ),
          ],
          onSkip: () => CToast.show(context, 'Skipped onboarding'),
          onFinished: () => CToast.show(
            context,
            'Welcome aboard',
            variant: .soft,
            color: .success,
          ),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Paginated search',
    note: 'Search, filter chips, skeletons, and guarded load-more.',
    child: Phone(
      height: 580,
      child: Builder(
        builder: (context) => PaginatedSearchScreen(
          title: 'Library',
          categories: _categories,
          onLoad: (query, category, page) async {
            await Future<void>.delayed(const Duration(milliseconds: 450));
            final term = query.trim().toLowerCase();
            final matches = [
              for (final entry in _catalog)
                if ((category == null || entry.category == category) &&
                    (term.isEmpty ||
                        entry.title.toLowerCase().contains(term) ||
                        entry.subtitle.toLowerCase().contains(term)))
                  entry,
            ];
            const pageSize = 4;
            final start = page * pageSize;
            final slice = start >= matches.length
                ? <SearchEntry>[]
                : matches.sublist(
                    start,
                    (start + pageSize).clamp(0, matches.length),
                  );
            return (
              items: slice,
              hasMore: start + slice.length < matches.length,
            );
          },
          onItemPressed: (entry) => CToast.show(context, entry.title),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Selection list',
    note: 'Check items to reveal contextual bulk actions and async delete.',
    child: Phone(
      height: 540,
      child: Stateful<List<SelectableEntry>>(
        initial: _rules,
        builder: (items, setItems) => Builder(
          builder: (context) => SelectionListScreen(
            title: 'Blocked sites',
            items: items,
            onDelete: (ids) async {
              await _wait();
              setItems([
                for (final item in items)
                  if (!ids.contains(item.id)) item,
              ]);
            },
            onItemPressed: (entry) => CToast.show(context, entry.title),
          ),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Settings',
    child: Phone(
      height: 620,
      child: SettingsScreen(
        name: 'Ana Silva',
        email: 'ana@example.com',
        onEditProfile: () {},
        onSignOut: _wait,
      ),
    ),
  ),
  Demo(
    title: 'Dashboard',
    child: Phone(
      height: 620,
      child: Builder(
        builder: (context) => DashboardScreen(
          metrics: _metrics,
          orders: _orders,
          onRefresh: _wait,
          onOrderPressed: (order) => CToast.show(context, 'Order #${order.id}'),
        ),
      ),
    ),
  ),
]);
