import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/gestures.dart';
import 'package:flutter/widgets.dart';

const refreshPage = GalleryPage(
  id: 'refresh',
  title: 'Pull to refresh',
  summary: 'Pull down at the top of a list to check for updates.',
  keywords: 'pull',
  playground: refreshPlayground,
  builder: _refresh,
);

const swipeActionsPage = GalleryPage(
  id: 'swipe-actions',
  title: 'Swipe actions',
  summary: 'Slide a row to reach its actions.',
  playground: swipePlayground,
  builder: _swipe,
);

Widget _refresh(BuildContext context) => demos([
  const Demo(
    title: 'Check for mail',
    note:
        'Pull until the arc stops growing, then release. A mouse works too, '
        'or press Refresh.',
    code: '''
CRefresh(
  controller: inbox,
  variant: .pill,
  onRefresh: loadMail,
  child: ListView(children: messages),
)

// The list shows that it loads, so the button doesn't have to.
CButton('Refresh', loading: false, onPressed: inbox.refresh)''',
    child: _Inbox(refresh: true),
  ),
  const Demo(
    title: 'Your own indicator',
    note: 'Built from the phase and how far the list is pulled.',
    code: '''
CRefresh(
  onRefresh: loadMail,
  indicatorBuilder: (context, phase, progress) => Opacity(
    opacity: progress,
    child: Text(phase == .refreshing ? 'Brewing…' : 'Pull for coffee'),
  ),
  child: ListView(children: messages),
)''',
    child: _Coffee(),
  ),
  const Demo(
    title: 'When it fails',
    note: 'The first try is offline. The list stays, and you can try again.',
    code: '''
Future<void> load() async {
  try {
    messages = await api.messages();
  } on NetworkException {
    CToast.show(context, 'No connection', color: .danger);
  }
}''',
    child: _Offline(),
  ),
]);

/// A frame for a short list.
class _Frame extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 460),
      child: CCard(
        style: const CCardStyle(padding: EdgeInsets.zero),
        child: ClipPath(
          clipper: ShapeBorderClipper(shape: CShape(CTheme.of(context).radius)),
          child: SizedBox(height: 260, child: child),
        ),
      ),
    ),
  );
}

class _Coffee extends StatefulWidget {
  const new();

  @override
  State<_Coffee> createState() => _CoffeeState();
}

class _CoffeeState extends State<_Coffee> {
  int _cups = 3;

  Future<void> _brew() async {
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _cups++);
  }

  @override
  Widget build(BuildContext context) => _Frame(
    child: CRefresh(
      onRefresh: _brew,
      indicatorBuilder: (context, phase, progress) => Opacity(
        opacity: progress,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            Transform.rotate(
              angle: (1 - progress) * -math.pi / 2,
              child: DemoIcon.leaf.widget,
            ),
            Text(switch (phase) {
              .pulling || .settling => 'Pull for coffee',
              .armed => 'Let go',
              .refreshing => 'Brewing…',
            }),
          ],
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          for (var i = _cups; i > 0; i--)
            CListItem('Cup $i', leading: DemoIcon.leaf.widget),
        ],
      ),
    ),
  );
}

class _Offline extends StatefulWidget {
  const new();

  @override
  State<_Offline> createState() => _OfflineState();
}

class _OfflineState extends State<_Offline> {
  final _controller = CRefreshController();
  bool _failed = false;
  int _tries = 0;

  Future<void> _load() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _failed = (_tries++).isEven);
  }

  @override
  Widget build(BuildContext context) => _Frame(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CReveal(
          visible: _failed,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: CAlert(
              'No connection',
              color: .danger,
              trailing: CButton(
                'Try again',
                size: .sm,
                variant: .soft,
                color: .danger,
                loading: false,
                onPressed: _controller.refresh,
              ),
            ),
          ),
        ),
        Expanded(
          child: CRefresh(
            controller: _controller,
            variant: .pill,
            onRefresh: _load,
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                for (final (name, subject, _, _) in _mail.take(6))
                  CListItem(name, description: subject),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Widget _swipe(BuildContext context) => demos([
  const Demo(
    title: 'Manage mail',
    note:
        'Swipe either way, or focus a row and use the arrow keys. '
        'A full swipe marks mail as read or deletes it.',
    code: '''
CSwipeActions(
  key: ValueKey(mail.id),
  start: [CSwipeAction('Read', icon: envelope, onPressed: read)],
  end: [
    CSwipeAction(
      'Delete',
      icon: trash,
      color: .danger,
      dismisses: true,
      onPressed: remove,
    ),
    CSwipeAction('Star', icon: star, color: .warning, onPressed: save),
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
  CRefreshVariant _variant = CRefreshVariant.arc;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll
          .animateTo(
            0,
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeOutCubic,
          )
          .ignore();
    }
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
    final card = Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: CCard(
          style: const CCardStyle(padding: EdgeInsets.zero),
          child: ClipRSuperellipse(
            borderRadius: BorderRadius.circular(theme.radius),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text('Inbox', style: theme.text.lg.semibold),
                      ),
                      CButton(
                        widget.refresh ? 'Refresh' : 'Reset',
                        size: .sm,
                        // The list has an indicator already.
                        loading: widget.refresh ? false : null,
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
                        variant: .ghost,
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
                          variant: _variant,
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
    if (!widget.refresh) return card;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        CTabs<CRefreshVariant>(
          value: _variant,
          onChanged: (value) => setState(() => _variant = value),
          tabs: [
            for (final variant in CRefreshVariant.values)
              CTab(titleOf(variant), value: variant),
          ],
        ),
        card,
      ],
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
                child: CAvatar(name, color: color, size: .sm),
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
                                ? theme.text.base
                                : theme.text.base.semibold,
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
                          style: theme.text.xs.copyWith(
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
                      style: theme.text.sm.copyWith(color: theme.colors.muted),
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
          read ? 'Unread' : 'Read',
          icon: DemoIcon.mail.widget,
          onPressed: () => _toggle(_read, id),
        ),
      ],
      end: [
        CSwipeAction(
          'Delete',
          icon: DemoIcon.trash.widget,
          color: .danger,
          dismisses: true,
          onPressed: () => setState(() => _ids.remove(id)),
        ),
        CSwipeAction(
          starred ? 'Unstar' : 'Star',
          icon: DemoIcon.star.widget,
          color: .warning,
          onPressed: () => _toggle(_starred, id),
        ),
      ],
      child: row,
    );
  }
}
