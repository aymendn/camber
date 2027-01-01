import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/structure.dart';
import 'package:flutter/widgets.dart';

const appBarPage = GalleryPage(
  id: 'app-bar',
  title: 'App bar',
  summary: 'Keeps the page title and actions in reach.',
  keywords: 'title header',
  playground: appBarPlayground,
  builder: _appBar,
);

const navigationBarPage = GalleryPage(
  id: 'navigation-bar',
  title: 'Navigation bar',
  summary: 'Switches between the main sections of an app.',
  keywords: 'bottom bar',
  playground: navigationBarPlayground,
  builder: _navigation,
);

const scaffoldPage = GalleryPage(
  id: 'scaffold',
  title: 'Scaffold',
  summary: 'A whole page: bars, scrolling, safe areas, keyboard and spacing.',
  keywords: 'page layout adaptive responsive grid breakpoints sidebar',
  playground: scaffoldPlayground,
  builder: _scaffold,
);

Widget _appBar(BuildContext context) => demos([
  const Demo(
    title: 'Large title',
    note: 'Scroll to fold it. Open a message to see the back button.',
    code: '''
CScaffold.list(
  title: 'Inbox',
  itemCount: mail.length,
  itemBuilder: (context, i) => MessageRow(mail[i]),
);''',
    child: Phone(child: _Mail(folder: 'Inbox')),
  ),
  const Demo(
    title: 'Cover',
    note: 'Pull down to stretch it.',
    code: '''
CScaffold(
  appBar: CAppBar('Lisbon', cover: photo, actions: [save]),
  footer: CButton('Book', onPressed: book),
  children: details,
);''',
    child: Phone(height: 520, child: _Trip()),
  ),
  const Demo(
    title: 'Compact, with a search field',
    note: 'Anything in bottom stays while the page scrolls.',
    code: '''
CScaffold.list(
  appBar: CAppBar('Inbox', size: .compact, bottom: search),
  itemCount: mail.length,
  itemBuilder: (context, i) => MessageRow(mail[i]),
);''',
    child: Phone(child: _Mail(folder: 'Inbox', search: true)),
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
    CDestination('Inbox', value: 0, icon: mail, badge: 3),
    CDestination('Saved', value: 1, icon: star, badge: 0),
    CDestination('Trash', value: 2, icon: trash),
  ],
);''',
    child: _choices(context, _folders),
  ),
  Demo(
    title: 'Floating',
    note: 'Floats above the bottom edge as a rounded pill.',
    code: '''
CNavigationBar(
  value: folder,
  variant: .floating,
  onChanged: select,
  destinations: folders,
);''',
    child: Stateful<String>(
      initial: _folders.first.value,
      builder: (value, select) => MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: CNavigationBar(
          value: value,
          variant: .floating,
          onChanged: select,
          destinations: _folders,
        ),
      ),
    ),
  ),
  Demo(
    title: 'Five destinations',
    code: '''
// In a CScaffold, tapping the current section scrolls it to the top.
CNavigationBar(
  value: section,
  destinations: sections,
  onChanged: (next) => setState(() => section = next),
);''',
    child: _choices(context, [
      for (final (name, icon) in [
        ('Feed', DemoIcon.bolt),
        ('Search', DemoIcon.search),
        ('Likes', DemoIcon.heart),
        ('Alerts', DemoIcon.bell),
        ('More', DemoIcon.more),
      ])
        CDestination(name, value: name, icon: icon.widget),
    ]),
  ),
  Demo(
    title: 'Only the label of the current section',
    code: '''
CNavigationBar(
  value: folder,
  labelVisibility: .selected,
  onChanged: select,
  destinations: folders,
);''',
    child: Stateful<String>(
      initial: _folders.first.value,
      builder: (value, select) => MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: CNavigationBar(
          value: value,
          labelVisibility: .selected,
          onChanged: select,
          destinations: _folders,
        ),
      ),
    ),
  ),
]);

Widget _choices(BuildContext context, List<CDestination<String>> choices) =>
    Stateful<String>(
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
            style: const CNavigationBarStyle(bar: .new(background: .surface)),
          ),
        ),
      ),
    );

Widget _scaffold(BuildContext context) => demos([
  const Demo(
    title: 'An app',
    note:
        'Pull to refresh. Tap the current section to scroll to the top. '
        'Select messages to swap the bottom bar for a footer.',
    code: '''
CScaffold.custom(
  bottomBar: CNavigationBar(
    value: folder,
    onChanged: select,
    destinations: folders,
  ),
  child: CScaffold.list(
    title: folder,
    onRefresh: load,
    floating: compose,
    itemCount: mail.length,
    itemBuilder: (context, i) => MessageRow(mail[i]),
  ),
);''',
    child: Phone(height: 560, child: _MailApp()),
  ),
  const Demo(
    title: 'A form',
    note:
        'Short pages fill the screen, so Spacer works. Long ones scroll. The '
        'footer rides on the keyboard.',
    code: '''
CScaffold(
  title: 'New event',
  footer: CButton('Create', onPressed: save),
  children: [
    const CTextField(label: 'Name'),
    const CTextField(label: 'Place'),
    const Spacer(),
    const Text('Guests get an invitation by email.'),
  ],
);''',
    child: Phone(height: 520, child: _EventForm()),
  ),
  const Demo(
    title: 'Sticky headers',
    note: 'Pinned slivers stop below the app bar by themselves.',
    code: '''
CScaffold.slivers(
  title: 'Photos',
  slivers: [
    for (final month in months)
      SliverMainAxisGroup(slivers: [
        PinnedHeaderSliver(child: MonthTitle(month)),
        SliverGrid.count(crossAxisCount: 3, children: month.photos),
      ]),
  ],
);''',
    child: Phone(height: 520, child: _Photos()),
  ),
  const Demo(
    title: 'Search and load more',
    note: 'Search by sender or subject. Scroll down for more mail.',
    code: '''
CScaffold.list(
  header: CTextField.search(onChanged: search),
  itemCount: mail.length,
  itemBuilder: (context, i) => MessageRow(mail[i]),
  empty: const Text('No matches'),
  onLoadMore: loadMore,
  hasMore: hasMore,
  listFooter: loading ? const Center(child: CSpinner()) : null,
);''',
    child: Phone(height: 440, child: _SearchMail()),
  ),
  const Demo(
    title: 'Inside a pane',
    note: 'Drag the folders sideways. Spacer fills any extra height.',
    code: '''
CScrollColumn(
  spacing: 12,
  children: [
    CScrollRow(spacing: 8, shadow: true, children: folders),
    const Spacer(),
    const Text('All changes saved'),
  ],
);''',
    child: CCard(
      child: SizedBox(
        height: 140,
        child: CScrollColumn(
          spacing: 12,
          children: [
            CScrollRow(
              spacing: 8,
              shadow: true,
              children: [
                CChip('Inbox'),
                CChip('Receipts'),
                CChip('Travel'),
                CChip('Subscriptions'),
                CChip('Work'),
                CChip('Family'),
                CChip('Drafts'),
                CChip('Archive'),
              ],
            ),
            Spacer(),
            Text('All changes saved'),
          ],
        ),
      ),
    ),
  ),
  const Demo(
    title: 'Adaptive scaffold',
    note:
        'Type a draft, then resize. Navigation changes at 600 and 1024 px. '
        'Wide previews scale down to fit.',
    code: '''
CScaffold.adaptive(
  value: folder,
  onChanged: select,
  destinations: folders,
  body: CGrid(
    columns: const CResponsive(sm: 1, md: 2, lg: 3),
    gap: 12,
    children: messages,
  ),
);''',
    child: _AdaptiveMail(),
  ),
]);

final List<CDestination<String>> _folders = [
  CDestination('Inbox', value: 'Inbox', icon: DemoIcon.mail.widget, badge: 3),
  CDestination('Saved', value: 'Saved', icon: DemoIcon.star.widget, badge: 0),
  CDestination('Trash', value: 'Trash', icon: DemoIcon.trash.widget),
];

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

/// The sections share one bottom bar. Each has a scaffold of its own.
class _MailApp extends StatefulWidget {
  const new();

  @override
  State<_MailApp> createState() => _MailAppState();
}

class _MailAppState extends State<_MailApp> {
  String _folder = 'Inbox';
  bool _selecting = false;

  @override
  Widget build(BuildContext context) => CScaffold.custom(
    bottomBar: _selecting
        ? null
        : CNavigationBar(
            value: _folder,
            onChanged: (folder) => setState(() => _folder = folder),
            destinations: _folders,
          ),
    child: _Mail(
      folder: _folder,
      selecting: _selecting,
      onSelecting: (value) => setState(() => _selecting = value),
    ),
  );
}

class _Mail extends StatefulWidget {
  const new({
    required this.folder,
    this.search = false,
    this.selecting = false,
    this.onSelecting,
  });

  final String folder;
  final bool search;
  final bool selecting;
  final ValueChanged<bool>? onSelecting;

  @override
  State<_Mail> createState() => _MailState();
}

class _MailState extends State<_Mail> {
  String _query = '';
  final _selected = <(String, String, String, CColor)>{};
  final _removed = <(String, String, String, CColor)>{};

  @override
  Widget build(BuildContext context) {
    final _Mail(:folder, :search, :selecting, :onSelecting) = widget;
    final source = switch (folder) {
      'Saved' => _messages.skip(3).take(4).toList(),
      'Trash' => _removed.toList(),
      _ => _messages,
    };
    final messages = source
        .where(
          (m) =>
              (folder == 'Trash' || !_removed.contains(m)) &&
              '${m.$1} ${m.$2}'.toLowerCase().contains(_query),
        )
        .toList();
    final actions = [
      if (onSelecting != null && messages.isNotEmpty)
        CButton(
          selecting ? 'Done' : 'Select',
          size: .sm,
          onPressed: () {
            _selected.clear();
            onSelecting(!selecting);
          },
          variant: .ghost,
        ),
    ];
    return CScaffold.list(
      appBar: CAppBar(
        folder,
        size: search ? .compact : .auto,
        actions: actions,
        bottom: search
            ? CTextField.search(
                placeholder: 'Search',
                onChanged: (text) =>
                    setState(() => _query = text.trim().toLowerCase()),
              )
            : null,
      ),
      onRefresh: onSelecting == null
          ? null
          : () => Future.delayed(const Duration(seconds: 1)),
      floating: onSelecting == null || selecting
          ? null
          : CButton.icon(
              DemoIcon.edit.widget,
              label: 'New message',
              onPressed: () {},
              variant: .filled,
            ),
      footer: selecting
          ? CButton(
              folder == 'Trash'
                  ? 'Restore (${_selected.length})'
                  : 'Move to trash (${_selected.length})',
              onPressed: _selected.isEmpty
                  ? null
                  : () {
                      if (folder == 'Trash') {
                        _removed.removeAll(_selected);
                      } else {
                        _removed.addAll(_selected);
                      }
                      _selected.clear();
                      onSelecting!(false);
                    },
              color: .danger,
            )
          : null,
      padding: const EdgeInsets.symmetric(vertical: 4),
      spacing: 0,
      itemCount: messages.length,
      itemBuilder: (context, i) {
        final message = messages[i];
        return _Row(
          message,
          selected: selecting ? _selected.contains(message) : null,
          toggle: !selecting
              ? null
              : () => setState(() {
                  if (!_selected.remove(message)) _selected.add(message);
                }),
        );
      },
      empty: Text(
        'Nothing in here',
        textAlign: TextAlign.center,
        style: TextStyle(color: CTheme.of(context).colors.muted),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const new(this.message, {this.selected, this.toggle});
  final bool? selected;
  final VoidCallback? toggle;

  final (String, String, String, CColor) message;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final (name, subject, time, color) = message;
    final small = theme.text.sm.copyWith(color: colors.muted);
    return CPressable(
      onPressed:
          toggle ??
          () => Navigator.push(
            context,
            CPageRoute<void>(
              transition: .slide,
              builder: (_) => CScaffold(
                title: 'Message',
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      CAvatar(name, color: color),
                      Expanded(
                        child: Text(name, style: theme.text.lg.semibold),
                      ),
                    ],
                  ),
                  Text(subject),
                ],
              ),
            ),
          ),
      builder: (context, state) => ColoredBox(
        color: colors.fill.withValues(
          alpha: (state.press * .12 + (state.hover + state.focus) * .06).clamp(
            0,
            1,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 11),
          child: Row(
            spacing: 12,
            children: [
              if (selected != null)
                CCheckbox(value: selected, onChanged: (_) => toggle!())
              else
                ExcludeSemantics(
                  child: CAvatar(name, color: color, size: .sm),
                ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: theme.text.base.semibold,
                    ),
                    Text(
                      subject,
                      maxLines: 1,
                      overflow: .ellipsis,
                      style: small,
                    ),
                  ],
                ),
              ),
              Text(time, style: small),
            ],
          ),
        ),
      ),
    );
  }
}

class _Trip extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return CScaffold(
      appBar: CAppBar(
        'Lisbon',
        cover: const _Sunset(),
        coverHeight: 240,
        actions: [
          CButton.icon(DemoIcon.heart.widget, label: 'Save', onPressed: () {}),
        ],
      ),
      footer: CButton('Book for €420', onPressed: () {}),
      children: [
        Text('Four days by the river', style: theme.text.lg.semibold),
        const Text(
          'Walk up to the castle in the morning, take the old tram through '
          'Alfama, and end the day with grilled fish by the water.',
        ),
        const CList(
          header: 'Included',
          children: [
            CListItem('Flights'),
            CListItem('Hotel with breakfast'),
            CListItem('Tram pass'),
            CListItem('Guided walk'),
          ],
        ),
      ],
    );
  }
}

/// Stands in for a photo.
class _Sunset extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) =>
      const CustomPaint(painter: _SunsetPainter(), size: Size.infinite);
}

class _SunsetPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas
      ..drawRect(
        rect,
        Paint()
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3B4C9B), Color(0xFFE58A7B), Color(0xFFF9C784)],
          ).createShader(rect),
      )
      ..drawCircle(
        Offset(size.width * .68, size.height * .56),
        size.height * .13,
        Paint()..color = const Color(0xFFFFE9C4),
      );
    for (final (height, color) in [
      (.62, const Color(0xFF8A5A83)),
      (.78, const Color(0xFF4C3A66)),
    ]) {
      final y = size.height * height;
      canvas.drawPath(
        Path()
          ..moveTo(0, y)
          ..quadraticBezierTo(size.width * .25, y - 44, size.width * .5, y)
          ..quadraticBezierTo(size.width * .75, y + 36, size.width, y - 14)
          ..lineTo(size.width, size.height)
          ..lineTo(0, size.height)
          ..close(),
        Paint()..color = color,
      );
    }
  }

  @override
  bool shouldRepaint(_SunsetPainter oldDelegate) => false;
}

class _EventForm extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'New event',
    footer: CButton('Create', onPressed: () {}),
    children: [
      const CTextField(label: 'Name', placeholder: 'Summer party'),
      const CTextField(label: 'Place', placeholder: 'The garden'),
      const Spacer(),
      Text(
        'Guests get an invitation by email.',
        textAlign: TextAlign.center,
        style: CTheme.of(context).text.sm
            .copyWith(color: CTheme.of(context).colors.muted),
      ),
    ],
  );
}

class _Photos extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return CScaffold.slivers(
      title: 'Photos',
      slivers: [
        for (final (index, month) in ['June', 'May', 'April'].indexed)
          SliverMainAxisGroup(
            slivers: [
              PinnedHeaderSliver(
                child: ColoredBox(
                  color: theme.colors.background,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(month, style: theme.text.base.semibold),
                  ),
                ),
              ),
              SliverGrid.count(
                crossAxisCount: 3,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                children: [
                  for (var i = 0; i < 9 + index * 3; i++)
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: const CShape(12),
                        color: HSLColor.fromAHSL(
                          1,
                          (index * 90 + i * 17) % 360,
                          .45,
                          .68,
                        ).toColor(),
                      ),
                    ),
                ],
              ),
            ],
          ),
      ],
    );
  }
}

class _SearchMail extends StatefulWidget {
  const new();

  @override
  State<_SearchMail> createState() => _SearchMailState();
}

class _SearchMailState extends State<_SearchMail> {
  String _query = '';
  int _limit = 6;
  bool _loading = false;

  Future<void> _more() async {
    final query = _query;
    setState(() => _loading = true);
    await Future<void>.delayed(const Duration(milliseconds: 600));
    if (!mounted) return;
    setState(() {
      if (_query == query) _limit += 6;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final matches = _messages
        .where(
          (message) =>
              '${message.$1} ${message.$2}'.toLowerCase().contains(_query),
        )
        .toList();
    final rows = matches.take(_limit).toList();
    return CScaffold.list(
      padding: EdgeInsets.zero,
      spacing: 0,
      header: Padding(
        padding: const EdgeInsets.all(16),
        child: CTextField.search(
          placeholder: 'Search mail',
          onChanged: (value) => setState(() {
            _query = value.trim().toLowerCase();
            _limit = 6;
          }),
        ),
      ),
      itemCount: rows.length,
      itemBuilder: (context, index) => _Row(rows[index]),
      empty: const Text('No matches', textAlign: TextAlign.center),
      hasMore: rows.length < matches.length,
      loadMoreThreshold: 40,
      onLoadMore: _more,
      listFooter: Padding(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: _loading
              ? const CSpinner(size: .sm)
              : Text('${rows.length} of ${matches.length}'),
        ),
      ),
    );
  }
}

class _AdaptiveMail extends StatefulWidget {
  const new();

  @override
  State<_AdaptiveMail> createState() => _AdaptiveMailState();
}

class _AdaptiveMailState extends State<_AdaptiveMail> {
  double _width = 400;
  String _folder = 'Inbox';
  bool _drawer = false;
  bool _auto = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      CSlider(
        label: 'Preview width',
        value: _width,
        min: 320,
        max: 1440,
        divisions: 140,
        format: (value) => '${value.round()} px',
        onChanged: (value) => setState(() => _width = value),
      ),
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (name, width) in [
            ('Phone', 400.0),
            ('Tablet', 768.0),
            ('Desktop', 1280.0),
          ])
            CButton(
              name,
              size: .sm,
              variant: _width == width ? .filled : .soft,
              onPressed: () => setState(() => _width = width),
            ),
        ],
      ),
      CSwitch(
        label: 'Drawer on small screens',
        value: _drawer,
        onChanged: (value) => setState(() => _drawer = value),
      ),
      CSwitch(
        label: 'Automatic grid columns',
        value: _auto,
        onChanged: (value) => setState(() => _auto = value),
      ),
      FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: _width,
          height: 540,
          child: Phone(
            width: _width,
            height: 540,
            child: CScaffold.adaptive(
              value: _folder,
              onChanged: (value) => setState(() => _folder = value),
              destinations: _folders,
              navigation: CResponsive(
                sm: _drawer ? CNavigation.drawer : CNavigation.bottom,
                md: CNavigation.collapsed,
                lg: CNavigation.sidebar,
              ),
              body: Builder(builder: _body),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _body(BuildContext context) {
    final messages = [
      for (final (name, subject, time, _)
          in _messages
              .skip(switch (_folder) {
                'Saved' => 3,
                'Trash' => 7,
                _ => 0,
              })
              .take(6))
        CCard(title: name, description: subject, child: Text(time)),
    ];
    final gap = context.responsive<double>(sm: 8, md: 12, lg: 16);
    return ListView(
      primary: false,
      padding: const EdgeInsets.all(20),
      children: [
        Text(_folder, style: CTheme.of(context).text.xl),
        const SizedBox(height: 12),
        const CTextField(placeholder: 'Write a draft'),
        const SizedBox(height: 16),
        if (_auto)
          CGrid.auto(minItemWidth: 220, gap: gap, children: messages)
        else
          CGrid(
            columns: const CResponsive(sm: 1, md: 2, lg: 3),
            gap: gap,
            children: messages,
          ),
      ],
    );
  }
}
