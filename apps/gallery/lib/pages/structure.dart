import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const appBarPage = GalleryPage(
  id: 'app-bar',
  title: 'App bar',
  summary: 'Keeps the page title and actions in reach.',
  builder: _appBar,
);

const navigationBarPage = GalleryPage(
  id: 'navigation-bar',
  title: 'Navigation bar',
  summary: 'Switches between the main sections of an app.',
  builder: _navigation,
);

const scaffoldPage = GalleryPage(
  id: 'scaffold',
  title: 'Scaffold',
  summary: 'Frames a page with bars that let content scroll underneath.',
  builder: _scaffold,
);

Widget _appBar(BuildContext context) => demos([
  const Demo(
    title: 'Large title',
    note: 'Scroll to shrink the title. Open a message to see the back button.',
    code: '''
CustomScrollView(slivers: [
  const CAppBar.sliver(title: Text('Inbox')),
  messages,
]);''',
    child: _Phone(large: true),
  ),
  const Demo(
    title: 'Fixed title',
    note: 'The bar picks up a blur and a hairline as you scroll.',
    code: '''
CScaffold(
  appBar: CAppBar(title: const Text('Inbox'), actions: [filter]),
  body: ListView(children: messages),
);''',
    child: _Phone(),
  ),
]);

Widget _navigation(BuildContext context) => demos([
  Demo(
    title: 'Mailboxes',
    note: 'A count shows unread mail. A dot marks new activity.',
    code: '''
CNavigationBar(
  value: folder,
  onChanged: select,
  destinations: [
    CNavigationDestination(value: 0, icon: mail, label: 'Inbox', badge: 3),
    CNavigationDestination(value: 1, icon: star, label: 'Saved', badge: 0),
    CNavigationDestination(value: 2, icon: trash, label: 'Trash'),
  ],
);''',
    child: _choices(context, _folders),
  ),
  Demo(
    title: 'Five destinations',
    code: '''
CNavigationBar(
  value: section,
  destinations: sections,
  onChanged: (next) {
    if (next == section) scrollToTop();
    setState(() => section = next);
  },
);''',
    child: _choices(context, [
      for (final (name, icon) in [
        ('Feed', DemoIcon.bolt),
        ('Search', DemoIcon.search),
        ('Likes', DemoIcon.heart),
        ('Alerts', DemoIcon.bell),
        ('More', DemoIcon.more),
      ])
        CNavigationDestination(value: name, icon: icon.widget, label: name),
    ]),
  ),
]);

Widget _choices(
  BuildContext context,
  List<CNavigationDestination<String>> choices,
) => Stateful<String>(
  initial: choices.first.value,
  builder: (value, select) => CCard(
    style: const CCardStyle(padding: EdgeInsets.all(8)),
    child: MediaQuery.removePadding(
      context: context,
      removeBottom: true,
      child: CNavigationBar(
        value: value,
        onChanged: select,
        destinations: choices,
        style: CNavigationBarStyle(
          background: CTheme.of(context).colors.surface,
        ),
      ),
    ),
  ),
);

Widget _scaffold(BuildContext context) => demos([
  const Demo(
    title: 'Mail',
    note: 'Tap the current folder to scroll to the top.',
    code: '''
CScaffold(
  body: CustomScrollView(slivers: [
    CAppBar.sliver(title: Text(folder)),
    SliverSafeArea(top: false, sliver: messages),
  ]),
  bottomBar: CNavigationBar(
    value: folder,
    onChanged: select,
    destinations: folders,
  ),
);''',
    child: _Phone(large: true, navigation: true),
  ),
]);

final List<CNavigationDestination<String>> _folders = [
  CNavigationDestination(
    value: 'Inbox',
    icon: DemoIcon.mail.widget,
    label: 'Inbox',
    badge: 3,
  ),
  CNavigationDestination(
    value: 'Saved',
    icon: DemoIcon.star.widget,
    label: 'Saved',
    badge: 0,
  ),
  CNavigationDestination(
    value: 'Trash',
    icon: DemoIcon.trash.widget,
    label: 'Trash',
  ),
];

