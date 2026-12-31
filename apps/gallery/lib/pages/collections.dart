import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/pages/panels.dart';
import 'package:camber_gallery/playgrounds/display.dart';
import 'package:camber_gallery/playgrounds/gestures.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:camber_gallery/playgrounds/structure.dart';
import 'package:flutter/widgets.dart';

const collectionPages = [
  GalleryPage(
    id: 'command-palette',
    title: 'Command palette',
    summary: 'Find an action by name or keyword.',
    keywords: 'search shortcut',
    playground: commandPalettePlayground,
    builder: _commands,
  ),
  GalleryPage(
    id: 'color-picker',
    title: 'Color picker',
    summary: 'Choose a color and its opacity.',
    keywords: 'hex',
    playground: colorPickerPlayground,
    builder: _colors,
  ),
  GalleryPage(
    id: 'chip-input',
    title: 'Chip input',
    summary: 'Enter and remove tags.',
    keywords: 'tags',
    playground: chipInputPlayground,
    builder: _chips,
  ),
  GalleryPage(
    id: 'resizable-panels',
    title: 'Resizable panels',
    summary: 'Share space between two or more panels.',
    keywords: 'split view divider',
    maxWidth: 920,
    playground: panelsPlayground,
    builder: panelDemos,
  ),
  GalleryPage(
    id: 'sortable-list',
    title: 'Sortable list',
    summary: 'Drag items into a new order.',
    keywords: 'reorder drag',
    playground: sortablePlayground,
    builder: _sort,
  ),
  GalleryPage(
    id: 'hover-card',
    title: 'Hover card',
    summary: 'Preview details without leaving the page.',
    keywords: 'preview',
    playground: hoverCardPlayground,
    builder: _hover,
  ),
  GalleryPage(
    id: 'timeline',
    title: 'Timeline',
    summary: 'Follow events in order.',
    keywords: 'history events',
    playground: timelinePlayground,
    builder: _timeline,
  ),
  GalleryPage(
    id: 'avatar-group',
    title: 'Avatar group',
    summary: 'Show who is involved.',
    playground: avatarGroupPlayground,
    builder: _avatars,
  ),
];
Widget _commands(BuildContext context) => demos([
  Demo(
    title: 'Workspace',
    note: 'Search for “file” or use the arrow keys and Enter.',
    child: Stateful<String>(
      initial: 'Choose an action',
      builder: (label, change) => CButton(
        label,
        onPressed: () async {
          final result = await CCommandPalette.show<String>(
            context,
            commands: [
              CCommand(
                'Draft created',
                'New document',
                leading: DemoIcon.plus.widget,
                keywords: const ['file'],
              ),
              CCommand(
                'Saved',
                'Save changes',
                leading: DemoIcon.save.widget,
                keywords: const ['file'],
              ),
              CCommand(
                'Link copied',
                'Copy link',
                leading: DemoIcon.copy.widget,
                keywords: const ['share'],
              ),
            ],
          );
          if (context.mounted && result != null) change(result);
        },
      ),
    ),
  ),
  Demo(
    title: 'Groups, shortcuts and search',
    note: 'Type “an” to find people too. They take a moment to arrive.',
    code: '''
CCommandPalette<String>(
  commands: const [
    CCommand('copy', 'Copy link', group: 'Page', shortcut: '⌘L'),
    CCommand('delete', 'Delete page', group: 'Page', color: .danger),
  ],
  onSearch: (query) async => [
    for (final name in await api.people(query))
      CCommand(name, name, group: 'People'),
  ],
  onSelected: run,
)''',
    child: CCard(
      child: CCommandPalette<String>(
        autofocus: false,
        commands: [
          CCommand(
            'copy',
            'Copy link',
            group: 'Page',
            shortcut: '⌘L',
            leading: DemoIcon.copy.widget,
          ),
          CCommand(
            'publish',
            'Publish',
            description: 'Only owners can do this',
            group: 'Page',
            enabled: false,
            leading: DemoIcon.save.widget,
          ),
          CCommand(
            'delete',
            'Delete page',
            group: 'Page',
            color: .danger,
            leading: DemoIcon.trash.widget,
          ),
        ],
        onSearch: _people,
        onSelected: (value) => CToast.show(context, value),
      ),
    ),
  ),
]);

Future<List<CCommand<String>>> _people(String query) async {
  await Future<void>.delayed(const Duration(milliseconds: 600));
  return [
    for (final name in ['Lina Haddad', 'Omar Ali', 'Ana Silva', 'Dan Moss'])
      if (name.toLowerCase().contains(query.toLowerCase()))
        CCommand(
          name,
          name,
          group: 'People',
          leading: CAvatar(name, style: const .new(size: 28)),
        ),
  ];
}

