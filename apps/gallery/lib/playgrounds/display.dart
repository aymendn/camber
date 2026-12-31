import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:camber_gallery/scenes.dart';
import 'package:flutter/widgets.dart';

void _noop() {}

Playground accordionPlayground(BuildContext context) {
  final variant = playgroundEnum<CAccordionVariant>(
    'Variant',
    CAccordionVariant.values,
    .plain,
    param: 'variant',
  );
  const multiple = PlaygroundToggle(
    'Several at once',
    false,
    param: 'multiple',
  );
  const collapsible = PlaygroundToggle(
    'All can be closed',
    true,
    param: 'collapsible',
  );
  const icons = PlaygroundToggle('Icons', false);
  return Playground(
    maxWidth: 560,
    controls: [variant, multiple, collapsible, icons],
    builder: (context, v) => CAccordion(
      variant: v(variant),
      multiple: v(multiple),
      collapsible: v(collapsible),
      initiallyOpen: const {0},
      items: [
        for (final (title, text, icon) in const [
          ('When does it arrive?', 'Within two working days.', DemoIcon.car),
          ('Can I return it?', 'Yes, for free within 30 days.', DemoIcon.back),
          ('Is it covered?', 'For two years.', DemoIcon.shield),
        ])
          CAccordionItem(
            title,
            leading: v(icons) ? icon.widget : null,
            child: Text(text),
          ),
      ],
    ),
    code: (v) => v.write(
      'CAccordion',
      [
        'initiallyOpen: const {0}',
        writeItems([
          writeCall('CAccordionItem', [
            "'Can I return it?'",
            if (v(icons)) 'leading: const Icon(returnIcon)',
            "child: const Text('Yes, for free within 30 days.')",
          ]),
        ]),
      ],
      of: [variant, multiple, collapsible],
    ),
  );
}

Playground cardPlayground(BuildContext context) {
  final variant = playgroundEnum<CCardVariant>(
    'Variant',
    CCardVariant.values,
    .elevated,
    param: 'variant',
  );
  const padding = PlaygroundSlider('Padding', 20, max: 40, divisions: 20);
  const media = PlaygroundToggle('Picture', false);
  final trailing = PlaygroundToggle.on(
    'Trailing',
    "trailing: const CChip('Pro')",
  );
  final actions = PlaygroundToggle.on(
    'Actions',
    "actions: [CButton('Upgrade', onPressed: upgrade)]",
    initial: true,
  );
  const selected = PlaygroundToggle('Selected', false);
  const pressable = PlaygroundToggle('Pressable', false);
  const enabled = enabledControl;
  return Playground(
    controls: [
      variant,
      padding,
      media,
      trailing,
      actions,
      pressable,
      selected,
      enabled,
    ],
    builder: (context, v) => CCard(
      title: 'Workspace',
      description: 'Three people, 12 projects',
      variant: v(variant),
      style: .new(padding: EdgeInsets.all(v(padding))),
      media: v(media)
          ? const CImage(
              SceneImage(.sunset),
              aspectRatio: 21 / 9,
              radius: .none,
            )
          : null,
      clip: v(media),
      trailing: v(trailing) ? const CChip('Pro', color: .accent) : null,
      actions: [
        if (v(actions)) const CButton('Upgrade', size: .sm, onPressed: _noop),
      ],
      selected: v(selected) ? true : null,
      onPressed: v(pressable) ? _noop : null,
      enabled: v(enabled),
    ),
    code: (v) => v.write('CCard', [
      "title: 'Workspace'",
      "description: 'Three people, 12 projects'",
      if (v(media)) 'media: photo',
      if (v(media)) 'clip: true',
      if (v(padding) != 16)
        writeStyle([
          'padding: EdgeInsets.all(${playgroundNumber(v(padding))})',
        ]),
      if (v(pressable)) 'onPressed: open',
      if (v(selected)) 'selected: true',
    ]),
  );
}