class _Phone extends StatefulWidget {
  const new({this.large = false, this.navigation = false});
  final bool large;
  final bool navigation;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: 350,
      height: widget.navigation ? 500 : 320,
      decoration: ShapeDecoration(
        shape: const CShape(32),
        shadows: CTheme.of(context).shadows.overlay,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(32),
        child: MediaQuery(
          data: MediaQuery.of(context).copyWith(
            padding: const EdgeInsets.symmetric(vertical: 8),
            viewInsets: EdgeInsets.zero,
          ),
          child: NavigatorPopHandler<void>(
            onPopWithResult: (_) => _navigator.currentState!.maybePop(),
            child: Navigator(
              key: _navigator,
              onGenerateRoute: (settings) => CPageRoute<void>(
                settings: settings,
                builder: (_) =>
                    _Mail(large: widget.large, navigation: widget.navigation),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

const List<(String, String, String, CColor)> _messages = [
  ('Lina Haddad', 'Photos from the coast', '9:41', CColor.accent),
  ('Omar Saleh', 'Lunch on Thursday?', '9:12', CColor.success),
  ('Maya Chen', 'A first look at the cover', '8:37', CColor.warning),
  ('Noah Weber', 'Your tickets are ready', '8:15', CColor.neutral),
  ('Julia Park', 'Weekend reading list', '7:53', CColor.danger),
  ('Adam Klein', 'The new floor plan', '7:25', CColor.accent),
  ('Sarah Bell', 'Notes from yesterday', '7:10', CColor.success),
  ('Amina Ali', 'Coffee before the train?', '6:48', CColor.warning),
  ('Lucas King', 'See you at the opening', '6:24', CColor.neutral),
  ('Iris Soto', 'Summer workshop dates', '6:01', CColor.accent),
];

class _Mail extends StatefulWidget {
  const new({required this.large, required this.navigation});
  final bool large;
  final bool navigation;

  @override
  State<_Mail> createState() => _MailState();
}

class _MailState extends State<_Mail> {
  final _scroll = ScrollController();
  String _folder = 'Inbox';
  bool _unread = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _select(String folder) {
    if (_folder == folder && !MediaQuery.disableAnimationsOf(context)) {
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scroll.jumpTo(0);
      setState(() {
        _folder = folder;
        _unread = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final actions = [
      if (_folder == 'Inbox')
        CButton.icon(
          variant: _unread ? .secondary : .ghost,
          semanticLabel: _unread ? 'Show all' : 'Show unread',
          icon: DemoIcon.mail.widget,
          onPressed: () => setState(() => _unread = !_unread),
        ),
    ];
    final messages = switch (_folder) {
      'Saved' => _messages.skip(3).take(4),
      'Trash' => _messages.skip(7),
      _ => _unread ? _messages.take(3) : _messages,
    };
    final rows = [
      for (final (name, subject, time, color) in messages)
        CPressable(
          onPressed: () => Navigator.push(
            context,
            CPageRoute<void>(
              transition: .slide,
              builder: (_) => CScaffold(
                appBar: const CAppBar(title: Text('Message')),
                body: ListView(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 12,
                        children: [
                          CAvatar(name: name, color: color),
                          Text(name, style: theme.typography.lg.semibold),
                          Text(subject),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          builder: (context, state) => ColoredBox(
            color: colors.fill.withValues(
              alpha: (state.press * .12 + (state.hover + state.focus) * .06)
                  .clamp(0, 1),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
              child: Row(
                spacing: 12,
                children: [
                  ExcludeSemantics(
                    child: CAvatar(name: name, color: color, size: .sm),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          spacing: 4,
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: .ellipsis,
                                style: theme.typography.base.semibold,
                              ),
                            ),
                            Text(
                              time,
                              style: theme.typography.xs.copyWith(
                                color: colors.muted,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          subject,
                          maxLines: 1,
                          overflow: .ellipsis,
                          style: theme.typography.sm.copyWith(
                            color: colors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];
    final title = Text(_unread ? 'Unread' : _folder);
    return CScaffold(
      appBar: widget.large ? null : CAppBar(title: title, actions: actions),
      body: widget.large
          ? CustomScrollView(
              controller: _scroll,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                CAppBar.sliver(title: title, actions: actions),
                SliverSafeArea(
                  top: false,
                  sliver: SliverList.list(children: rows),
                ),
              ],
            )
          : ListView(controller: _scroll, children: rows),
      bottomBar: widget.navigation
          ? CNavigationBar(
              value: _folder,
              onChanged: _select,
              destinations: _folders,
            )
          : null,
    );
  }
}
