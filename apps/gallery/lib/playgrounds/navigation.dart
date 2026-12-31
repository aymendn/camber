import 'package:camber/camber.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/pages/transitions.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

const List<(String, DemoIcon, int?)> _tabs = [
  ('Open', DemoIcon.mail, 12),
  ('Saved', DemoIcon.star, 0),
  ('Closed', DemoIcon.check, null),
];

Playground tabsPlayground(BuildContext context) {
  const tab = PlaygroundState('tab', 'Open');
  final variant = playgroundEnum<CTabsVariant>(
    'Variant',
    CTabsVariant.values,
    .segmented,
    param: 'variant',
  );
  final size = sizeControl();
  const color = PlaygroundColor();
  const icons = PlaygroundToggle('Icons', false);
  const badges = PlaygroundToggle('Badges', false);
  const expand = PlaygroundToggle('Full width', false, param: 'expand');
  const enabled = PlaygroundToggle('Last one enabled', true);
  return Playground(
    controls: [tab, variant, size, color, icons, badges, expand, enabled],
    builder: (context, v) => LayoutBuilder(
      builder: (context, bounds) {
        final tabs = CTabs<String>(
          value: v(tab),
          onChanged: (value) => v.set(tab, value),
          variant: v(variant),
          size: v(size),
          color: v(color),
          expand: v(expand),
          tabs: [
            for (final (name, icon, badge) in _tabs)
              CTab(
                name,
                value: name,
                leading: v(icons) ? icon.widget : null,
                badge: v(badges) ? badge : null,
                enabled: name != 'Closed' || v(enabled),
              ),
          ],
        );
        if (!v(expand) || bounds.maxWidth >= 320 || !v(icons) || !v(badges)) {
          return tabs;
        }
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: SizedBox(width: 320, child: tabs),
        );
      },
    ),
    code: (v) => v.write('CTabs', [
      'value: tab',
      saves('tab'),
      writeItems([
        writeCall('const CTab', [
          "'Open'",
          "value: 'open'",
          if (v(icons)) 'leading: Icon(mailIcon)',
          if (v(badges)) 'badge: 12',
        ]),
        writeCall('const CTab', [
          "'Closed'",
          "value: 'closed'",
          if (!v(enabled)) 'enabled: false',
        ]),
      ], name: 'tabs'),
    ]),
  );
}

Playground tabViewPlayground(BuildContext context) {
  const tab = PlaygroundState('tab', 'One');
  const count = PlaygroundSlider('Tabs', 3, min: 2, max: 5);
  const swipeable = PlaygroundToggle('Swipeable', true, param: 'swipeable');
  return Playground(
    controls: const [tab, count, swipeable],
    builder: (context, v) {
      final names = [
        'One',
        'Two',
        'Three',
        'Four',
        'Five',
      ].take(v(count).round()).toList();
      final value = names.contains(v(tab)) ? v(tab) : names.first;
      return SizedBox(
        height: 240,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CTabs<String>(
              value: value,
              expand: true,
              onChanged: (next) => v.set(tab, next),
              tabs: [for (final name in names) CTab(name, value: name)],
            ),
            Expanded(
              child: CTabView<String>(
                value: value,
                swipeable: v(swipeable),
                onChanged: (next) => v.set(tab, next),
                children: {
                  for (final name in names)
                    name: CCard(
                      variant: .filled,
                      child: Center(child: Text(name)),
                    ),
                },
              ),
            ),
          ],
        ),
      );
    },
    code: (v) => v.write('CTabView', [
      'value: tab',
      saves('tab'),
      "children: const {'one': FirstPage(), 'two': SecondPage()}",
    ]),
  );
}

