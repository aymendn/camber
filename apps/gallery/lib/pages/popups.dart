import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:flutter/widgets.dart';

const selectPage = GalleryPage(
  id: 'select',
  title: 'Select',
  summary: 'Chooses one of many options.',
  keywords: 'dropdown picker multiple',
  playground: selectPlayground,
  builder: _select,
);

const menuPage = GalleryPage(
  id: 'menu',
  title: 'Menu',
  summary: 'A list of actions, next to the button that opens it.',
  keywords: 'dropdown context submenu',
  playground: menuPlayground,
  builder: _menu,
);

const popoverPage = GalleryPage(
  id: 'popover',
  title: 'Popover',
  summary: 'Any content, next to the button that opens it.',
  keywords: 'popup',
  playground: popoverPlayground,
  builder: _popover,
);

const tooltipPage = GalleryPage(
  id: 'tooltip',
  title: 'Tooltip',
  summary: 'Explains a button on hover, focus or long press.',
  playground: tooltipPlayground,
  builder: _tooltip,
);

const _countries = [
  ('🇩🇿', 'Algeria'),
  ('🇦🇷', 'Argentina'),
  ('🇦🇺', 'Australia'),
  ('🇦🇹', 'Austria'),
  ('🇧🇪', 'Belgium'),
  ('🇧🇷', 'Brazil'),
  ('🇨🇦', 'Canada'),
  ('🇨🇱', 'Chile'),
  ('🇨🇴', 'Colombia'),
  ('🇭🇷', 'Croatia'),
  ('🇨🇿', 'Czechia'),
  ('🇩🇰', 'Denmark'),
  ('🇪🇬', 'Egypt'),
  ('🇫🇮', 'Finland'),
  ('🇫🇷', 'France'),
  ('🇩🇪', 'Germany'),
  ('🇬🇷', 'Greece'),
  ('🇮🇳', 'India'),
  ('🇮🇩', 'Indonesia'),
  ('🇮🇪', 'Ireland'),
  ('🇮🇹', 'Italy'),
  ('🇯🇵', 'Japan'),
  ('🇯🇴', 'Jordan'),
  ('🇰🇪', 'Kenya'),
  ('🇱🇧', 'Lebanon'),
  ('🇲🇾', 'Malaysia'),
  ('🇲🇽', 'Mexico'),
  ('🇲🇦', 'Morocco'),
  ('🇳🇱', 'Netherlands'),
  ('🇳🇿', 'New Zealand'),
  ('🇳🇴', 'Norway'),
  ('🇵🇪', 'Peru'),
  ('🇵🇱', 'Poland'),
  ('🇵🇹', 'Portugal'),
  ('🇶🇦', 'Qatar'),
  ('🇸🇦', 'Saudi Arabia'),
  ('🇸🇬', 'Singapore'),
  ('🇿🇦', 'South Africa'),
  ('🇰🇷', 'South Korea'),
  ('🇪🇸', 'Spain'),
  ('🇸🇪', 'Sweden'),
  ('🇨🇭', 'Switzerland'),
  ('🇹🇳', 'Tunisia'),
  ('🇹🇷', 'Türkiye'),
  ('🇦🇪', 'United Arab Emirates'),
  ('🇬🇧', 'United Kingdom'),
  ('🇺🇸', 'United States'),
  ('🇻🇳', 'Vietnam'),
];

const List<COption<String>> _roles = [
  COption('Viewer', value: 'viewer', description: 'Can look around'),
  COption('Editor', value: 'editor', description: 'Can change content'),
  COption('Admin', value: 'admin', description: 'Can also invite people'),
  COption(
    'Owner',
    value: 'owner',
    description: 'Only one per project',
    enabled: false,
  ),
];

Widget _narrow(Widget child) => Align(
  alignment: AlignmentDirectional.centerStart,
  child: ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: child,
  ),
);