Playground alertPlayground(BuildContext context) {
  final variant = playgroundEnum<CAlertVariant>(
    'Variant',
    CAlertVariant.values,
    .surface,
    param: 'variant',
  );
  const color = PlaygroundColor(initial: .warning);
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Free some space to keep syncing.'",
    initial: true,
  );
  const icon = PlaygroundToggle('Icon', true, param: 'showIcon');
  final trailing = PlaygroundToggle.on(
    'Trailing',
    "trailing: CButton('Fix', onPressed: fix)",
  );
  final actions = PlaygroundToggle.on(
    'Actions',
    "actions: [CButton('Buy more', onPressed: buy)]",
  );
  const dismissible = PlaygroundToggle('Can be dismissed', false);
  const visible = PlaygroundState('visible', true);
  return Playground(
    controls: [
      variant,
      color,
      description,
      icon,
      trailing,
      actions,
      dismissible,
      visible,
    ],
    builder: (context, v) => v(visible)
        ? CAlert(
            'Storage almost full',
            description: v(description)
                ? 'Free some space to keep syncing.'
                : null,
            variant: v(variant),
            color: v(color),
            showIcon: v(icon),
            trailing: v(trailing)
                ? CButton('Fix', size: .sm, color: v(color), onPressed: _noop)
                : null,
            actions: [
              if (v(actions))
                CButton(
                  'Buy more',
                  size: .sm,
                  variant: .soft,
                  color: v(color),
                  onPressed: _noop,
                ),
            ],
            onDismissed: v(dismissible) ? () => v.set(visible, false) : null,
          )
        : CButton(
            'Show it again',
            variant: .soft,
            onPressed: () => v.set(visible, true),
          ),
    code: (v) => v.write('CAlert', [
      "'Storage almost full'",
      if (v(dismissible)) 'onDismissed: hide',
    ]),
  );
}

Playground chipPlayground(BuildContext context) {
  const chosen = PlaygroundState('chosen', true);
  final variant = variantControl(.soft);
  const color = PlaygroundColor();
  final size = sizeControl();
  final leading = PlaygroundToggle.on('Icon', 'leading: const Icon(tagIcon)');
  const selectable = PlaygroundToggle('Selectable', false);
  const removable = PlaygroundToggle('Removable', false);
  const enabled = enabledControl;
  return Playground(
    controls: [
      chosen,
      variant,
      color,
      size,
      leading,
      selectable,
      removable,
      enabled,
    ],
    builder: (context, v) => CChip(
      'Design',
      variant: v(variant),
      color: v(color),
      size: v(size),
      leading: v(leading) ? DemoIcon.palette.widget : null,
      selected: v(selectable) ? v(chosen) : null,
      onPressed: v(selectable) ? () => v.set(chosen, !v(chosen)) : null,
      onRemoved: v(removable) ? () => CToast.show(context, 'Removed') : null,
      enabled: v(enabled),
    ),
    code: (v) => v.write('CChip', [
      "'Design'",
      if (v(selectable)) ...[
        'selected: design',
        'onPressed: () => setState(() => design = !design)',
      ],
      if (v(removable)) 'onRemoved: remove',
    ]),
  );
}

Playground badgePlayground(BuildContext context) {
  const kind = PlaygroundChoice('Kind', 'Count', {
    'Dot': 'Dot',
    'Count': 'Count',
    'Label': 'Label',
  });
  const count = PlaygroundSlider('Count', 7, max: 120);
  const max = PlaygroundChoice('Highest count', 99, {
    '9': 9,
    '99': 99,
    '999': 999,
  });
  const color = PlaygroundColor();
  const zero = PlaygroundToggle('Show zero', false);
  const visible = PlaygroundToggle('Visible', true, param: 'visible');
  const child = PlaygroundToggle('On a button', true);
  return Playground(
    controls: const [kind, count, max, color, zero, visible, child],
    builder: (context, v) => CBadge(
      count: v(kind) == 'Count' ? v(count).round() : null,
      maxCount: v(max),
      label: v(kind) == 'Label' ? 'New' : null,
      color: v(color),
      showZero: v(zero),
      visible: v(visible),
      semanticLabel: 'Unread',
      child: v(child)
          ? CButton.icon(
              DemoIcon.mail.widget,
              label: 'Inbox',
              variant: .soft,
              onPressed: _noop,
            )
          : null,
    ),
    code: (v) => v.write('CBadge', [
      if (v(kind) == 'Count') ...[
        'count: ${v(count).round()}',
        if (v(max) != 99) 'maxCount: ${v(max)}',
        if (v(zero)) 'showZero: true',
      ],
      if (v(kind) == 'Label') "label: 'New'",
      if (v(child)) 'child: inboxButton',
    ]),
  );
}

