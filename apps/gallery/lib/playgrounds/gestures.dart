import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

Playground refreshPlayground(BuildContext context) {
  const kind = PlaygroundChoice<CRefreshVariant?>('Indicator', .arc, {
    'Arc': .arc,
    'Spinner': .spinner,
    'Pill': .pill,
    'Your own': null,
  });
  const wait = PlaygroundSlider(
    'Network delay (ms)',
    1200,
    min: 200,
    max: 4000,
    divisions: 19,
  );
  const rows = PlaygroundSlider('Rows', 8, max: 20);
  const fails = PlaygroundToggle('It fails', false);
  const enabled = enabledControl;
  return Playground(
    controls: const [kind, wait, rows, fails, enabled],
    builder: (context, v) => _Refresh(
      variant: v(kind),
      wait: Duration(milliseconds: v(wait).round()),
      rows: v(rows).round(),
      fails: v(fails),
      enabled: v(enabled),
    ),
    code: (v) => v.write(
      'CRefresh',
      [
        'controller: inbox',
        if (v(kind) case final kind?)
          'variant: .${kind.name}'
        else
          writeCall('indicatorBuilder: (context, phase, progress) => Opacity', [
            'opacity: progress',
            'child: Text(phase.name)',
          ]),
        'onRefresh: loadMail',
        'child: ListView(children: messages)',
      ],
      of: [enabled],
    ),
  );
}

class _Refresh extends StatefulWidget {
  const new({
    required this.variant,
    required this.wait,
    required this.rows,
    required this.fails,
    required this.enabled,
  });

  final CRefreshVariant? variant;
  final Duration wait;
  final int rows;
  final bool fails;
  final bool enabled;

  @override
  State<_Refresh> createState() => _RefreshState();
}

class _RefreshState extends State<_Refresh> {
  final _controller = CRefreshController();
  int _loads = 0;

  Future<void> _load() async {
    await Future<void>.delayed(widget.wait);
    if (!mounted) return;
    if (widget.fails) {
      CToast.show(context, 'No connection', color: .danger);
      return;
    }
    setState(() => _loads++);
  }

  @override
  Widget build(BuildContext context) => CCard(
    clip: true,
    style: const .new(padding: EdgeInsets.zero),
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Expanded(child: Text('Inbox', style: context.text.lg.semibold)),
              CButton(
                'Refresh',
                size: .sm,
                variant: .ghost,
                // The list shows that it loads.
                loading: false,
                onPressed: widget.enabled ? _controller.refresh : null,
              ),
            ],
          ),
        ),
        const CSeparator(),
        SizedBox(
          height: 260,
          child: CRefresh(
            controller: _controller,
            enabled: widget.enabled,
            variant: widget.variant,
            indicatorBuilder: widget.variant == null
                ? (context, phase, progress) => Opacity(
                    opacity: progress,
                    child: Text(switch (phase) {
                      .pulling || .settling => 'Keep pulling',
                      .armed => 'Let go',
                      .refreshing => 'Looking for mail…',
                    }),
                  )
                : null,
            onRefresh: _load,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (var i = widget.rows + _loads; i > _loads; i--)
                  CListItem('Message $i'),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

Playground swipePlayground(BuildContext context) {
  const start = PlaygroundSlider('Actions at the start', 1, max: 2);
  const end = PlaygroundSlider('Actions at the end', 2, max: 3);
  const width = PlaygroundSlider(
    'Width of an action',
    80,
    min: 56,
    max: 120,
    divisions: 16,
  );
  const dismisses = PlaygroundToggle('Delete removes the row', true);
  const gone = PlaygroundState('gone', false);
  return Playground(
    controls: const [start, end, width, dismisses, gone],
    builder: (context, v) {
      if (v(gone)) {
        return CButton(
          'Bring it back',
          variant: .soft,
          onPressed: () => v.set(gone, false),
        );
      }
      return CCard(
        clip: true,
        style: const .new(padding: EdgeInsets.zero),
        child: CSwipeActions(
          key: ValueKey((v(start), v(end))),
          style: .new(actionWidth: v(width)),
          start: [
            for (final (name, icon, color) in const [
              ('Read', DemoIcon.mail, CColor.accent),
              ('Pin', DemoIcon.bolt, CColor.violet),
            ].take(v(start).round()))
              CSwipeAction(
                name,
                icon: icon.widget,
                color: color,
                onPressed: () => CToast.show(context, name),
              ),
          ],
          end: [
            for (final (name, icon, color) in const [
              ('Delete', DemoIcon.trash, CColor.danger),
              ('Star', DemoIcon.star, CColor.warning),
              ('Share', DemoIcon.share, CColor.accent),
            ].take(v(end).round()))
              CSwipeAction(
                name,
                icon: icon.widget,
                color: color,
                dismisses: v(dismisses) && name == 'Delete',
                onPressed: () => v(dismisses) && name == 'Delete'
                    ? v.set(gone, true)
                    : CToast.show(context, name),
              ),
          ],
          child: const CListItem(
            'Nora Chen',
            description: 'Swipe me either way',
            leading: CAvatar('Nora Chen', size: .sm, color: .accent),
          ),
        ),
      );
    },
    code: (v) => writeCall('CSwipeActions', [
      'key: ValueKey(mail.id)',
      'style: const .new(actionWidth: ${playgroundNumber(v(width))})',
      if (v(start) > 0)
        writeItems([
          "CSwipeAction('Read', icon: envelope, onPressed: read)",
        ], name: 'start'),
      if (v(end) > 0)
        writeItems([
          writeCall('CSwipeAction', [
            "'Delete'",
            'icon: trash',
            'color: .danger',
            if (v(dismisses)) 'dismisses: true',
            'onPressed: remove',
          ]),
        ], name: 'end'),
      'child: message',
    ]),
  );
}

Playground sortablePlayground(BuildContext context) {
  const items = PlaygroundState('items', ['Plan', 'Design', 'Build', 'Ship']);
  const side = PlaygroundChoice<CSide>('Handle', .end, {
    'Start': .start,
    'End': .end,
  }, param: 'handleSide');
  const spacing = PlaygroundSlider(
    'Spacing',
    8,
    max: 24,
    divisions: 12,
    param: 'spacing',
  );
  const handle = PlaygroundToggle('Show the handle', true);
  const cards = PlaygroundToggle('Rows as cards', true);
  const press = PlaygroundToggle('Hold to drag', true, param: 'longPress');
  const enabled = interactiveControl;
  return Playground(
    controls: const [items, side, spacing, handle, cards, press, enabled],
    builder: (context, v) => CSortableList<String>(
      items: v(items),
      itemKey: ValueKey.new,
      shrinkWrap: true,
      handleSide: v(side),
      spacing: v(spacing),
      handle: v(handle) ? const CSortableGrip() : null,
      longPress: v(press),
      itemBuilder: (_, item) => Text(item),
      rowDecorator: v(cards)
          ? (_, _, row) => CCard(
              style: const .new(
                padding: EdgeInsets.symmetric(vertical: 4, horizontal: 12),
              ),
              child: row,
            )
          : null,
      onChanged: v(enabled) ? (next) => v.set(items, next) : null,
    ),
    code: (v) => v.write('CSortableList<String>', [
      'items: tasks',
      'itemKey: ValueKey.new',
      'itemBuilder: (context, task) => Text(task)',
      if (!v(handle)) 'handle: null',
      if (v(cards)) 'rowDecorator: (context, task, row) => CCard(child: row)',
      saves('tasks', enabled: v(enabled)),
    ]),
  );
}