Widget _select(BuildContext context) => demos([
  Demo(
    title: 'Basic',
    note: 'A sheet on phones, a menu on larger screens.',
    code: '''
CSelect(
  label: 'Role',
  placeholder: 'Choose one',
  value: role,
  onChanged: (value) => setState(() => role = value),
  options: const [
    COption('Viewer', value: 'viewer'),
    COption('Editor', value: 'editor'),
  ],
)''',
    child: _narrow(
      Stateful<String?>(
        initial: null,
        builder: (value, onChanged) => CSelect(
          label: 'Role',
          placeholder: 'Choose one',
          value: value,
          onChanged: onChanged,
          options: _roles,
        ),
      ),
    ),
  ),
  Demo(
    title: 'Searchable',
    note: 'For long lists. With a keyboard, Enter picks the first match.',
    child: _narrow(
      Stateful<String?>(
        initial: 'Japan',
        builder: (value, onChanged) => CSelect(
          label: 'Country',
          placeholder: 'Choose one',
          searchable: true,
          value: value,
          onChanged: onChanged,
          options: [
            for (final (flag, name) in _countries)
              COption(name, value: name, leading: Text(flag)),
          ],
        ),
      ),
    ),
  ),
  Demo(
    title: 'Always a menu',
    note: 'For a few short options, even on a phone.',
    child: _narrow(
      Stateful<int>(
        initial: 15,
        builder: (value, onChanged) => CSelect<int>(
          label: 'Remind me',
          presentation: CPresentation.menu,
          leading: DemoIcon.bell.widget,
          value: value,
          onChanged: onChanged,
          options: const [
            COption('5 minutes before', value: 5),
            COption('15 minutes before', value: 15),
            COption('1 hour before', value: 60),
          ],
        ),
      ),
    ),
  ),
  Demo(
    title: 'Error and disabled',
    child: _narrow(
      Column(
        spacing: 16,
        children: [
          Stateful<String?>(
            initial: null,
            builder: (value, onChanged) => CSelect(
              label: 'Role',
              placeholder: 'Choose one',
              error: value == null ? 'Choose a role to continue.' : null,
              value: value,
              onChanged: onChanged,
              options: _roles,
            ),
          ),
          const CSelect(
            label: 'Role',
            value: 'owner',
            onChanged: null,
            options: _roles,
          ),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Async search with retry',
    note: 'The first request fails so you can try Retry.',
    code: '''
CSelect<String>(
  label: 'Country',
  placeholder: 'Search countries',
  value: country,
  options: const [],
  onSearch: (query) => api.searchCountries(query),
  onChanged: (value) => setState(() => country = value),
)''',
    child: _narrow(const _AsyncSelectDemo()),
  ),
]);

class _AsyncSelectDemo extends StatefulWidget {
  const new();

  @override
  State<_AsyncSelectDemo> createState() => _AsyncSelectDemoState();
}

class _AsyncSelectDemoState extends State<_AsyncSelectDemo> {
  String? _country;
  int _attempt = 0;
  bool _failedOnce = false;

  Future<List<COption<String>>> _search(String query) async {
    final attempt = _attempt;
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (attempt == _attempt && !_failedOnce) {
      _failedOnce = true;
      throw StateError('Network unavailable');
    }
    final q = query.toLowerCase();
    return [
      for (final (flag, name) in _countries)
        if (q.isEmpty || name.toLowerCase().contains(q))
          COption(name, value: name, leading: Text(flag)),
    ];
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      CSelect<String>(
        key: ValueKey(_attempt),
        label: 'Country',
        placeholder: 'Search countries',
        value: _country,
        options: const [],
        onSearch: _search,
        onChanged: (value) => setState(() => _country = value),
      ),
      CButton(
        'Reset search',
        variant: .soft,
        onPressed: () => setState(() {
          _attempt++;
          _failedOnce = false;
          _country = null;
        }),
      ),
    ],
  );
}

void _noop() {}

Widget _menu(BuildContext context) => demos([
  Demo(
    title: 'Actions',
    code: '''
CMenu(
  items: [
    CMenuItem('Rename', onPressed: rename),
    const CMenuSeparator(),
    CMenuItem('Delete', color: .danger, onPressed: delete),
  ],
  builder: (context, menu) =>
      CButton('Options', onPressed: menu.toggle),
)''',
    child: DemoRow(
      children: [
        CMenu(
          items: [
            CMenuItem(
              'Rename',
              onPressed: _noop,
              leading: DemoIcon.edit.widget,
            ),
            CMenuItem(
              'Duplicate',
              onPressed: _noop,
              leading: DemoIcon.copy.widget,
            ),
            CSubmenu('Share', const [
              CMenuItem('Copy link', onPressed: _noop),
              CMenuItem('Send by mail', onPressed: _noop),
              CMenuItem('Export as PDF', onPressed: _noop),
            ], leading: DemoIcon.share.widget),
            const CMenuSeparator(),
            CMenuItem(
              'Delete',
              color: .danger,
              onPressed: _noop,
              leading: DemoIcon.trash.widget,
            ),
          ],
          builder: (context, menu) =>
              CButton('Options', onPressed: menu.toggle, variant: .soft),
        ),
        CMenu(
          align: CAlign.end,
          items: const [
            CMenuItem('New file', onPressed: _noop, trailing: Text('⌘N')),
            CMenuItem('New window', onPressed: _noop, trailing: Text('⇧⌘N')),
            CMenuItem('Save', onPressed: null, trailing: Text('⌘S')),
          ],
          builder: (context, menu) => CButton.icon(
            DemoIcon.more.widget,
            label: 'More',
            onPressed: menu.toggle,
            variant: .outline,
          ),
        ),
      ],
    ),
  ),
  Demo(
    title: 'Choices',
    note: 'Stays open, to change several things at once.',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stateful<(String, bool)>(
        initial: ('Date', true),
        builder: (value, onChanged) => CMenu(
          items: [
            CMenuSection('Sort by', [
              for (final sort in ['Date', 'Name', 'Size'])
                CMenuItem(
                  sort,
                  selected: sort == value.$1,
                  closeOnPress: false,
                  onPressed: () => onChanged((sort, value.$2)),
                ),
            ]),
            const CMenuSeparator(),
            CMenuItem(
              'Newest first',
              selected: value.$2,
              closeOnPress: false,
              onPressed: () => onChanged((value.$1, !value.$2)),
            ),
          ],
          builder: (context, menu) => CButton(
            'Sort by ${value.$1.toLowerCase()}',
            onPressed: menu.toggle,
            variant: .soft,
          ),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Context menu',
    note: 'Long press the card. With a mouse, double click it.',
    child: CMenu(
      items: [
        CMenuItem('Copy', onPressed: _noop, leading: DemoIcon.copy.widget),
        CMenuItem(
          'Add to favorites',
          onPressed: _noop,
          leading: DemoIcon.heart.widget,
        ),
      ],
      builder: (context, menu) {
        var position = Offset.zero;
        return GestureDetector(
          onLongPressStart: (details) =>
              menu.open(position: details.localPosition),
          onDoubleTapDown: (details) => position = details.localPosition,
          onDoubleTap: () => menu.open(position: position),
          child: const CCard(
            child: SizedBox(
              height: 120,
              width: double.infinity,
              child: Center(child: Text('A photo, or anything else')),
            ),
          ),
        );
      },
    ),
  ),
  Demo(
    title: 'Right-click or hold',
    note: 'Right-click the card, or hold it on a phone.',
    code: '''
CContextMenu(
  items: [
    CMenuItem('Open', onPressed: open),
    CMenuItem('Delete', color: .danger, onPressed: delete),
  ],
  child: FileCard(file),
)''',
    child: CContextMenu(
      items: [
        CMenuItem('Open', onPressed: _noop, leading: DemoIcon.arrow.widget),
        CMenuItem('Copy', onPressed: _noop, leading: DemoIcon.copy.widget),
        const CMenuSeparator(),
        CMenuItem(
          'Delete',
          color: .danger,
          onPressed: _noop,
          leading: DemoIcon.trash.widget,
        ),
      ],
      child: const CCard(title: 'Report.pdf', description: 'Changed yesterday'),
    ),
  ),
]);

Widget _popover(BuildContext context) => demos([
  Demo(
    title: 'More detail',
    code: '''
CPopover(
  content: (context) => const Text('Only you can see this.'),
  builder: (context, popover) =>
      CButton('Who sees this?', onPressed: popover.toggle),
)''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CPopover(
        align: CAlign.start,
        content: (context) {
          final theme = CTheme.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text('Only you', style: theme.text.base.medium),
              Text(
                'Your team sees it once you publish.',
                style: theme.text.sm.copyWith(color: theme.colors.muted),
              ),
            ],
          );
        },
        builder: (context, popover) => CButton(
          'Who sees this?',
          onPressed: popover.toggle,
          variant: .soft,
        ),
      ),
    ),
  ),
  Demo(
    title: 'A small form',
    note: 'Moves out of the way of the keyboard.',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CPopover(
        align: CAlign.start,
        style: const CPopoverStyle(panel: .new(padding: EdgeInsets.all(16))),
        content: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const CTextField(
              variant: .inset,
              label: 'Project name',
              placeholder: 'Untitled',
              autofocus: true,
            ),
            CButton('Save', onPressed: CPopupController.of(context).close),
          ],
        ),
        builder: (context, popover) => CButton(
          'Rename',
          leading: DemoIcon.edit.widget,
          onPressed: popover.toggle,
        ),
      ),
    ),
  ),
  Demo(
    title: 'Sides',
    note: 'It flips when there is no room, and follows the page as it scrolls.',
    child: DemoRow(
      children: [
        for (final side in CSide.values)
          CPopover(
            side: side,
            content: (context) => const Text('Hello'),
            builder: (context, popover) => CButton(
              titleOf(side),
              onPressed: popover.toggle,
              variant: .outline,
            ),
          ),
      ],
    ),
  ),
]);

Widget _tooltip(BuildContext context) => demos([
  Demo(
    title: 'On icon buttons',
    note:
        'Rest the mouse on one, then move to the next. On a phone, press and '
        'hold.',
    code: '''
CTooltip(
  'Share',
  excludeFromSemantics: true, // The button says the same.
  child: CButton.icon(shareIcon, label: 'Share', onPressed: share),
)''',
    child: DemoRow(
      children: [
        for (final (icon, message) in [
          (DemoIcon.edit, 'Edit'),
          (DemoIcon.copy, 'Duplicate'),
          (DemoIcon.share, 'Share with your team'),
          (DemoIcon.trash, 'Move to trash'),
        ])
          CTooltip(
            message,
            excludeFromSemantics: true,
            child: CButton.icon(icon.widget, label: message, onPressed: _noop),
          ),
      ],
    ),
  ),
  const Demo(
    title: 'Longer text',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CTooltip(
        'Files are kept for 30 days after you delete them, and then '
        'removed for good.',
        side: CSide.bottom,
        child: CButton('Retention', onPressed: _noop, variant: .outline),
      ),
    ),
  ),
]);