Playground iconBadgePlayground(BuildContext context) {
  final variant = variantControl(.soft);
  const color = PlaygroundColor(initial: .accent);
  final size = sizeControl();
  const radius = PlaygroundChoice<CRadius?>('Corners', null, {
    'Default': null,
    'Small': CRadius.sm,
    'Round': CRadius.full,
  });
  return Playground(
    controls: [variant, color, size, radius],
    builder: (context, v) => CIconBadge(
      DemoIcon.bell.widget,
      variant: v(variant),
      color: v(color),
      size: v(size),
      style: .new(radius: v(radius)),
    ),
    code: (v) => v.write('CIconBadge', [
      'const Icon(bellIcon)',
      if (v(radius) case final radius?)
        writeStyle(['radius: ${radius == CRadius.full ? '.full' : '.sm'}']),
    ]),
  );
}

Playground avatarPlayground(BuildContext context) {
  const kind = PlaygroundChoice('Content', 'Initials', {
    'Initials': 'Initials',
    'Picture': 'Picture',
    'Icon': 'Icon',
  });
  final size = sizeControl();
  const color = PlaygroundColor(initial: .accent);
  const square = PlaygroundToggle('Square', false);
  const pressable = PlaygroundToggle('Pressable', false);
  return Playground(
    controls: [kind, size, color, square, pressable],
    builder: (context, v) => CAvatar(
      'Lina Haddad',
      image: v(kind) == 'Picture' ? const SceneImage(.ocean) : null,
      fallback: v(kind) == 'Icon' ? DemoIcon.leaf.widget : null,
      size: v(size),
      color: v(color),
      style: v(square) ? const .new(radius: .md) : null,
      onPressed: v(pressable) ? _noop : null,
    ),
    code: (v) => v.write('CAvatar', [
      "'Lina Haddad'",
      if (v(kind) == 'Picture') 'image: photo',
      if (v(kind) == 'Icon') 'fallback: const Icon(personIcon)',
      if (v(square)) 'style: const .new(radius: .md)',
      if (v(pressable)) 'onPressed: openProfile',
    ]),
  );
}

Playground avatarGroupPlayground(BuildContext context) {
  const people = PlaygroundSlider('People', 6, min: 1, max: 8);
  const visible = PlaygroundSlider(
    'Visible',
    4,
    min: 1,
    max: 8,
    param: 'maxVisible',
  );
  const overlap = PlaygroundSlider(
    'Overlap',
    10,
    max: 24,
    param: 'overlap',
    omit: null,
  );
  final size = sizeControl();
  const reverse = PlaygroundToggle('Last on top', false, param: 'reverse');
  const names = [
    ('Lina Haddad', CColor.accent),
    ('Omar Ali', CColor.teal),
    ('Maya Chen', CColor.orange),
    ('Ali Bell', CColor.pink),
    ('Sam Gray', CColor.neutral),
    ('Ana Silva', CColor.violet),
    ('Noah Weber', CColor.green),
    ('Iris Soto', CColor.red),
  ];
  return Playground(
    controls: [people, visible, overlap, size, reverse],
    builder: (context, v) => CAvatarGroup(
      size: v(size),
      maxVisible: v(visible).round(),
      overlap: v(overlap),
      reverse: v(reverse),
      semanticLabel: 'Members',
      children: [
        for (final (name, color) in names.take(v(people).round()))
          CAvatar(name, color: color),
      ],
    ),
    code: (v) => v.write(
      'CAvatarGroup',
      ["semanticLabel: 'Members'", 'children: members'],
      of: [visible, overlap, size, reverse],
    ),
  );
}

Playground imagePlayground(BuildContext context) {
  const scene = PlaygroundChoice<Scene?>('Picture', .sunset, {
    'Sunset': .sunset,
    'Ocean': .ocean,
    'Missing': null,
  });
  const ratio = PlaygroundChoice<double>('Shape', 16 / 9, {
    '16:9': 16 / 9,
    '4:3': 4 / 3,
    '1:1': 1,
  });
  const radius = PlaygroundChoice<CRadius>('Corners', CRadius.lg, {
    'None': .none,
    'Medium': .md,
    'Large': .lg,
    'Full': .full,
  });
  const fit = PlaygroundChoice<BoxFit>('Fit', .cover, {
    'Cover': .cover,
    'Contain': .contain,
    'Fill': .fill,
  }, param: 'fit');
  const viewer = PlaygroundToggle('Opens a viewer', false);
  final ratios = {16 / 9: '16 / 9', 4 / 3: '4 / 3', 1.0: '1'};
  final corners = {
    CRadius.none: 'none',
    CRadius.md: 'md',
    CRadius.lg: 'lg',
    CRadius.full: 'full',
  };
  return Playground(
    maxWidth: 360,
    controls: const [scene, ratio, radius, fit, viewer],
    builder: (context, v) {
      final image = v(scene) == null ? null : SceneImage(v(scene)!);
      return CImage(
        image,
        aspectRatio: v(ratio),
        radius: v(radius),
        fit: v(fit),
        semanticLabel: 'A landscape',
        onPressed: v(viewer) && image != null
            ? () => CImageViewer.show(context, images: [image])
            : null,
      );
    },
    code: (v) => v.write('CImage', [
      if (v(scene) == null) 'null' else 'photo',
      'aspectRatio: ${ratios[v(ratio)]}',
      'radius: .${corners[v(radius)]}',
      if (v(viewer))
        'onPressed: () => CImageViewer.show(context, images: [photo])',
    ]),
  );
}

