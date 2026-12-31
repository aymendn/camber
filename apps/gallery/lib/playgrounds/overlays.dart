import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

void _noop() {}

const _menuButton = '''
builder: (context, menu) =>
    CButton('Options', onPressed: menu.toggle)''';

const _popoverButton = '''
builder: (context, popover) =>
    CButton('Who sees this?', onPressed: popover.toggle)''';

const _dismissible = PlaygroundToggle(
  'Can be dismissed',
  true,
  param: 'dismissible',
);

const _long = PlaygroundToggle('Long content', false);

Widget _content({required bool long}) => long
    ? Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [for (var i = 1; i <= 20; i++) Text('$i. Something to read')],
      )
    : const CTextField(
        variant: .inset,
        label: 'Name',
        placeholder: 'My project',
      );

/// Writes how a [name] is opened, with what is built inside.
String _shows(String name, List<String> show, List<String> inside) {
  final call = writeCall('$name.show<void>', [
    'context',
    ...show,
    'builder: (context) => ${writeCall(name, inside)}',
  ]);
  return '$call;';
}

Playground dialogPlayground(BuildContext context) {
  const transition = PlaygroundChoice<CTransition?>('Entrance', null, {
    'Theme': null,
    'Zoom': .zoom,
    'Rise': .rise,
    'Fade': .fade,
  });
  const width = PlaygroundSlider(
    'Largest width',
    420,
    min: 280,
    max: 720,
    divisions: 22,
  );
  final icon = PlaygroundToggle.on(
    'Icon',
    'leading: const CIconBadge(Icon(editIcon))',
  );
  const centered = PlaygroundToggle('Centered', false, param: 'centered');
  const close = PlaygroundToggle('Close button', false, param: 'closeButton');
  final names = {
    CTransition.zoom: 'zoom',
    CTransition.rise: 'rise',
    CTransition.fade: 'fade',
  };
  return Playground(
    controls: [transition, width, icon, centered, close, _long, _dismissible],
    builder: (context, v) => CButton(
      'Open dialog',
      onPressed: () => CDialog.show<void>(
        context,
        transition: v(transition),
        dismissible: v(_dismissible),
        style: .new(maxWidth: v(width)),
        builder: (context) => CDialog(
          title: 'Rename project',
          description: 'Everyone sees the new name.',
          leading: v(icon) ? CIconBadge(DemoIcon.edit.widget) : null,
          centered: v(centered),
          closeButton: v(close),
          actions: [
            CButton(
              'Cancel',
              variant: .soft,
              onPressed: () => Navigator.pop(context),
            ),
            CButton('Save', onPressed: () => Navigator.pop(context)),
          ],
          child: _content(long: v(_long)),
        ),
      ),
    ),
    code: (v) => _shows(
      'CDialog',
      [
        if (names[v(transition)] case final name?) 'transition: .$name',
        if (v(width) != 420)
          'style: const .new(maxWidth: ${playgroundNumber(v(width))})',
        ...v.arguments([_dismissible]),
      ],
      [
        "title: 'Rename project'",
        ...v.arguments([icon, centered, close]),
        "actions: [CButton('Save', onPressed: () => Navigator.pop(context))]",
        if (v(_long)) 'child: const Terms()' else 'child: const NameField()',
      ],
    ),
  );
}

