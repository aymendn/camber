import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:camber_gallery/scenes.dart';
import 'package:flutter/widgets.dart';

void _noop() {}

List<Widget> _rows(int count) => [
  for (var i = 1; i <= count; i++) CListItem('Item $i', onPressed: _noop),
];

Playground scaffoldPlayground(BuildContext context) {
  const rows = PlaygroundSlider('Rows', 12, max: 30);
  const spacing = PlaygroundSlider('Spacing', 0, max: 32, divisions: 16);
  const bar = PlaygroundChoice('Bottom', 'Bar', {
    'None': 'None',
    'Bar': 'Bar',
    'Footer': 'Footer',
  });
  const floating = PlaygroundToggle('Floating button', true);
  const refresh = PlaygroundToggle('Pull to refresh', false);
  const hide = PlaygroundToggle(
    'Hide bars on scroll',
    false,
    param: 'hideBarsOnScroll',
  );
  const page = PlaygroundState('page', 'Home');
  return Playground(
    controls: const [rows, spacing, bar, floating, refresh, hide, page],
    builder: (context, v) => Phone(
      height: 480,
      child: CScaffold(
        title: 'Shop',
        spacing: v(spacing),
        hideBarsOnScroll: v(hide),
        onRefresh: v(refresh)
            ? () => Future.delayed(const Duration(seconds: 1))
            : null,
        floating: v(floating)
            ? CButton.icon(
                DemoIcon.plus.widget,
                label: 'Add',
                variant: .filled,
                onPressed: _noop,
              )
            : null,
        bottomBar: v(bar) == 'Bar'
            ? CNavigationBar<String>(
                value: v(page),
                onChanged: (value) => v.set(page, value),
                destinations: _destinations(3),
              )
            : null,
        footer: v(bar) == 'Footer'
            ? const CButton('Check out', onPressed: _noop)
            : null,
        children: _rows(v(rows).round()),
      ),
    ),
    code: (v) => v.write(
      'CScaffold',
      [
        "title: 'Shop'",
        if (v(spacing) != 16) 'spacing: ${playgroundNumber(v(spacing))}',
        if (v(refresh)) 'onRefresh: load',
        if (v(floating)) 'floating: addButton',
        if (v(bar) == 'Bar') 'bottomBar: navigationBar',
        if (v(bar) == 'Footer')
          "footer: CButton('Check out', onPressed: checkOut)",
        'children: rows',
      ],
      of: [hide],
    ),
  );
}

Playground appBarPlayground(BuildContext context) {
  final size = playgroundEnum<CTitleSize>(
    'Title',
    CTitleSize.values,
    .auto,
    param: 'size',
  );
  const actions = PlaygroundSlider('Actions', 1, max: 3);
  final description = PlaygroundToggle.on(
    'Description',
    "description: '12 unread'",
  );
  const back = PlaygroundToggle('Back button', false);
  const search = PlaygroundToggle('Search below', false);
  const cover = PlaygroundToggle('Cover', false);
  return Playground(
    controls: [size, actions, description, back, search, cover],
    builder: (context, v) => Phone(
      height: 440,
      child: CScaffold(
        appBar: CAppBar(
          'Inbox',
          size: v(size),
          description: v(description) ? '12 unread' : null,
          onBack: v(back) ? _noop : null,
          cover: v(cover) ? const CImage(SceneImage(.ocean)) : null,
          coverHeight: 220,
          bottom: v(search) ? const CTextField.search() : null,
          actions: [
            for (final (icon, label) in const [
              (DemoIcon.edit, 'Write'),
              (DemoIcon.heart, 'Favorites'),
              (DemoIcon.more, 'More'),
            ].take(v(actions).round()))
              CButton.icon(icon.widget, label: label, onPressed: _noop),
          ],
        ),
        spacing: 0,
        children: _rows(16),
      ),
    ),
    code: (v) => v.write(
      'CAppBar',
      [
        "'Inbox'",
        if (v(back)) 'onBack: close',
        if (v(cover)) ...['cover: photo', 'coverHeight: 220'],
        if (v(search)) 'bottom: const CTextField.search()',
        if (v(actions) > 0)
          writeItems(
            const [
              'write',
              'favorites',
              'more',
            ].take(v(actions).round()).toList(),
            name: 'actions',
          ),
      ],
      of: [size, description],
    ),
  );
}

