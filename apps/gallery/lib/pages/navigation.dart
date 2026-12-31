import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/navigation.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:camber_gallery/playgrounds/structure.dart';
import 'package:flutter/widgets.dart';

const tabViewPage = GalleryPage(
  id: 'tab-view',
  title: 'Tab view',
  summary: 'The content of tabs, which can be swiped.',
  playground: tabViewPlayground,
  builder: _tabView,
);

const breadcrumbPage = GalleryPage(
  id: 'breadcrumb',
  title: 'Breadcrumb',
  summary: 'Shows where a page is, and the way back up.',
  playground: breadcrumbPlayground,
  builder: _breadcrumb,
);

const paginationPage = GalleryPage(
  id: 'pagination',
  title: 'Pagination',
  summary: 'Goes through the pages of a long list.',
  playground: paginationPlayground,
  builder: _pagination,
);

const stepperPage = GalleryPage(
  id: 'stepper',
  title: 'Stepper',
  summary: 'Shows how far someone is in a task.',
  playground: stepperPlayground,
  builder: _stepper,
);

const drawerPage = GalleryPage(
  id: 'drawer',
  title: 'Drawer',
  summary: 'A panel from the side of the screen.',
  keywords: 'side panel',
  playground: drawerPlayground,
  builder: _drawer,
);

const sidebarPage = GalleryPage(
  id: 'sidebar',
  title: 'Sidebar',
  summary: 'The navigation of an app on large screens.',
  keywords: 'rail',
  maxWidth: 920,
  playground: sidebarPlayground,
  builder: _sidebar,
);

void _noop() {}

Widget _tabView(BuildContext context) => demos([
  Demo(
    title: 'Library',
    note: 'Swipe, or tap a tab. Every view keeps its scroll position.',
    code: '''
Column(
  children: [
    CTabs(value: tab, onChanged: select, tabs: tabs),
    Expanded(
      child: CTabView(
        value: tab,
        onChanged: select,
        children: const {'photos': Photos(), 'albums': Albums()},
      ),
    ),
  ],
)''',
    child: SizedBox(
      height: 320,
      child: Stateful<String>(
        initial: 'Photos',
        builder: (value, select) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CTabs<String>(
              value: value,
              onChanged: select,
              expand: true,
              tabs: [
                for (final tab in ['Photos', 'Albums', 'Shared'])
                  CTab(tab, value: tab),
              ],
            ),
            Expanded(
              child: CTabView<String>(
                value: value,
                onChanged: select,
                children: {
                  for (final tab in ['Photos', 'Albums', 'Shared'])
                    tab: ListView(
                      padding: EdgeInsets.zero,
                      children: [
                        for (var i = 1; i <= 12; i++)
                          CListItem('$tab $i', onPressed: _noop),
                      ],
                    ),
                },
              ),
            ),
          ],
        ),
      ),
    ),
  ),
]);

Widget _breadcrumb(BuildContext context) => demos([
  const Demo(
    title: 'Path',
    code: '''
CBreadcrumb(
  items: [
    CCrumb('Projects', onPressed: openProjects),
    CCrumb('Camber', onPressed: openProject),
    const CCrumb('Settings'),
  ],
)''',
    child: CBreadcrumb(
      items: [
        CCrumb('Projects', onPressed: _noop),
        CCrumb('Camber', onPressed: _noop),
        CCrumb('Settings'),
      ],
    ),
  ),
  const Demo(
    title: 'A long path',
    note: 'The steps in the middle move into a menu.',
    child: CBreadcrumb(
      items: [
        CCrumb('Home', onPressed: _noop),
        CCrumb('Documents', onPressed: _noop),
        CCrumb('Work', onPressed: _noop),
        CCrumb('2027', onPressed: _noop),
        CCrumb('Invoices', onPressed: _noop),
        CCrumb('January'),
      ],
    ),
  ),
  Demo(
    title: 'Icons and another separator',
    code: '''
CBreadcrumb(
  separator: const Text('/'),
  items: [
    CCrumb('Home', leading: house, onPressed: goHome),
    const CCrumb('Orders'),
  ],
)''',
    child: CBreadcrumb(
      separator: const Text('/'),
      items: [
        CCrumb('Home', leading: DemoIcon.leaf.widget, onPressed: _noop),
        const CCrumb('Orders'),
      ],
    ),
  ),
]);