Playground breadcrumbPlayground(BuildContext context) {
  const depth = PlaygroundSlider('Steps', 6, min: 1, max: 8);
  const visible = PlaygroundSlider(
    'Most visible',
    4,
    min: 2,
    max: 8,
    param: 'maxVisible',
  );
  final slash = PlaygroundToggle.on('Slashes', "separator: const Text('/')");
  const icon = PlaygroundToggle('Icon', false);
  const names = [
    'Home',
    'Documents',
    'Work',
    '2027',
    'Invoices',
    'January',
    'Paid',
    'Ana Silva',
  ];
  return Playground(
    maxWidth: 640,
    controls: [depth, visible, slash, icon],
    builder: (context, v) {
      final count = v(depth).round();
      return CBreadcrumb(
        maxVisible: v(visible).round(),
        separator: v(slash) ? const Text('/') : null,
        items: [
          for (final (index, name) in names.take(count).indexed)
            CCrumb(
              name,
              leading: v(icon) && index == 0 ? DemoIcon.leaf.widget : null,
              onPressed: index == count - 1
                  ? null
                  : () => v.set(depth, index + 1),
            ),
        ],
      );
    },
    code: (v) => v.write(
      'CBreadcrumb',
      [
        writeItems([
          writeCall('CCrumb', [
            "'Home'",
            if (v(icon)) 'leading: const Icon(homeIcon)',
            'onPressed: goHome',
          ]),
          "const CCrumb('January')",
        ]),
      ],
      of: [visible, slash],
    ),
  );
}

Playground paginationPlayground(BuildContext context) {
  const page = PlaygroundState('page', 6);
  const count = PlaygroundSlider('Pages', 20, min: 1, max: 100, divisions: 99);
  const siblings = PlaygroundSlider(
    'Next to the current page',
    1,
    max: 3,
    param: 'siblings',
  );
  const boundaries = PlaygroundSlider(
    'At both ends',
    1,
    max: 3,
    param: 'boundaries',
  );
  final size = sizeControl();
  const color = PlaygroundColor();
  const ends = PlaygroundToggle(
    'First and last',
    false,
    param: 'showFirstLast',
  );
  const enabled = interactiveControl;
  return Playground(
    maxWidth: 720,
    controls: [page, count, siblings, boundaries, size, color, ends, enabled],
    builder: (context, v) => CPagination(
      page: v(page).clamp(1, v(count).round()),
      pageCount: v(count).round(),
      siblings: v(siblings).round(),
      boundaries: v(boundaries).round(),
      size: v(size),
      color: v(color),
      showFirstLast: v(ends),
      onChanged: v(enabled) ? (next) => v.set(page, next) : null,
    ),
    code: (v) => v.write(
      'CPagination',
      [
        'page: page',
        'pageCount: ${v(count).round()}',
        saves('page', enabled: v(enabled)),
      ],
      of: [siblings, boundaries, size, color, ends],
    ),
  );
}

Playground stepperPlayground(BuildContext context) {
  const step = PlaygroundState('step', 1);
  const dots = PlaygroundToggle('Dots', false);
  final axis = axisControl();
  const count = PlaygroundSlider('Steps', 3, min: 2, max: 5);
  const description = PlaygroundToggle('Descriptions', false);
  const linear = PlaygroundToggle('In order', true, param: 'linear');
  const error = PlaygroundToggle('Error', false);
  const enabled = interactiveControl;
  const names = ['Address', 'Payment', 'Gift', 'Review', 'Done'];
  return Playground(
    maxWidth: 640,
    controls: [step, axis, count, dots, description, linear, error, enabled],
    builder: (context, v) {
      final total = v(count).round();
      final current = v(step).clamp(0, total);
      void go(int next) => v.set(step, next);
      final change = v(enabled) ? go : null;
      return Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 20,
        children: [
          if (v(dots))
            CStepper.dots(
              step: current.clamp(0, total - 1),
              count: total,
              linear: v(linear),
              onChanged: change,
            )
          else
            CStepper(
              step: current,
              axis: v(axis),
              linear: v(linear),
              onChanged: change,
              steps: [
                for (final (index, name) in names.take(total).indexed)
                  CStep(
                    name,
                    description: v(description) ? 'Step ${index + 1}' : null,
                    error: v(error) && index == 0 ? 'Check this' : null,
                  ),
              ],
            ),
          Wrap(
            spacing: 12,
            children: [
              CButton(
                'Back',
                size: .sm,
                variant: .soft,
                onPressed: current == 0 ? null : () => v.set(step, current - 1),
              ),
              CButton(
                'Next',
                size: .sm,
                onPressed: current == total
                    ? null
                    : () => v.set(step, current + 1),
              ),
            ],
          ),
        ],
      );
    },
    code: (v) => v(dots)
        ? v.write(
            'CStepper.dots',
            [
              'step: step',
              'count: ${v(count).round()}',
              if (v(enabled)) saves('step'),
            ],
            of: [linear],
          )
        : v.write(
            'CStepper',
            [
              'step: step',
              if (v(enabled)) saves('step'),
              writeItems([
                writeCall('const CStep', [
                  "'Address'",
                  if (v(description)) "description: 'Where it goes'",
                  if (v(error)) "error: 'Check this'",
                ]),
                "const CStep('Payment')",
              ], name: 'steps'),
            ],
            of: [axis, linear],
          ),
  );
}