List<CDestination<String>> _destinations(int count, {bool badges = false}) => [
  for (final (index, (name, icon)) in const [
    ('Home', DemoIcon.bolt),
    ('Search', DemoIcon.search),
    ('Saved', DemoIcon.heart),
    ('Alerts', DemoIcon.bell),
    ('More', DemoIcon.more),
  ].take(count).indexed)
    CDestination(
      name,
      value: name,
      icon: icon.widget,
      badge: badges && index > 0 ? (index == 1 ? 3 : 0) : null,
    ),
];

Playground navigationBarPlayground(BuildContext context) {
  const page = PlaygroundState('page', 'Home');
  final variant = playgroundEnum<CNavigationBarVariant>(
    'Variant',
    CNavigationBarVariant.values,
    .attached,
    param: 'variant',
  );
  final labels = playgroundEnum<CLabelVisibility>(
    'Labels',
    CLabelVisibility.values,
    .always,
    param: 'labelVisibility',
  );
  const count = PlaygroundSlider('Destinations', 4, min: 2, max: 5);
  const badges = PlaygroundToggle('Badges', true);
  return Playground(
    controls: [page, variant, labels, count, badges],
    builder: (context, v) {
      final destinations = _destinations(v(count).round(), badges: v(badges));
      return MediaQuery.removePadding(
        context: context,
        removeBottom: true,
        child: CNavigationBar<String>(
          // The open one may be gone.
          value: destinations.any((item) => item.value == v(page))
              ? v(page)
              : 'Home',
          onChanged: (value) => v.set(page, value),
          variant: v(variant),
          labelVisibility: v(labels),
          destinations: destinations,
        ),
      );
    },
    code: (v) => v.write('CNavigationBar', [
      'value: page',
      'onChanged: open',
      writeItems([
        "const CDestination('Home', value: 'home', icon: Icon(homeIcon))",
        if (v(badges))
          writeCall('const CDestination', [
            "'Search'",
            "value: 'search'",
            'icon: Icon(searchIcon)',
            'badge: 3',
          ]),
      ], name: 'destinations'),
    ]),
  );
}