Playground sheetPlayground(BuildContext context) {
  final variant = playgroundEnum<CSheetVariant>(
    'Variant',
    CSheetVariant.values,
    .attached,
    param: 'variant',
  );
  final barrier = playgroundEnum<CSheetBarrier>(
    'Barrier',
    CSheetBarrier.values,
    .dim,
    param: 'barrier',
  );
  const detents = PlaygroundChoice('Heights', 'Fit', {
    'Fit': 'Fit',
    'Half, then full': 'Half, then full',
    'Peek, then fit': 'Peek, then fit',
  });
  const grabber = PlaygroundChoice<bool?>('Grabber', null, {
    'Auto': null,
    'Show': true,
    'Hide': false,
  }, param: 'grabber');
  const draggable = PlaygroundToggle('Draggable', true, param: 'draggable');
  const centered = PlaygroundToggle('Centered', false, param: 'centered');
  const close = PlaygroundToggle('Close button', false, param: 'closeButton');
  return Playground(
    controls: [
      variant,
      barrier,
      detents,
      grabber,
      centered,
      close,
      _long,
      draggable,
      _dismissible,
    ],
    builder: (context, v) => CButton(
      'Open',
      onPressed: () => CSheet.show<void>(
        context,
        variant: v(variant),
        barrier: v(barrier),
        grabber: v(grabber),
        draggable: v(draggable),
        dismissible: v(_dismissible),
        detents: switch (v(detents)) {
          'Half, then full' => const [.fraction(.5), .fraction(1)],
          'Peek, then fit' => const [.peek, .fit],
          _ => const [.fit],
        },
        builder: (context) => CSheet(
          title: 'New project',
          description: 'You can change this later.',
          centered: v(centered),
          closeButton: v(close),
          actions: [CButton('Done', onPressed: () => Navigator.pop(context))],
          child: _content(long: v(_long)),
        ),
      ),
    ),
    code: (v) => _shows(
      'CSheet',
      [
        ...v.arguments([variant, barrier, grabber]),
        ...switch (v(detents)) {
          'Half, then full' => ['detents: const [.fraction(.5), .fraction(1)]'],
          'Peek, then fit' => ['detents: const [.peek, .fit]'],
          _ => const [],
        },
        ...v.arguments([draggable, _dismissible]),
      ],
      [
        "title: 'New project'",
        ...v.arguments([centered, close]),
        "actions: [CButton('Done', onPressed: () => Navigator.pop(context))]",
        if (v(_long)) 'child: const Terms()' else 'child: const NameField()',
      ],
    ),
  );
}

Playground drawerPlayground(BuildContext context) {
  const side = PlaygroundChoice<CSide>('Side', .start, {
    'Start': .start,
    'End': .end,
  }, param: 'side');
  const width = PlaygroundSlider(
    'Width',
    340,
    min: 220,
    max: 480,
    divisions: 26,
  );
  const close = PlaygroundChoice<bool?>('Close button', null, {
    'Auto': null,
    'Show': true,
    'Hide': false,
  }, param: 'closeButton');
  const actions = PlaygroundToggle('Actions', true);
  const draggable = PlaygroundToggle('Draggable', true, param: 'draggable');
  return Playground(
    controls: const [
      side,
      width,
      close,
      actions,
      _long,
      draggable,
      _dismissible,
    ],
    builder: (context, v) => CButton(
      'Open drawer',
      onPressed: () => CDrawer.show<void>(
        context,
        side: v(side),
        draggable: v(draggable),
        dismissible: v(_dismissible),
        style: .new(width: v(width)),
        builder: (context) => CDrawer(
          title: 'Filters',
          closeButton: v(close),
          actions: [
            // The only way out when it can't be dismissed.
            if (v(actions) || !v(_dismissible))
              CButton('Apply', onPressed: () => Navigator.pop(context)),
          ],
          child: _content(long: v(_long)),
        ),
      ),
    ),
    code: (v) => _shows(
      'CDrawer',
      [
        ...v.arguments([side, draggable, _dismissible]),
        if (v(width) != 340)
          'style: const .new(width: ${playgroundNumber(v(width))})',
      ],
      [
        "title: 'Filters'",
        ...v.arguments([close]),
        if (v(actions) || !v(_dismissible))
          "actions: [CButton('Apply', onPressed: apply)]",
        'child: const Filters()',
      ],
    ),
  );
}

PlaygroundSlider _gap(double initial) =>
    PlaygroundSlider('Gap', initial, max: 32, divisions: 16, param: 'gap');

Playground menuPlayground(BuildContext context) {
  final side = sideControl(.bottom);
  final align = alignControl(.start);
  final gap = _gap(6);
  const icons = PlaygroundToggle('Icons', true);
  const shortcuts = PlaygroundToggle('Shortcuts', false);
  const submenu = PlaygroundToggle('Submenu', false);
  const open = PlaygroundToggle('Stays open', false);
  return Playground(
    controls: [side, align, gap, icons, shortcuts, submenu, open],
    builder: (context, v) => CMenu(
      side: v(side),
      align: v(align),
      gap: v(gap),
      items: [
        for (final (name, icon, shortcut) in const [
          ('Rename', DemoIcon.edit, '⌘R'),
          ('Duplicate', DemoIcon.copy, '⌘D'),
        ])
          CMenuItem(
            name,
            leading: v(icons) ? icon.widget : null,
            shortcut: v(shortcuts) ? shortcut : null,
            closeOnPress: !v(open),
            onPressed: _noop,
          ),
        if (v(submenu))
          CSubmenu('Share', const [
            CMenuItem('Copy link', onPressed: _noop),
            CMenuItem('Send by mail', onPressed: _noop),
          ], leading: v(icons) ? DemoIcon.share.widget : null),
        const CMenuSeparator(),
        CMenuItem(
          'Delete',
          color: .danger,
          leading: v(icons) ? DemoIcon.trash.widget : null,
          onPressed: _noop,
        ),
      ],
      builder: (context, menu) => CButton('Options', onPressed: menu.toggle),
    ),
    code: (v) => v.write('CMenu', [
      writeItems([
        writeCall('CMenuItem', [
          "'Rename'",
          if (v(icons)) 'leading: const Icon(editIcon)',
          if (v(shortcuts)) "shortcut: '⌘R'",
          if (v(open)) 'closeOnPress: false',
          'onPressed: rename',
        ]),
        if (v(submenu))
          "CSubmenu('Share', [\n  CMenuItem('Copy link', onPressed: copy),\n])",
        'const CMenuSeparator()',
        "CMenuItem('Delete', color: .danger, onPressed: delete)",
      ]),
      _menuButton,
    ]),
  );
}