Playground listPlayground(BuildContext context) {
  const chosen = PlaygroundState('chosen', 0);
  final header = PlaygroundToggle.on(
    'Header',
    "header: 'Account'",
    initial: true,
  );
  final footer = PlaygroundToggle.on('Footer', "footer: 'Synced just now'");
  const leading = PlaygroundToggle('Icons', true);
  const description = PlaygroundToggle('Descriptions', false);
  const chevron = PlaygroundToggle('Chevrons', true);
  const selectable = PlaygroundToggle('Selectable', false);
  const enabled = PlaygroundToggle('Enabled', true);
  return Playground(
    controls: [
      chosen,
      header,
      footer,
      leading,
      description,
      chevron,
      selectable,
      enabled,
    ],
    builder: (context, v) => CList(
      header: v(header) ? 'Account' : null,
      footer: v(footer) ? 'Synced just now' : null,
      children: [
        for (final (index, (title, text, icon)) in const [
          ('Profile', 'Name and picture', DemoIcon.edit),
          ('Notifications', 'Messages and mentions', DemoIcon.bell),
          ('Security', 'Password and devices', DemoIcon.shield),
        ].indexed)
          CListItem(
            title,
            leading: v(leading) ? icon.widget : null,
            description: v(description) ? text : null,
            chevron: v(chevron),
            selected: v(selectable) && v(chosen) == index,
            enabled: v(enabled),
            onPressed: () => v.set(chosen, index),
          ),
      ],
    ),
    code: (v) => writeCall('CList', [
      ...v.arguments([header, footer]),
      writeItems([
        writeCall('CListItem', [
          "'Profile'",
          if (v(leading)) 'leading: const Icon(personIcon)',
          if (v(description)) "description: 'Name and picture'",
          if (!v(chevron)) 'chevron: false',
          if (v(selectable)) 'selected: page == 0',
          if (!v(enabled)) 'enabled: false',
          'onPressed: openProfile',
        ]),
      ], name: 'children'),
    ]),
  );
}

typedef _Row = ({String name, String team, int tasks});

const List<_Row> _rows = [
  (name: 'Lina Haddad', team: 'Design', tasks: 12),
  (name: 'Omar Ali', team: 'Engineering', tasks: 7),
  (name: 'Maya Chen', team: 'Support', tasks: 23),
  (name: 'Ana Silva', team: 'Design', tasks: 4),
];

Playground tablePlayground(BuildContext context) {
  const chosen = PlaygroundState<Set<_Row>>('chosen', {});
  const sortable = PlaygroundToggle('Sortable', true);
  const selectable = PlaygroundToggle('Selectable', false);
  const pressable = PlaygroundToggle('Rows open', false);
  const loading = PlaygroundToggle('Loading', false, param: 'loading');
  const empty = PlaygroundToggle('No rows', false);
  return Playground(
    maxWidth: 720,
    controls: const [chosen, sortable, selectable, pressable, loading, empty],
    builder: (context, v) => CTable<_Row>(
      rows: v(empty) || v(loading) ? const [] : _rows,
      loading: v(loading),
      empty: const CEmpty('Nobody yet'),
      selected: v(selectable) ? v(chosen) : null,
      onSelected: v(selectable) ? (next) => v.set(chosen, next) : null,
      onRowPressed: v(pressable)
          ? (row) => CToast.show(context, row.name)
          : null,
      columns: [
        CColumn(
          'Name',
          flex: 2,
          minWidth: 130,
          sortBy: v(sortable) ? (row) => row.name : null,
          cell: (row) => Text(row.name),
        ),
        CColumn(
          'Team',
          minWidth: 110,
          sortBy: v(sortable) ? (row) => row.team : null,
          cell: (row) => Text(row.team),
        ),
        CColumn(
          'Tasks',
          align: .end,
          sortBy: v(sortable) ? (row) => row.tasks : null,
          cell: (row) => Text('${row.tasks}'),
        ),
      ],
    ),
    code: (v) => v.write('CTable<Order>', [
      if (v(empty) || v(loading)) 'rows: const []' else 'rows: orders',
      if (v(selectable)) ...[
        'selected: selected',
        'onSelected: (rows) => setState(() => selected = rows)',
      ],
      if (v(pressable)) 'onRowPressed: open',
      writeItems([
        writeCall('CColumn', [
          "'Total'",
          'align: .end',
          if (v(sortable)) 'sortBy: (order) => order.total',
          'cell: (order) => Text(order.price)',
        ]),
      ], name: 'columns'),
    ]),
  );
}

