import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const collectionPages = [
  GalleryPage(
    id: 'command-palette',
    title: 'Command palette',
    summary: 'Find an action by name or keyword.',
    builder: _commands,
  ),
  GalleryPage(
    id: 'color-picker',
    title: 'Color picker',
    summary: 'Choose a color and its opacity.',
    builder: _colors,
  ),
  GalleryPage(
    id: 'chip-input',
    title: 'Chip input',
    summary: 'Enter and remove tags.',
    builder: _chips,
  ),
  GalleryPage(
    id: 'resizable-panels',
    title: 'Resizable panels',
    summary: 'Share space between two panes.',
    builder: _panels,
  ),
  GalleryPage(
    id: 'sortable-list',
    title: 'Sortable list',
    summary: 'Drag items into a new order.',
    builder: _sort,
  ),
  GalleryPage(
    id: 'hover-card',
    title: 'Hover card',
    summary: 'Preview details without leaving the page.',
    builder: _hover,
  ),
  GalleryPage(
    id: 'timeline',
    title: 'Timeline',
    summary: 'Follow events in order.',
    builder: _timeline,
  ),
  GalleryPage(
    id: 'avatar-group',
    title: 'Avatar group',
    summary: 'Show who is involved.',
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
]);
Widget _colors(BuildContext context) => demos([
  Demo(
    title: 'Accent',
    child: Stateful<Color>(
      initial: const Color(0xFF7654DF),
      builder: (value, change) =>
          CColorPicker(value: value, showAlpha: true, onChanged: change),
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
]);
Widget _panels(BuildContext context) => demos([
  const Demo(
    title: 'Drag the divider',
    child: SizedBox(
      height: 220,
      child: CResizablePanels(
        minFirst: 80,
        minSecond: 80,
        initialFraction: .36,
        first: CCard(
          variant: .filled,
          child: Center(child: Text('Files')),
        ),
        second: CCard(
          variant: .filled,
          child: Center(child: Text('Editor')),
        ),
      ),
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
]);