Widget _colors(BuildContext context) => demos([
  Demo(
    title: 'Accent',
    child: Stateful<Color>(
      initial: const Color(0xFF7654DF),
      builder: (value, change) =>
          CColorPicker(value: value, showAlpha: true, onChanged: change),
    ),
  ),
  Demo(
    title: 'Brand color',
    note: 'With presets, a label and a round thumb of 20.',
    code: '''
CColorPicker(
  label: 'Brand color',
  description: 'Used for buttons and links.',
  swatches: const [Color(0xFF2563EB), Color(0xFF16A34A)],
  style: const .new(planeHeight: 120, thumb: .new(size: Size.square(20))),
  value: color,
  onChanged: (next) => setState(() => color = next),
  onChangeEnd: save,
)''',
    child: Stateful<Color>(
      initial: const Color(0xFF2563EB),
      builder: (value, change) => CColorPicker(
        label: 'Brand color',
        description: 'Used for buttons and links.',
        swatches: const [
          Color(0xFF2563EB),
          Color(0xFF16A34A),
          Color(0xFFEA580C),
          Color(0xFFDB2777),
          Color(0xFF111111),
        ],
        style: const .new(planeHeight: 120, thumb: .new(size: Size.square(20))),
        value: value,
        onChanged: change,
      ),
    ),
  ),
]);
Widget _chips(BuildContext context) => demos([
  Demo(
    title: 'Topics',
    note: 'Press Enter or type a comma after each tag.',
    child: Stateful<List<String>>(
      initial: const ['Design', 'Flutter'],
      builder: (value, change) =>
          CChipInput(value: value, placeholder: 'Add topic', onChanged: change),
    ),
  ),
  Demo(
    title: 'Inside the field',
    note: 'Up to five. Leaving the field adds what was typed.',
    code: '''
CChipInput(
  label: 'Skills',
  inline: true,
  clearable: true,
  commitOnBlur: true,
  max: 5,
  value: skills,
  onChanged: (next) => setState(() => skills = next),
)''',
    child: Stateful<List<String>>(
      initial: const ['Dart', 'Testing', 'Animation'],
      builder: (value, change) => CChipInput(
        label: 'Skills',
        description: 'What are you good at?',
        inline: true,
        clearable: true,
        commitOnBlur: true,
        max: 5,
        value: value,
        onChanged: change,
      ),
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: CChipInput(
      label: 'Topics',
      value: ['Design', 'Flutter'],
      onChanged: null,
    ),
  ),
]);
Widget _sort(BuildContext context) => demos([
  Demo(
    title: 'Reading order',
    note: 'Drag the grip or hold a chapter to move it.',
    child: Stateful<List<String>>(
      initial: const ['Introduction', 'Layout', 'Typography', 'Motion'],
      builder: (value, change) => CSortableList<String>(
        items: value,
        itemKey: ValueKey.new,
        shrinkWrap: true,
        itemBuilder: (context, item) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(item, style: CTheme.of(context).text.lg.medium),
          ),
        ),
        rowDecorator: (_, _, row) => CCard(
          style: const .new(
            padding: EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          ),
          child: row,
        ),
        onChanged: change,
      ),
    ),
  ),
  Demo(
    title: 'Handle at the start',
    note: 'Tab to a handle and use the arrow keys, Home and End.',
    code: '''
CSortableList<String>(
  items: tasks,
  itemKey: ValueKey.new,
  itemBuilder: (_, task) => Text(task),
  handleSide: .start,
  spacing: 0,
  style: const .new(highlight: .success, radius: .md),
  onChanged: locked ? null : (next) => setState(() => tasks = next),
)''',
    child: Stateful<bool>(
      initial: false,
      builder: (locked, lock) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          CSwitch(label: 'Locked', value: locked, onChanged: lock),
          Stateful<List<String>>(
            initial: const ['Plan', 'Build', 'Ship'],
            builder: (value, change) => CSortableList<String>(
              items: value,
              itemKey: ValueKey.new,
              itemBuilder: (_, task) => Text(task),
              handleSide: .start,
              spacing: 0,
              shrinkWrap: true,
              style: const .new(highlight: .success, radius: .md),
              onChanged: locked ? null : change,
            ),
          ),
        ],
      ),
    ),
  ),
]);
Widget _hover(BuildContext context) => demos([
  Demo(
    title: 'Hover, focus or long press',
    child: Center(
      child: CHoverCard(
        content: (_) => const Text('Lina Haddad · Product designer'),
        child: const CAvatar('Lina Haddad', color: .accent),
      ),
    ),
  ),
  Demo(
    title: 'Style',
    code: '''
CHoverCard(
  style: const .new(maxWidth: 200, panel: .new(background: .surface)),
  content: (_) => const Text('Last edited yesterday by Omar Ali'),
  child: const Text('Project notes'),
)''',
    child: Center(
      child: CHoverCard(
        style: const .new(maxWidth: 200, panel: .new(background: .surface)),
        content: (_) => const Text('Last edited yesterday by Omar Ali'),
        child: const Text('Project notes'),
      ),
    ),
  ),
]);
Widget _timeline(BuildContext context) => demos([
  const Demo(
    title: 'Delivery',
    child: CTimeline(
      items: [
        CTimelineItem(
          'Delivered',
          description: 'Left at reception',
          trailing: Text('14:25'),
          color: .success,
        ),
        CTimelineItem('Out for delivery', trailing: Text('08:10')),
        CTimelineItem(
          'Order packed',
          trailing: Text('Yesterday'),
          color: .muted,
        ),
      ],
    ),
  ),
  Demo(
    title: 'Markers and line colors',
    note: 'Press an event.',
    code: '''
CTimeline(
  items: [
    CTimelineItem(
      'Payment received',
      marker: const CIconBadge(Icon(checkIcon), color: .success, size: .sm),
      lineColor: .success,
      onPressed: open,
    ),
    const CTimelineItem('Preparing', color: .accent),
  ],
)''',
    child: CTimeline(
      items: [
        CTimelineItem(
          'Payment received',
          description: 'Visa ending in 4242',
          trailing: const Text('Monday'),
          marker: CIconBadge(DemoIcon.check.widget, color: .success, size: .sm),
          lineColor: .success,
          onPressed: () => CToast.show(context, 'Payment received'),
        ),
        CTimelineItem(
          'Preparing',
          description: 'We are packing your order',
          trailing: const Text('Today'),
          marker: CIconBadge(DemoIcon.star.widget, color: .accent, size: .sm),
          onPressed: () => CToast.show(context, 'Preparing'),
        ),
        const CTimelineItem('Delivery', color: .muted),
      ],
    ),
  ),
  const Demo(
    title: 'Horizontal',
    code: '''
const CTimeline(
  axis: Axis.horizontal,
  items: [
    CTimelineItem('Ordered', lineColor: .accent),
    CTimelineItem('Packed'),
    CTimelineItem('Delivered', color: .muted),
  ],
)''',
    child: CTimeline(
      axis: Axis.horizontal,
      items: [
        CTimelineItem('Ordered', description: 'Mon', lineColor: .accent),
        CTimelineItem('Packed', description: 'Today'),
        CTimelineItem('Delivered', description: 'Wed', color: .muted),
      ],
    ),
  ),
  const Demo(
    title: 'Both sides',
    note: 'On a narrow screen, everything goes on one side.',
    child: CTimeline(
      alternate: true,
      items: [
        CTimelineItem('Founded', description: '2019, in a garage'),
        CTimelineItem('First office', description: '2021, for ten people'),
        CTimelineItem('One million users', description: '2024'),
      ],
    ),
  ),
]);
Widget _avatars(BuildContext context) => demos([
  const Demo(
    title: 'Contributors',
    child: CAvatarGroup(
      maxVisible: 3,
      children: [
        CAvatar('Lina Haddad', color: .accent),
        CAvatar('Omar Ali', color: .teal),
        CAvatar('Maya Chen', color: .orange),
        CAvatar('Ali Bell'),
        CAvatar('Sam Gray'),
      ],
    ),
  ),
  Demo(
    title: 'Sizes and shapes',
    note: 'Press the count to see everybody.',
    code: '''
CAvatarGroup(
  size: .lg,
  maxVisible: 3,
  reverse: true,
  semanticLabel: 'Members',
  onOverflowPressed: showMembers,
  children: members,
)''',
    child: DemoRow(
      children: [
        for (final size in CSize.values)
          CAvatarGroup(
            size: size,
            maxVisible: 2,
            reverse: size == .lg,
            semanticLabel: 'Members',
            onOverflowPressed: () => CToast.show(context, '4 members'),
            children: [
              for (final (name, color) in const [
                ('Lina Haddad', CColor.accent),
                ('Omar Ali', CColor.teal),
                ('Maya Chen', CColor.orange),
                ('Ali Bell', CColor.pink),
              ])
                CAvatar(
                  name,
                  color: color,
                  style: size == .sm ? const .new(radius: .md) : null,
                ),
            ],
          ),
      ],
    ),
  ),
]);