Playground treePlayground(BuildContext context) {
  const file = PlaygroundState<String?>('file', 'main');
  const icons = PlaygroundToggle('Icons', true);
  const counts = PlaygroundToggle('Counts', false);
  const lazy = PlaygroundToggle('Loads when opened', false);
  const selectable = PlaygroundToggle('Selectable', true);
  return Playground(
    controls: const [file, icons, counts, selectable, lazy],
    builder: (context, v) {
      Widget? icon(DemoIcon icon) => v(icons) ? icon.widget : null;
      return CTree<String>(
        // What was loaded belongs to the old rows.
        key: ValueKey(v(lazy)),
        value: v(selectable) ? v(file) : null,
        onChanged: v(selectable) ? (next) => v.set(file, next) : null,
        initiallyOpen: v(lazy) ? const {} : const {'lib'},
        onExpand: v(lazy)
            ? (folder) async {
                await Future<void>.delayed(const Duration(milliseconds: 700));
                return [CTreeNode('late.dart', value: '$folder/late')];
              }
            : null,
        nodes: [
          CTreeNode(
            'lib',
            value: 'lib',
            leading: icon(DemoIcon.save),
            trailing: v(counts) ? const Text('2') : null,
            lazy: v(lazy),
            children: v(lazy)
                ? const []
                : [
                    CTreeNode(
                      'main.dart',
                      value: 'main',
                      leading: icon(DemoIcon.bolt),
                    ),
                    CTreeNode(
                      'theme.dart',
                      value: 'theme',
                      leading: icon(DemoIcon.palette),
                    ),
                  ],
          ),
          CTreeNode('readme.md', value: 'readme', leading: icon(DemoIcon.edit)),
        ],
      );
    },
    code: (v) => writeCall('CTree<String>', [
      if (v(selectable)) ...['value: file', saves('file')],
      if (v(lazy)) 'onExpand: (folder) => api.files(folder)',
      writeItems([
        writeCall('CTreeNode', [
          "'lib'",
          "value: 'lib'",
          if (v(icons)) 'leading: const Icon(folderIcon)',
          if (v(counts)) "trailing: const Text('2')",
          if (v(lazy))
            'lazy: true'
          else
            "children: const [\n  CTreeNode('main.dart', value: 'main'),\n]",
        ]),
      ], name: 'nodes'),
    ]),
  );
}

Playground carouselPlayground(BuildContext context) {
  const fraction = PlaygroundSlider(
    'Part of the width',
    1,
    min: .4,
    max: 1,
    divisions: 12,
    param: 'fraction',
  );
  const height = PlaygroundSlider(
    'Height',
    200,
    min: 120,
    max: 280,
    divisions: 16,
    param: 'height',
    omit: null,
  );
  final arrows = playgroundEnum<CCarouselArrows>(
    'Arrows',
    CCarouselArrows.values,
    .hover,
    param: 'arrows',
  );
  const dots = PlaygroundToggle('Dots', true, param: 'dots');
  const loop = PlaygroundToggle('Loop', false, param: 'loop');
  final autoplay = PlaygroundToggle.on(
    'Moves by itself',
    'autoplay: const Duration(seconds: 3)',
  );
  return Playground(
    maxWidth: 640,
    controls: [fraction, height, arrows, dots, loop, autoplay],
    builder: (context, v) => CCarousel(
      // These are read once, when it is built.
      key: ValueKey((v(fraction), v(loop))),
      semanticLabel: 'Places',
      fraction: v(fraction),
      height: v(height),
      arrows: v(arrows),
      dots: v(dots),
      loop: v(loop),
      autoplay: v(autoplay) ? const Duration(seconds: 3) : null,
      children: [
        for (final scene in Scene.values)
          CImage(SceneImage(scene), radius: .lg, semanticLabel: titleOf(scene)),
      ],
    ),
    code: (v) => v.write('CCarousel', ['children: slides']),
  );
}