Playground popoverPlayground(BuildContext context) {
  final side = sideControl(.bottom);
  final align = alignControl(.center);
  final gap = _gap(8);
  const width = PlaygroundSlider(
    'Largest width',
    320,
    min: 160,
    max: 400,
    divisions: 12,
  );
  const form = PlaygroundToggle('With a form', false);
  return Playground(
    controls: [side, align, gap, width, form],
    builder: (context, v) => CPopover(
      side: v(side),
      align: v(align),
      gap: v(gap),
      style: .new(maxWidth: v(width)),
      content: (context) => v(form)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: [
                _content(long: false),
                CButton('Save', onPressed: CPopupController.of(context).close),
              ],
            )
          : const Text('Your team sees this once you publish.'),
      builder: (context, popover) =>
          CButton('Who sees this?', onPressed: popover.toggle),
    ),
    code: (v) => v.write('CPopover', [
      if (v(width) != 320)
        'style: const .new(maxWidth: ${playgroundNumber(v(width))})',
      if (v(form))
        'content: (context) => const RenameForm()'
      else
        "content: (context) => const Text('Only you can see this.')",
      _popoverButton,
    ]),
  );
}

PlaygroundSlider _delay(double initial) =>
    PlaygroundSlider('Delay (ms)', initial, max: 1500, divisions: 15);

Playground tooltipPlayground(BuildContext context) {
  final side = sideControl(.top);
  final delay = _delay(500);
  const long = PlaygroundToggle('Long text', false);
  final shortcut = PlaygroundToggle.on('Shortcut', "shortcut: '⌘S'");
  const enabled = enabledControl;
  const text = 'Files are kept for 30 days, and then removed for good.';
  return Playground(
    controls: [side, delay, long, shortcut, enabled],
    builder: (context, v) => CTooltip(
      v(long) ? text : 'Save',
      side: v(side),
      delay: Duration(milliseconds: v(delay).round()),
      shortcut: v(shortcut) ? '⌘S' : null,
      enabled: v(enabled),
      child: const CButton('Rest the mouse here', onPressed: _noop),
    ),
    code: (v) => v.write('CTooltip', [
      if (v(long)) "'$text'" else "'Save'",
      if (v(delay) != 500)
        'delay: const Duration(milliseconds: ${v(delay).round()})',
      "child: CButton('Save', onPressed: save)",
    ]),
  );
}

Playground hoverCardPlayground(BuildContext context) {
  final side = sideControl(.bottom);
  final align = alignControl(.center);
  final gap = _gap(8);
  final delay = _delay(350);
  const enabled = enabledControl;
  return Playground(
    controls: [side, align, gap, delay, enabled],
    builder: (context, v) => CHoverCard(
      side: v(side),
      align: v(align),
      gap: v(gap),
      openDelay: Duration(milliseconds: v(delay).round()),
      enabled: v(enabled),
      content: (_) => const _Profile(),
      child: const CAvatar('Lina Haddad', color: .accent, size: .lg),
    ),
    code: (v) => v.write('CHoverCard', [
      'openDelay: const Duration(milliseconds: ${v(delay).round()})',
      'content: (context) => const ProfileCard()',
      "child: const CAvatar('Lina Haddad')",
    ]),
  );
}

