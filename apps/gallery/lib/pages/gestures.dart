import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const refreshPage = GalleryPage(
  id: 'refresh',
  title: 'Pull to refresh',
  summary: 'Pull down at the top of a list to check for updates.',
  builder: _refresh,
);

const swipeActionsPage = GalleryPage(
  id: 'swipe-actions',
  title: 'Swipe actions',
  summary: 'Slide a row to reach its actions.',
  builder: _swipe,
);

Widget _refresh(BuildContext context) => demos([
  const Demo(
    title: 'Check for mail',
    note: 'Pull until the arc stops growing, then release. Or press Refresh.',
    code: '''
final inbox = CRefreshController();

CRefresh(
  controller: inbox,
  onRefresh: loadMail,
  child: ListView(children: messages),
)

CButton(onPressed: inbox.refresh, child: const Text('Refresh'))''',
    child: _Inbox(refresh: true),
  ),
]);

Widget _swipe(BuildContext context) => demos([
  const Demo(
    title: 'Manage mail',
    note:
        'Swipe either way, or focus a row and use the arrow keys. '
        'A full swipe marks mail as read or deletes it.',
    code: '''
CSwipeActions(
  key: ValueKey(mail.id),
  start: [CSwipeAction(icon: envelope, label: 'Read', onPressed: read)],
  end: [
    CSwipeAction(
      icon: trash, label: 'Delete', color: .danger,
      dismisses: true, onPressed: remove,
    ),
    CSwipeAction(icon: star, label: 'Star', color: .warning, onPressed: save),
  ],
  child: message,
)''',
    child: _Inbox(refresh: false),
  ),
]);

const List<(String, String, String, CColor)> _mail = [
  ('Nora Chen', 'Friday at the studio', '9:42', CColor.accent),
  ('Miles Reed', 'Print proofs are ready', '9:15', CColor.success),
  ('Julia Park', 'A few notes on the cover', '8:50', CColor.warning),
  ('Sam Ellis', 'Revised production plan', '8:12', CColor.neutral),
  ('Ada Kim', 'Summer reading list', '7:30', CColor.danger),
  ('Ida Lane', 'Dinner on Saturday?', '7:10', CColor.accent),
  ('Leo Ortiz', 'Travel receipts', '6:48', CColor.success),
  ('Ben Hart', 'Launch photos', '6:25', CColor.neutral),
];

class _Inbox extends StatefulWidget {
  const new({required this.refresh});
  final bool refresh;

  @override
  State<_Inbox> createState() => _InboxState();
}

class _InboxState extends State<_Inbox> {
  final _controller = CRefreshController();
  final _starred = <int>{};
  final _read = <int>{2, 3, 5, 6};
  late final List<int> _ids = [
    for (var i = widget.refresh ? 3 : 0; i < _mail.length; i++) i,
  ];
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_scroll.offset > 0) _scroll.jumpTo(0);
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() {
      final next = (_ids.first - 1) % _mail.length;
      _ids
        ..remove(next)
        ..insert(0, next);
      _read.remove(next);
    });
  }

  void _toggle(Set<int> items, int id) => setState(() {
    if (!items.remove(id)) items.add(id);
  });

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final list = ListView(
      controller: _scroll,
      padding: EdgeInsets.zero,
      children: [for (final id in _ids) _message(context, id)],
    );
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: CCard(
          style: const CCardStyle(padding: EdgeInsets.zero),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(theme.radii.xl),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Inbox',
                          style: theme.typography.lg.semibold,
                        ),
                      ),
                      CButton(
                        variant: .ghost,
                        size: .sm,
                        onPressed: widget.refresh
                            ? _controller.refresh
                            : () => setState(() {
                                _ids
                                  ..clear()
                                  ..addAll(
                                    Iterable<int>.generate(_mail.length),
                                  );
                                _starred.clear();
                                _read
                                  ..clear()
                                  ..addAll([2, 3, 5, 6]);
                              }),
                        child: Text(widget.refresh ? 'Refresh' : 'Reset'),
                      ),
                    ],
                  ),
                ),
                const CSeparator(),
                SizedBox(
                  height: 291,
                  child: widget.refresh
                      ? CRefresh(
                          controller: _controller,
                          onRefresh: _load,
                          child: list,
                        )
                      : _ids.isEmpty
                      ? const Center(child: Text('Inbox empty'))
                      : list,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _message(BuildContext context, int id) {
    final theme = CTheme.of(context);
    final (name, subject, time, color) = _mail[id];
    final read = _read.contains(id);
    final starred = _starred.contains(id);
    final row = Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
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
                      spacing: 6,
                      children: [
                        Expanded(
                          child: Text(
                            name,
                            overflow: TextOverflow.ellipsis,
                            style: read
                                ? theme.typography.base
                                : theme.typography.base.semibold,
                          ),
                        ),
                        if (starred)
                          IconTheme(
                            data: IconThemeData(
                              size: 16,
                              color: theme.colors.warning,
                            ),
                            child: DemoIcon.star.widget,
                          ),
                        Text(
                          time,
                          style: theme.typography.xs.copyWith(
                            color: theme.colors.muted,
                          ),
                        ),
                        if (!read)
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colors.accent,
                            ),
                            child: const SizedBox.square(dimension: 7),
                          ),
                      ],
                    ),
                    Text(
                      subject,
                      overflow: TextOverflow.ellipsis,
                      style: theme.typography.sm.copyWith(
                        color: theme.colors.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const Padding(
          padding: EdgeInsetsDirectional.only(start: 68),
          child: CSeparator(),
        ),
      ],
    );
    if (widget.refresh) return row;
    return CSwipeActions(
      key: ValueKey(id),
      start: [
        CSwipeAction(
          icon: DemoIcon.mail.widget,
          label: read ? 'Unread' : 'Read',
          onPressed: () => _toggle(_read, id),
        ),
      ],
      end: [
        CSwipeAction(
          icon: DemoIcon.trash.widget,
          label: 'Delete',
          color: .danger,
          dismisses: true,
          onPressed: () => setState(() => _ids.remove(id)),
        ),
        CSwipeAction(
          icon: DemoIcon.star.widget,
          label: starred ? 'Unstar' : 'Star',
          color: .warning,
          onPressed: () => _toggle(_starred, id),
        ),
      ],
      child: row,
    );
  }
}
