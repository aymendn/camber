import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/screens/dashboard.dart';
import 'package:camber_gallery/screens/settings.dart';
import 'package:camber_gallery/screens/sign_in.dart';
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