Playground stepFlowPlayground(BuildContext context) {
  const step = PlaygroundState('step', 0);
  final axis = axisControl();
  const offset = PlaygroundSlider('Distance', .08, max: 1, divisions: 25);
  const size = PlaygroundToggle('Animate the size', true, param: 'animateSize');
  const keep = PlaygroundToggle(
    'Keep what was typed',
    false,
    param: 'keepAlive',
  );
  return Playground(
    controls: [step, axis, offset, size, keep],
    builder: (context, v) => CCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          CStepFlow(
            step: v(step),
            axis: v(axis),
            animateSize: v(size),
            keepAlive: v(keep),
            style: .new(offset: v(offset)),
            children: const [
              CTextField(variant: .inset, label: 'Workspace'),
              Column(
                spacing: 12,
                children: [
                  CTextField(variant: .inset, label: 'Your name'),
                  CTextField(variant: .inset, label: 'Role'),
                ],
              ),
              Text('All set. You can invite people later.'),
            ],
          ),
          CButton(
            v(step) < 2 ? 'Next' : 'Start over',
            onPressed: () => v.set(step, (v(step) + 1) % 3),
          ),
        ],
      ),
    ),
    code: (v) => v.write('CStepFlow', [
      'step: step',
      'style: const .new(offset: ${playgroundNumber(v(offset))})',
      'children: const [AccountStep(), ProfileStep(), ReviewStep()]',
    ]),
  );
}

Playground transitionsPlayground(BuildContext context) {
  const opacity = PlaygroundSlider(
    'Opacity',
    0,
    max: 1,
    param: 'opacity',
    omit: 1.0,
  );
  const scale = PlaygroundSlider(
    'Scale',
    .8,
    min: .5,
    max: 1.5,
    param: 'scale',
    omit: 1.0,
  );
  const x = PlaygroundSlider('From the side', 0, min: -1, max: 1);
  const y = PlaygroundSlider('From below', 0, min: -1, max: 1);
  const turns = PlaygroundSlider(
    'Turns',
    0,
    min: -.25,
    max: .25,
    param: 'turns',
  );
  const blur = PlaygroundSlider('Blur', 0, max: 30, param: 'blur');
  const ms = PlaygroundSlider(
    'Length (ms)',
    400,
    min: 100,
    max: 1200,
    divisions: 22,
  );
  const bounce = PlaygroundSlider('Bounce', 0, max: .6, divisions: 12);
  return Playground(
    controls: const [opacity, scale, x, y, turns, blur, ms, bounce],
    builder: (context, v) => TransitionPhone(
      transition: CTransition(
        opacity: v(opacity),
        scale: v(scale),
        offset: Offset(v(x), v(y)),
        turns: v(turns),
        blur: v(blur),
        spring: .new(ms: v(ms).round(), bounce: v(bounce)),
      ),
    ),
    code: (v) {
      final transition = writeCall('const .new', [
        ...v.arguments([opacity, scale]),
        if (v(x) != 0 || v(y) != 0)
          writeCall('offset: Offset', [
            for (final part in [x, y]) playgroundNumber(v(part)),
          ]),
        ...v.arguments([turns, blur]),
        writeCall('spring: .new', [
          'ms: ${v(ms).round()}',
          'bounce: ${playgroundNumber(v(bounce))}',
        ]),
      ]);
      return writeCall('CPageRoute<void>', [
        'transition: $transition',
        'builder: (context) => const Details()',
      ]);
    },
  );
}