Playground sidebarPlayground(BuildContext context) {
  const page = PlaygroundState<String?>('page', 'Orders');
  const collapsed = PlaygroundToggle('Collapsed', false, param: 'collapsed');
  const width = PlaygroundSlider(
    'Width',
    220,
    min: 160,
    max: 300,
    divisions: 14,
    param: 'width',
    omit: null,
  );
  const small = PlaygroundSlider(
    'Width while collapsed',
    64,
    min: 48,
    max: 96,
    divisions: 12,
    param: 'collapsedWidth',
    omit: null,
  );
  const side = PlaygroundChoice<CSide>('Side', .start, {
    'Start': .start,
    'End': .end,
  }, param: 'side');
  const resizable = PlaygroundToggle('Resizable', true);
  const button = PlaygroundToggle('Collapse button', true);
  const header = PlaygroundToggle('Header', true);
  const footer = PlaygroundToggle('Footer', true);
  const expandable = PlaygroundToggle('Groups fold', true);
  return Playground(
    maxWidth: 860,
    controls: const [
      page,
      width,
      small,
      side,
      collapsed,
      resizable,
      button,
      header,
      footer,
      expandable,
    ],
    builder: (context, v) {
      final sidebar = CSidebar<String>(
        // A width that was dragged wins over the parameter until then.
        key: ValueKey(v(width)),
        value: v(page),
        onChanged: (value) => v.set(page, value),
        side: v(side),
        width: v(width),
        collapsedWidth: v(small),
        style: const .new(minWidth: 140, maxWidth: 320),
        collapsed: v(collapsed),
        onCollapsedChanged: v(button)
            ? (value) => v.set(collapsed, value)
            : null,
        resizable: v(resizable),
        header: v(header)
            ? Text(
                'Camber Coffee',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: context.text.base.semibold,
              )
            : null,
        collapsedHeader: v(header) ? DemoIcon.leaf.widget : null,
        footer: v(footer)
            ? const CListItem('Lina Haddad', leading: _Me())
            : null,
        collapsedFooter: v(footer) ? const _Me() : null,
        groups: [
          CSidebarGroup([
            for (final (name, icon, badge) in const [
              ('Overview', DemoIcon.bolt, null),
              ('Orders', DemoIcon.mail, 3),
              ('Products', DemoIcon.leaf, 0),
            ])
              CDestination(name, value: name, icon: icon.widget, badge: badge),
          ]),
          CSidebarGroup(
            [
              for (final (name, icon) in const [
                ('Team', DemoIcon.heart),
                ('Security', DemoIcon.shield),
              ])
                CDestination(name, value: name, icon: icon.widget),
            ],
            title: 'Settings',
            expandable: v(expandable),
          ),
        ],
      );
      final content = Expanded(child: _Page(v(page) ?? 'Overview'));
      return CCard(
        clip: true,
        style: const .new(padding: EdgeInsets.zero),
        child: SizedBox(
          height: 440,
          child: LayoutBuilder(
            builder: (context, bounds) => SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SizedBox(
                width: bounds.maxWidth.clamp(520.0, double.infinity),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: v(side) == CSide.start
                      ? [sidebar, content]
                      : [content, sidebar],
                ),
              ),
            ),
          ),
        ),
      );
    },
    code: (v) => v.write(
      'CSidebar',
      [
        'value: page',
        'onChanged: open',
        if (v(button)) ...[
          'collapsed: collapsed',
          'onCollapsedChanged: (value) => setState(() => collapsed = value)',
        ] else if (v(collapsed))
          'collapsed: true',
        if (v(resizable)) 'resizable: true',
        if (v(header)) ...[
          "header: const Text('Camber Coffee')",
          'collapsedHeader: const Logo()',
        ],
        if (v(footer)) ...['footer: account', 'collapsedFooter: avatar'],
        if (v(expandable))
          writeItems([
            "CSidebarGroup(settings, title: 'Settings', expandable: true)",
          ], name: 'groups')
        else
          'groups: groups',
      ],
      of: [width, small, side],
    ),
  );
}

class _Me extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => const ExcludeSemantics(
    child: CAvatar('Lina Haddad', size: .sm, color: .accent),
  );
}

/// What the open destination shows.
class _Page extends StatelessWidget {
  const new(this.name);

  final String name;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.all(20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        Text(name, style: context.text.xl.semibold),
        switch (name) {
          'Overview' => const Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              CCard(variant: .filled, title: '€1,248', description: 'Today'),
              CProgress(label: 'Monthly goal', value: .7, valueText: '70%'),
            ],
          ),
          'Orders' => const Column(
            children: [
              CListItem('Ana Silva', description: '#1042 · €128'),
              CListItem('Kenji Mori', description: '#1041 · €42'),
              CListItem('Sara Haddad', description: '#1040 · €310'),
            ],
          ),
          'Products' => const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [CChip('Espresso'), CChip('Filter'), CChip('Beans')],
          ),
          'Team' => const Align(
            alignment: AlignmentDirectional.centerStart,
            child: CAvatarGroup(
              children: [
                CAvatar('Lina Haddad', color: .accent),
                CAvatar('Omar Ali', color: .teal),
                CAvatar('Maya Chen', color: .orange),
              ],
            ),
          ),
          _ => Stateful<bool>(
            initial: true,
            builder: (value, change) => CSwitch(
              label: 'Two-step sign in',
              value: value,
              onChanged: change,
            ),
          ),
        },
      ],
    ),
  );
}