class _Profile extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: 12,
    children: [
      const CAvatar('Lina Haddad', color: .accent),
      Flexible(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Lina Haddad', style: context.text.base.medium),
            Text(
              'Designer in Beirut',
              style: context.text.sm.copyWith(color: context.colors.muted),
            ),
          ],
        ),
      ),
    ],
  );
}

Playground toastPlayground(BuildContext context) {
  final variant = playgroundEnum<CToastVariant>(
    'Variant',
    CToastVariant.values,
    .surface,
    param: 'variant',
  );
  const color = PlaygroundColor(initial: .success);
  const side = PlaygroundChoice<CSide>('Side', .top, {
    'Top': .top,
    'Bottom': .bottom,
  }, param: 'side');
  final align = alignControl(.center);
  const seconds = PlaygroundSlider('Seconds, 0 stays', 4, max: 10);
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Everyone can see them.'",
  );
  final action = PlaygroundToggle.on(
    'Action',
    "action: CToastAction('Undo', onPressed: undo)",
  );
  const loading = PlaygroundToggle('Loading', false, param: 'loading');
  const close = PlaygroundToggle('Close button', false, param: 'closeButton');
  return Playground(
    controls: [
      variant,
      color,
      side,
      align,
      seconds,
      description,
      action,
      loading,
      close,
    ],
    builder: (context, v) => Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: .center,
      children: [
        CButton(
          'Show toast',
          onPressed: () => CToast.show(
            context,
            'Changes saved',
            variant: v(variant),
            color: v(color),
            side: v(side),
            align: v(align),
            description: v(description) ? 'Everyone can see them.' : null,
            action: v(action)
                ? const CToastAction('Undo', onPressed: _noop)
                : null,
            loading: v(loading),
            closeButton: v(close),
            duration: v(seconds) == 0
                ? null
                : Duration(seconds: v(seconds).round()),
          ),
        ),
        CButton(
          'Dismiss all',
          variant: .soft,
          onPressed: () => CToast.dismissAll(context),
        ),
      ],
    ),
    code: (v) {
      final call = v.write('CToast.show', [
        'context',
        "'Changes saved'",
        if (v(seconds) == 0)
          'duration: null'
        else if (v(seconds) != 4)
          'duration: const Duration(seconds: ${v(seconds).round()})',
      ]);
      return '$call;';
    },
  );
}

Playground commandPalettePlayground(BuildContext context) {
  const groups = PlaygroundToggle('Groups', true);
  const icons = PlaygroundToggle('Icons', true);
  const shortcuts = PlaygroundToggle('Shortcuts', true);
  const descriptions = PlaygroundToggle('Descriptions', false);
  const search = PlaygroundToggle('Search on a server', false);
  return Playground(
    controls: const [groups, icons, shortcuts, descriptions, search],
    builder: (context, v) => CButton(
      'Open palette',
      onPressed: () async {
        final result = await CCommandPalette.show<String>(
          context,
          onSearch: v(search)
              ? (query) async {
                  await Future<void>.delayed(const Duration(milliseconds: 500));
                  return [
                    CCommand(
                      'Search: $query',
                      'Search the web for “$query”',
                      group: v(groups) ? 'Online' : null,
                    ),
                  ];
                }
              : null,
          commands: [
            for (final (name, text, group, shortcut, icon) in const [
              ('New document', 'Empty', 'File', '⌘N', DemoIcon.plus),
              ('Save', 'On this device', 'File', '⌘S', DemoIcon.save),
              ('Copy link', 'To share it', 'Share', '⌘L', DemoIcon.copy),
              ('Send by mail', 'As a PDF', 'Share', '⌘M', DemoIcon.mail),
            ])
              CCommand(
                name,
                name,
                description: v(descriptions) ? text : null,
                group: v(groups) ? group : null,
                shortcut: v(shortcuts) ? shortcut : null,
                leading: v(icons) ? icon.widget : null,
              ),
          ],
        );
        if (context.mounted && result != null) CToast.show(context, result);
      },
    ),
    code: (v) {
      final call = writeCall('CCommandPalette.show<String>', [
        'context',
        writeItems([
          writeCall('CCommand', [
            "'save'",
            "'Save'",
            if (v(groups)) "group: 'File'",
            if (v(shortcuts)) "shortcut: '⌘S'",
            if (v(descriptions)) "description: 'On this device'",
            if (v(icons)) 'leading: const Icon(saveIcon)',
          ]),
        ], name: 'commands'),
        if (v(search)) 'onSearch: (query) => api.commands(query)',
      ]);
      return 'final command = await $call;';
    },
  );
}
