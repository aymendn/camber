import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const selectPage = GalleryPage(
  id: 'select',
  title: 'Select',
  summary: 'Chooses one of many options.',
  builder: _select,
);

const menuPage = GalleryPage(
  id: 'menu',
  title: 'Menu',
  summary: 'A list of actions, next to the button that opens it.',
  builder: _menu,
);

const popoverPage = GalleryPage(
  id: 'popover',
  title: 'Popover',
  summary: 'Any content, next to the button that opens it.',
  builder: _popover,
);

const tooltipPage = GalleryPage(
  id: 'tooltip',
  title: 'Tooltip',
  summary: 'Explains a button on hover, focus or long press.',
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

const List<CSelectOption<String>> _roles = [
  CSelectOption(
    value: 'viewer',
    label: 'Viewer',
    description: 'Can look around',
  ),
  CSelectOption(
    value: 'editor',
    label: 'Editor',
    description: 'Can change content',
  ),
  CSelectOption(
    value: 'admin',
    label: 'Admin',
    description: 'Can also invite people',
  ),
  CSelectOption(
    value: 'owner',
    label: 'Owner',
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
CSelect<String>(
  label: 'Role',
  placeholder: 'Choose one',
  value: role,
  onChanged: (value) => setState(() => role = value),
  options: const [
    CSelectOption(value: 'viewer', label: 'Viewer'),
    CSelectOption(value: 'editor', label: 'Editor'),
  ],
)''',
    child: _narrow(
      Stateful<String?>(
        initial: null,
        builder: (value, onChanged) => CSelect<String>(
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
        builder: (value, onChanged) => CSelect<String>(
          label: 'Country',
          placeholder: 'Choose one',
          searchable: true,
          value: value,
          onChanged: onChanged,
          options: [
            for (final (flag, name) in _countries)
              CSelectOption(value: name, label: name, leading: Text(flag)),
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
          presentation: CSelectPresentation.menu,
          leading: DemoIcon.bell.widget,
          value: value,
          onChanged: onChanged,
          options: const [
            CSelectOption(value: 5, label: '5 minutes before'),
            CSelectOption(value: 15, label: '15 minutes before'),
            CSelectOption(value: 60, label: '1 hour before'),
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
            builder: (value, onChanged) => CSelect<String>(
              label: 'Role',
              placeholder: 'Choose one',
              error: value == null ? 'Choose a role to continue.' : null,
              value: value,
              onChanged: onChanged,
              options: _roles,
            ),
          ),
          const CSelect<String>(
            label: 'Role',
            value: 'owner',
            onChanged: null,
            options: _roles,
          ),
        ],
      ),
    ),
  ),
]);

void _noop() {}

Widget _menu(BuildContext context) => demos([
  Demo(
    title: 'Actions',
    code: '''
CMenu(
  items: [
    CMenuItem(onPressed: rename, child: const Text('Rename')),
    const CMenuSeparator(),
    CMenuItem(danger: true, onPressed: delete, child: const Text('Delete')),
  ],
  builder: (context, menu) =>
      CButton(onPressed: menu.toggle, child: const Text('Options')),
)''',
    child: DemoRow(
      children: [
        CMenu(
          items: [
            CMenuItem(
              onPressed: _noop,
              leading: DemoIcon.edit.widget,
              child: const Text('Rename'),
            ),
            CMenuItem(
              onPressed: _noop,
              leading: DemoIcon.copy.widget,
              child: const Text('Duplicate'),
            ),
            CSubmenu(
              leading: DemoIcon.share.widget,
              items: const [
                CMenuItem(onPressed: _noop, child: Text('Copy link')),
                CMenuItem(onPressed: _noop, child: Text('Send by mail')),
                CMenuItem(onPressed: _noop, child: Text('Export as PDF')),
              ],
              child: const Text('Share'),
            ),
            const CMenuSeparator(),
            CMenuItem(
              danger: true,
              onPressed: _noop,
              leading: DemoIcon.trash.widget,
              child: const Text('Delete'),
            ),
          ],
          builder: (context, menu) => CButton(
            variant: CButtonVariant.tertiary,
            onPressed: menu.toggle,
            child: const Text('Options'),
          ),
        ),
        CMenu(
          align: CPopupAlign.end,
          items: const [
            CMenuItem(
              onPressed: _noop,
              trailing: Text('⌘N'),
              child: Text('New file'),
            ),
            CMenuItem(
              onPressed: _noop,
              trailing: Text('⇧⌘N'),
              child: Text('New window'),
            ),
            CMenuItem(
              onPressed: null,
              trailing: Text('⌘S'),
              child: Text('Save'),
            ),
          ],
          builder: (context, menu) => CButton.icon(
            variant: CButtonVariant.outline,
            semanticLabel: 'More',
            icon: DemoIcon.more.widget,
            onPressed: menu.toggle,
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
            CMenuSection(
              title: const Text('Sort by'),
              children: [
                for (final sort in ['Date', 'Name', 'Size'])
                  CMenuItem(
                    selected: sort == value.$1,
                    closeOnPress: false,
                    onPressed: () => onChanged((sort, value.$2)),
                    child: Text(sort),
                  ),
              ],
            ),
            const CMenuSeparator(),
            CMenuItem(
              selected: value.$2,
              closeOnPress: false,
              onPressed: () => onChanged((value.$1, !value.$2)),
              child: const Text('Newest first'),
            ),
          ],
          builder: (context, menu) => CButton(
            variant: CButtonVariant.tertiary,
            onPressed: menu.toggle,
            child: Text('Sort by ${value.$1.toLowerCase()}'),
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
        CMenuItem(
          onPressed: _noop,
          leading: DemoIcon.copy.widget,
          child: const Text('Copy'),
        ),
        CMenuItem(
          onPressed: _noop,
          leading: DemoIcon.heart.widget,
          child: const Text('Add to favorites'),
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
]);

Widget _popover(BuildContext context) => demos([
  Demo(
    title: 'More detail',
    code: '''
CPopover(
  content: (context) => const Text('Only you can see this.'),
  builder: (context, popover) =>
      CButton(onPressed: popover.toggle, child: const Text('Who sees this?')),
)''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CPopover(
        align: CPopupAlign.start,
        content: (context) {
          final theme = CTheme.of(context);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text('Only you', style: theme.typography.base.medium),
              Text(
                'Your team sees it once you publish.',
                style: theme.typography.sm.copyWith(color: theme.colors.muted),
              ),
            ],
          );
        },
        builder: (context, popover) => CButton(
          variant: CButtonVariant.tertiary,
          onPressed: popover.toggle,
          child: const Text('Who sees this?'),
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
        align: CPopupAlign.start,
        style: const CPopoverStyle(padding: EdgeInsets.all(16)),
        content: (context) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            const CTextField(
              variant: CTextFieldVariant.secondary,
              label: 'Project name',
              placeholder: 'Untitled',
              autofocus: true,
            ),
            CButton(
              onPressed: CPopupController.of(context).close,
              child: const Text('Save'),
            ),
          ],
        ),
        builder: (context, popover) => CButton(
          leading: DemoIcon.edit.widget,
          onPressed: popover.toggle,
          child: const Text('Rename'),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Sides',
    note: 'It flips when there is no room, and follows the page as it scrolls.',
    child: DemoRow(
      children: [
        for (final side in CPopupSide.values)
          CPopover(
            side: side,
            content: (context) => const Text('Hello'),
            builder: (context, popover) => CButton(
              variant: CButtonVariant.outline,
              onPressed: popover.toggle,
              child: Text(titleOf(side)),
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
  message: 'Share',
  excludeFromSemantics: true, // The button says the same.
  child: CButton.icon(
    semanticLabel: 'Share',
    icon: const Icon(...),
    onPressed: share,
  ),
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
            message: message,
            excludeFromSemantics: true,
            child: CButton.icon(
              variant: CButtonVariant.ghost,
              semanticLabel: message,
              icon: icon.widget,
              onPressed: _noop,
            ),
          ),
      ],
    ),
  ),
  const Demo(
    title: 'Longer text',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CTooltip(
        side: CPopupSide.bottom,
        message:
            'Files are kept for 30 days after you delete them, and then '
            'removed for good.',
        child: CButton(
          variant: CButtonVariant.outline,
          onPressed: _noop,
          child: Text('Retention'),
        ),
      ),
    ),
  ),
]);
