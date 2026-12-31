// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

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