Widget _pagination(BuildContext context) => demos([
  Demo(
    title: 'Pages',
    code: '''
CPagination(
  page: page,
  pageCount: 20,
  onChanged: (value) => setState(() => page = value),
)''',
    child: Stateful<int>(
      initial: 6,
      builder: (page, change) =>
          CPagination(page: page, pageCount: 20, onChanged: change),
    ),
  ),
  Demo(
    title: 'To both ends',
    code: '''
CPagination(
  page: page,
  pageCount: 200,
  showFirstLast: true,
  size: .sm,
  color: .accent,
  onChanged: (value) => setState(() => page = value),
)''',
    child: Stateful<int>(
      initial: 42,
      builder: (page, change) => CPagination(
        page: page,
        pageCount: 200,
        showFirstLast: true,
        size: .sm,
        color: .accent,
        onChanged: change,
      ),
    ),
  ),
]);

const _steps = [
  CStep('Address', description: 'Where it goes'),
  CStep('Payment', description: 'Card or transfer'),
  CStep('Review', description: 'One last look'),
];

Widget _stepper(BuildContext context) => demos([
  Demo(
    title: 'Checkout',
    note: 'Finished steps can be opened again.',
    code: '''
CStepper(
  step: step,
  steps: const [CStep('Address'), CStep('Payment'), CStep('Review')],
  onChanged: (value) => setState(() => step = value),
)''',
    child: Stateful<int>(
      initial: 1,
      builder: (step, change) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          CStepper(step: step, onChanged: change, steps: _steps),
          DemoRow(
            children: [
              CButton(
                'Back',
                variant: .soft,
                onPressed: step == 0 ? null : () => change(step - 1),
              ),
              CButton(
                step < 2 ? 'Continue' : 'Place order',
                onPressed: step > 2 ? null : () => change(step + 1),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Vertical',
    note: 'The content of a step unfolds when it is its turn.',
    code: '''
CStepper(
  axis: .vertical,
  step: step,
  onChanged: (value) => setState(() => step = value),
  steps: [
    CStep('Address', child: AddressForm(onDone: next)),
    CStep('Payment', child: PaymentForm(onDone: next)),
  ],
)''',
    child: Stateful<int>(
      initial: 0,
      builder: (step, change) => CStepper(
        axis: Axis.vertical,
        step: step,
        onChanged: change,
        steps: [
          for (final (index, name) in const [
            'Choose a plan',
            'Invite your team',
            'Connect your shop',
          ].indexed)
            CStep(
              name,
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: CButton(
                  'Done',
                  size: .sm,
                  onPressed: () => change(index + 1),
                ),
              ),
            ),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Dots',
    note: 'A compact progress bar for onboarding and multi-step flows.',
    code: 'CStepper.dots(step: step, count: 4)',
    child: Stateful<int>(
      initial: 1,
      builder: (step, change) => Column(
        spacing: 16,
        children: [
          CStepper.dots(step: step, count: 4, onChanged: change),
          DemoRow(
            children: [
              CButton(
                'Back',
                size: .sm,
                variant: .soft,
                onPressed: step == 0 ? null : () => change(step - 1),
              ),
              CButton(
                'Next',
                size: .sm,
                onPressed: step >= 3 ? null : () => change(step + 1),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
  Demo(
    title: 'In any order',
    note: 'Steps can have an icon, an error, or be out of reach.',
    code: '''
CStepper(
  step: step,
  linear: false,
  onChanged: (value) => setState(() => step = value),
  steps: const [
    CStep('Cart', error: 'One item is gone'),
    CStep('Gift', icon: heart),
    CStep('Payment'),
    CStep('Done', enabled: false),
  ],
)''',
    child: Stateful<int>(
      initial: 1,
      builder: (step, change) => CStepper(
        step: step,
        linear: false,
        onChanged: change,
        steps: [
          const CStep('Cart', error: 'One item is gone'),
          CStep('Gift', icon: DemoIcon.heart.widget),
          const CStep('Payment'),
          const CStep('Done', enabled: false),
        ],
      ),
    ),
  ),
]);

Widget _drawer(BuildContext context) => demos([
  Demo(
    title: 'Filters',
    note: 'Drag it back to its side, or tap outside.',
    code: '''
CDrawer.show<void>(
  context,
  side: .end,
  builder: (context) => CDrawer(
    title: 'Filters',
    actions: [CButton('Show 24 results', onPressed: apply)],
    child: const Filters(),
  ),
);''',
    child: DemoRow(
      children: [
        for (final (label, side) in const [
          ('From the start', CSide.start),
          ('From the end', CSide.end),
        ])
          CButton(
            label,
            variant: .soft,
            onPressed: () => CDrawer.show<void>(
              context,
              side: side,
              builder: (context) => CDrawer(
                title: 'Filters',
                description: 'Narrow down what you see.',
                actions: [
                  CButton(
                    'Show 24 results',
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
                child: const _Filters(),
              ),
            ),
          ),
      ],
    ),
  ),
]);

class _Filters extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Stateful<Set<String>>(
    initial: const {'In stock'},
    builder: (value, change) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final name in ['In stock', 'On sale', 'Free delivery'])
          CSwitch(
            label: name,
            value: value.contains(name),
            onChanged: (on) =>
                change(on ? {...value, name} : ({...value}..remove(name))),
          ),
      ],
    ),
  );
}

List<CSidebarGroup<String>> _shop({bool expandable = false}) => [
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
    expandable: expandable,
  ),
];

/// A small window around a sidebar.
class _Window extends StatelessWidget {
  const new({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CCard(
    style: const CCardStyle(padding: EdgeInsets.zero),
    child: ClipPath(
      clipper: ShapeBorderClipper(shape: CShape(CTheme.of(context).radius)),
      child: SizedBox(
        height: 420,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );
}

Widget _sidebar(BuildContext context) => demos([
  Demo(
    title: 'A shop',
    note: 'Drag the edge, or press Collapse to leave only the icons.',
    code: '''
Row(
  children: [
    CSidebar(
      value: page,
      onChanged: open,
      resizable: true,
      collapsed: collapsed,
      onCollapsedChanged: (value) => setState(() => collapsed = value),
      groups: const [
        CSidebarGroup([
          CDestination('Home', value: 'home', icon: homeIcon),
          CDestination('Orders', value: 'orders', icon: boxIcon, badge: 3),
        ]),
      ],
    ),
    Expanded(child: pages[page]!),
  ],
)''',
    child: Stateful<(String, bool)>(
      initial: ('Orders', false),
      builder: (value, change) => _Window(
        children: [
          CSidebar<String>(
            value: value.$1,
            onChanged: (page) => change((page, value.$2)),
            width: 200,
            style: const .new(minWidth: 160, maxWidth: 260),
            resizable: true,
            collapsed: value.$2,
            onCollapsedChanged: (collapsed) => change((value.$1, collapsed)),
            groups: _shop(),
          ),
          Expanded(
            child: Center(
              child: Text(
                value.$1,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Try the sizes',
    note: 'The icons stay in the middle at any width.',
    code: '''
CSidebar(
  value: page,
  onChanged: open,
  collapsed: true,
  collapsedWidth: 76,
  side: .end,
  header: const Text('Camber Coffee'),
  collapsedHeader: const Logo(),
  groups: groups,
)''',
    child: _SidebarPlayground(),
  ),
  Demo(
    title: 'In a drawer',
    note: 'The same sidebar on a phone.',
    code: '''
CDrawer.show<void>(
  context,
  builder: (context) => CSidebar(value: page, onChanged: open, groups: groups),
)''',
    child: Stateful<String>(
      initial: 'Orders',
      builder: (page, open) => DemoRow(
        children: [
          CButton(
            'Open menu',
            leading: DemoIcon.menu.widget,
            variant: .soft,
            onPressed: () => CDrawer.show<void>(
              context,
              builder: (context) => CSidebar(
                value: page,
                onChanged: (value) {
                  open(value);
                  Navigator.pop(context);
                },
                header: const Text('Camber Coffee'),
                groups: _shop(expandable: true),
              ),
            ).ignore(),
          ),
          Text(page),
        ],
      ),
    ),
  ),
]);

class _SidebarPlayground extends StatefulWidget {
  const new();

  @override
  State<_SidebarPlayground> createState() => _SidebarPlaygroundState();
}

class _SidebarPlaygroundState extends State<_SidebarPlayground> {
  String? _page = 'Overview';
  bool _collapsed = true;
  double _small = 64;
  CSide _side = CSide.start;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final sidebar = CSidebar<String>(
      value: _page,
      onChanged: (page) => setState(() => _page = page),
      side: _side,
      width: 200,
      collapsedWidth: _small,
      collapsed: _collapsed,
      onCollapsedChanged: (value) => setState(() => _collapsed = value),
      header: Text(
        'Camber Coffee',
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.text.base.semibold,
      ),
      collapsedHeader: IconTheme.merge(
        data: const IconThemeData(size: 20),
        child: DemoIcon.leaf.widget,
      ),
      groups: _shop(expandable: true),
    );
    final page = Expanded(
      child: Center(
        child: CButton(
          'None open',
          size: .sm,
          variant: .ghost,
          onPressed: () => setState(() => _page = null),
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        _Window(
          children: _side == CSide.start ? [sidebar, page] : [page, sidebar],
        ),
        CSlider(
          label: 'Width while collapsed',
          value: _small,
          min: 48,
          max: 96,
          divisions: 12,
          format: (value) => '${value.round()}',
          onChanged: (value) => setState(() => _small = value),
        ),
        DemoRow(
          children: [
            CTabs<CSide>(
              value: _side,
              onChanged: (value) => setState(() => _side = value),
              tabs: const [
                CTab('Start', value: CSide.start),
                CTab('End', value: CSide.end),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