Playground panelsPlayground(BuildContext context) {
  final axis = axisControl();
  const count = PlaygroundSlider('Panels', 3, min: 2, max: 4);
  const size = PlaygroundSlider(
    'First panel starts at',
    140,
    min: 60,
    max: 240,
    divisions: 18,
  );
  const min = PlaygroundSlider(
    'Smallest size',
    60,
    min: 10,
    max: 120,
    divisions: 11,
  );
  const collapsible = PlaygroundToggle('First collapses', true);
  const fixed = PlaygroundToggle('First is fixed', false);
  const line = PlaygroundToggle('Line', false);
  const enabled = enabledControl;
  return Playground(
    maxWidth: 860,
    controls: [axis, count, size, min, collapsible, fixed, line, enabled],
    builder: (context, v) => _Panels(
      // The first sizes are read once.
      key: ValueKey((v(axis), v(count), v(size), v(fixed), v(collapsible))),
      axis: v(axis),
      count: v(count).round(),
      size: v(size),
      min: v(min),
      collapsible: v(collapsible) && !v(fixed),
      fixed: v(fixed),
      line: v(line),
      enabled: v(enabled),
    ),
    code: (v) => v.write(
      'CResizablePanels.multi',
      [
        if (v(collapsible) && !v(fixed)) 'controller: panels',
        if (v(line)) 'style: const .new(divider: .new(background: .separator))',
        writeItems([
          writeCall('CResizablePanel', [
            'initialSize: ${playgroundNumber(v(size))}',
            if (v(fixed))
              'fixed: true'
            else
              'minSize: ${playgroundNumber(v(min))}',
            if (v(collapsible) && !v(fixed)) 'collapsible: true',
            'child: files',
          ]),
          for (final name in _panels.skip(1).take(v(count).round() - 1))
            writeCall('CResizablePanel', [
              'minSize: ${playgroundNumber(v(min))}',
              'child: ${name.toLowerCase()}',
            ]),
        ], name: 'panels'),
      ],
      of: [axis, enabled],
    ),
  );
}

const _panels = ['Files', 'Editor', 'Preview', 'Console'];

class _Panels extends StatefulWidget {
  const new({
    required this.axis,
    required this.count,
    required this.size,
    required this.min,
    required this.collapsible,
    required this.fixed,
    required this.line,
    required this.enabled,
    super.key,
  });

  final Axis axis;
  final int count;
  final double size;
  final double min;
  final bool collapsible;
  final bool fixed;
  final bool line;
  final bool enabled;

  @override
  State<_Panels> createState() => _PanelsState();
}

class _PanelsState extends State<_Panels> {
  final _controller = CResizablePanelsController();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      SizedBox(
        height: widget.axis == .horizontal ? 260 : 460,
        child: CResizablePanels.multi(
          controller: _controller,
          axis: widget.axis,
          enabled: widget.enabled,
          style: widget.line
              ? const .new(divider: .new(background: .separator))
              : null,
          panels: [
            for (final (index, name) in _panels.take(widget.count).indexed)
              CResizablePanel(
                initialSize: index == 0 ? widget.size : null,
                fixed: index == 0 && widget.fixed,
                collapsible: index == 0 && widget.collapsible,
                minSize: index == 0 && widget.fixed ? 0 : widget.min,
                child: CCard(
                  variant: .filled,
                  style: const .new(padding: EdgeInsets.all(8)),
                  child: Center(
                    child: Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      if (widget.collapsible)
        Center(
          child: CButton(
            'Show or hide files',
            size: .sm,
            variant: .soft,
            onPressed: () => _controller.toggle(0),
          ),
        ),
    ],
  );
}