Playground timelinePlayground(BuildContext context) {
  final axis = axisControl(.vertical);
  const alternate = PlaygroundToggle('Both sides', false, param: 'alternate');
  const spacing = PlaygroundSlider(
    'Spacing',
    24,
    max: 48,
    divisions: 12,
    param: 'spacing',
    omit: null,
  );
  const markers = PlaygroundToggle('Icons', false);
  const description = PlaygroundToggle('Descriptions', true);
  const pressable = PlaygroundToggle('Pressable', false);
  return Playground(
    maxWidth: 560,
    controls: [axis, spacing, alternate, markers, description, pressable],
    builder: (context, v) => CTimeline(
      axis: v(axis),
      alternate: v(alternate),
      spacing: v(spacing),
      items: [
        for (final (title, text, icon, color) in const [
          ('Ordered', 'Monday', DemoIcon.check, CColor.success),
          ('Packed', 'Today', DemoIcon.star, CColor.accent),
          ('Delivered', 'Wednesday', DemoIcon.car, CColor.muted),
        ])
          CTimelineItem(
            title,
            description: v(description) ? text : null,
            color: color,
            marker: v(markers)
                ? CIconBadge(icon.widget, size: .sm, color: color)
                : null,
            onPressed: v(pressable) ? () => CToast.show(context, title) : null,
          ),
      ],
    ),
    code: (v) => v.write(
      'CTimeline',
      [
        writeItems([
          writeCall('CTimelineItem', [
            "'Ordered'",
            if (v(description)) "description: 'Monday'",
            'color: .success',
            if (v(markers)) 'marker: const CIconBadge(Icon(checkIcon))',
            if (v(pressable)) 'onPressed: open',
          ]),
        ]),
      ],
      of: [axis, alternate, spacing],
    ),
  );
}

Playground emptyPlayground(BuildContext context) {
  final size = sizeControl();
  const color = PlaygroundColor();
  final icon = PlaygroundToggle.on(
    'Icon',
    'icon: const Icon(boxIcon)',
    initial: true,
  );
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'They show up here.'",
    initial: true,
  );
  final actions = PlaygroundToggle.on(
    'Actions',
    "actions: [CButton('Share your shop', onPressed: share)]",
    initial: true,
  );
  return Playground(
    controls: [size, color, icon, description, actions],
    builder: (context, v) => CEmpty(
      'No orders yet',
      size: v(size),
      color: v(color),
      icon: v(icon) ? DemoIcon.mail.widget : null,
      description: v(description) ? 'They show up here.' : null,
      actions: [
        if (v(actions)) const CButton('Share your shop', onPressed: _noop),
      ],
    ),
    code: (v) => v.write('CEmpty', ["'No orders yet'"]),
  );
}

Playground separatorPlayground(BuildContext context) {
  final axis = axisControl();
  final label = PlaygroundToggle.on('Word', "label: 'or'");
  const thickness = PlaygroundSlider('Thickness', 1, min: 1, max: 8);
  const indent = PlaygroundSlider('Indent', 0, max: 48, divisions: 12);
  const color = PlaygroundColor();
  return Playground(
    controls: [axis, thickness, indent, color, label],
    builder: (context, v) {
      final line = CSeparator(
        axis: v(axis),
        label: v(axis) == .horizontal && v(label) ? 'or' : null,
        style: .new(
          thickness: v(thickness),
          indent: v(indent),
          color: v(color),
        ),
      );
      return v(axis) == .horizontal
          ? line
          : SizedBox(
              height: 120,
              child: Row(
                mainAxisAlignment: .center,
                spacing: 20,
                children: [
                  const Flexible(child: Text('Before')),
                  line,
                  const Flexible(child: Text('After')),
                ],
              ),
            );
    },
    code: (v) {
      final style = [
        if (v(thickness) != 1) 'thickness: ${playgroundNumber(v(thickness))}',
        if (v(indent) != 0) 'indent: ${playgroundNumber(v(indent))}',
        ...v.arguments([color]),
      ];
      return v.write(
        'CSeparator',
        [if (style.isNotEmpty) writeStyle(style)],
        of: [axis, if (v(axis) == .horizontal) label],
      );
    },
  );
}
