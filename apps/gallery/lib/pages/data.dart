import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/display.dart';
import 'package:camber_gallery/playgrounds/feedback.dart';
import 'package:flutter/widgets.dart';

const tablePage = GalleryPage(
  id: 'table',
  title: 'Table',
  summary: 'Rows of data to sort, select and open.',
  keywords: 'data grid sort',
  maxWidth: 860,
  playground: tablePlayground,
  builder: _table,
);

const treePage = GalleryPage(
  id: 'tree',
  title: 'Tree',
  summary: 'Rows inside of rows, such as files in folders.',
  keywords: 'files folders',
  playground: treePlayground,
  builder: _tree,
);

const carouselPage = GalleryPage(
  id: 'carousel',
  title: 'Carousel',
  summary: 'Slides to swipe through.',
  keywords: 'slides',
  playground: carouselPlayground,
  builder: _carousel,
);

const emptyPage = GalleryPage(
  id: 'empty',
  title: 'Empty',
  summary: 'Says why there is nothing here, and what to do about it.',
  playground: emptyPlayground,
  builder: _empty,
);

const asyncViewPage = GalleryPage(
  id: 'async-view',
  title: 'Async view',
  summary: 'Switches cleanly between loading, error, empty and content.',
  keywords: 'error retry',
  playground: asyncViewPlayground,
  builder: _asyncView,
);

typedef _Order = ({String id, String customer, String status, double total});

const List<_Order> _orders = [
  (id: '#1042', customer: 'Ana Silva', status: 'Paid', total: 128),
  (id: '#1041', customer: 'Kenji Mori', status: 'Open', total: 42.5),
  (id: '#1040', customer: 'Sara Haddad', status: 'Paid', total: 310),
  (id: '#1039', customer: 'Lars Berg', status: 'Failed', total: 19.9),
  (id: '#1038', customer: 'Mina Rahal', status: 'Paid', total: 76),
];

final _columns = [
  CColumn<_Order>(
    'Order',
    minWidth: 80,
    sortBy: (order) => order.id,
    cell: (order) => Text(order.id),
  ),
  CColumn<_Order>(
    'Customer',
    flex: 2,
    minWidth: 140,
    sortBy: (order) => order.customer,
    cell: (order) => Text(order.customer),
  ),
  CColumn<_Order>(
    'Status',
    cell: (order) => CChip(
      order.status,
      color: switch (order.status) {
        'Paid' => .success,
        'Failed' => .danger,
        _ => .warning,
      },
    ),
  ),
  CColumn<_Order>(
    'Total',
    align: .end,
    sortBy: (order) => order.total,
    cell: (order) => Text('\$${order.total.toStringAsFixed(2)}'),
  ),
];

Widget _table(BuildContext context) => demos([
  Demo(
    title: 'Orders',
    note: 'Press a header to sort.',
    code: r'''
CTable<Order>(
  rows: orders,
  onRowPressed: open,
  columns: [
    CColumn('Order', cell: (order) => Text(order.id)),
    CColumn('Status', cell: (order) => CChip(order.status)),
    CColumn(
      'Total',
      align: .end,
      sortBy: (order) => order.total,
      cell: (order) => Text('\$${order.total}'),
    ),
  ],
)''',
    child: CTable<_Order>(
      rows: _orders,
      columns: _columns,
      onRowPressed: (order) => CToast.show(context, 'Order ${order.id}'),
    ),
  ),
  Demo(
    title: 'Select rows',
    code: '''
CTable<Order>(
  rows: orders,
  columns: columns,
  selected: selected,
  onSelected: (rows) => setState(() => selected = rows),
)''',
    child: Stateful<Set<_Order>>(
      initial: {_orders[1]},
      builder: (selected, change) => CTable<_Order>(
        rows: _orders,
        columns: _columns,
        selected: selected,
        onSelected: change,
      ),
    ),
  ),
  Demo(
    title: 'No rows',
    child: CTable<_Order>(
      rows: const [],
      columns: _columns,
      empty: const CEmpty(
        'No orders yet',
        description: 'They show up here as soon as someone buys something.',
      ),
    ),
  ),
  Demo(
    title: 'Loading',
    code: '''
CTable<Order>(rows: const [], loading: true, columns: columns)''',
    child: CTable<_Order>(rows: const [], loading: true, columns: _columns),
  ),
]);

Widget _tree(BuildContext context) => demos([
  Demo(
    title: 'Files',
    note: 'The left and right arrow keys close and open a folder.',
    code: '''
CTree(
  value: file,
  onChanged: (value) => setState(() => file = value),
  initiallyOpen: const {'lib'},
  nodes: const [
    CTreeNode(
      'lib',
      value: 'lib',
      children: [CTreeNode('main.dart', value: 'lib/main.dart')],
    ),
  ],
)''',
    child: Stateful<String?>(
      initial: 'lib/main.dart',
      builder: (value, change) => CTree<String>(
        value: value,
        onChanged: change,
        initiallyOpen: const {'lib'},
        nodes: const [
          CTreeNode(
            'lib',
            value: 'lib',
            children: [
              CTreeNode(
                'pages',
                value: 'lib/pages',
                children: [
                  CTreeNode('home.dart', value: 'lib/pages/home.dart'),
                  CTreeNode('orders.dart', value: 'lib/pages/orders.dart'),
                ],
              ),
              CTreeNode('main.dart', value: 'lib/main.dart'),
              CTreeNode('theme.dart', value: 'lib/theme.dart'),
            ],
          ),
          CTreeNode(
            'test',
            value: 'test',
            children: [CTreeNode('app_test.dart', value: 'test/app_test.dart')],
          ),
          CTreeNode('pubspec.yaml', value: 'pubspec.yaml'),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Open and close from code',
    code: '''
// files is a CTreeController.
Column(
  children: [
    CButton('Open all', onPressed: files.expandAll),
    CTree(controller: files, nodes: nodes),
  ],
)''',
    child: _TreeButtons(),
  ),
]);

class _TreeButtons extends StatefulWidget {
  const new();

  @override
  State<_TreeButtons> createState() => _TreeButtonsState();
}

class _TreeButtonsState extends State<_TreeButtons> {
  final _files = CTreeController<String>();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      DemoRow(
        children: [
          CButton('Open all', variant: .soft, onPressed: _files.expandAll),
          CButton('Close all', variant: .ghost, onPressed: _files.collapseAll),
        ],
      ),
      CTree<String>(
        controller: _files,
        nodes: const [
          CTreeNode(
            'Drinks',
            value: 'drinks',
            children: [
              CTreeNode('Coffee', value: 'coffee'),
              CTreeNode('Tea', value: 'tea'),
            ],
          ),
          CTreeNode(
            'Food',
            value: 'food',
            children: [CTreeNode('Cake', value: 'cake')],
          ),
        ],
      ),
    ],
  );
}

const List<(String, CColor)> _slides = [
  ('Lisbon', CColor.orange),
  ('Kyoto', CColor.pink),
  ('Oslo', CColor.blue),
  ('Marrakesh', CColor.red),
];

List<Widget> get _cards => [
  for (final (name, color) in _slides) _Slide(name, color),
];

class _Slide extends StatelessWidget {
  const new(this.name, this.color);

  final String name;
  final CColor color;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color.resolve(theme.colors),
        shape: RoundedSuperellipseBorder(
          borderRadius: BorderRadius.circular(theme.radius),
        ),
      ),
      child: Align(
        alignment: AlignmentDirectional.bottomStart,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(
            name,
            style: theme.text.xl.medium.copyWith(
              color: const Color(0xFFFFFFFF),
            ),
          ),
        ),
      ),
    );
  }
}

Widget _carousel(BuildContext context) => demos([
  Demo(
    title: 'Places',
    code: '''
CCarousel(
  children: [for (final photo in photos) PhotoCard(photo)],
)''',
    child: CCarousel(semanticLabel: 'Places', children: _cards),
  ),
  Demo(
    title: 'A peek at the next one',
    code: '''
CCarousel(
  fraction: .8,
  loop: true,
  children: slides,
)''',
    child: CCarousel(
      semanticLabel: 'Places, again',
      fraction: .8,
      loop: true,
      children: _cards,
    ),
  ),
  Demo(
    title: 'Fixed height, with arrows',
    code: '''
CCarousel.builder(
  itemCount: photos.length,
  itemBuilder: (context, index) => PhotoCard(photos[index]),
  height: 160,
  arrows: .always,
)''',
    child: CCarousel.builder(
      semanticLabel: 'Places, one by one',
      itemCount: _slides.length,
      itemBuilder: (_, index) => _cards[index],
      height: 160,
      arrows: .always,
    ),
  ),
]);

Widget _empty(BuildContext context) => demos([
  Demo(
    title: 'No orders',
    code: '''
CEmpty(
  'No orders yet',
  description: 'They show up here as soon as someone buys something.',
  icon: const Icon(boxIcon),
  actions: [CButton('Share your shop', onPressed: share)],
)''',
    child: CCard(
      child: CEmpty(
        'No orders yet',
        description: 'They show up here as soon as someone buys something.',
        icon: DemoIcon.mail.widget,
        actions: [CButton('Share your shop', onPressed: () {})],
      ),
    ),
  ),
]);

Widget _asyncView(BuildContext context) => demos([
  const Demo(
    title: 'States',
    note: 'Switch states or press Retry to load again.',
    code: '''
CAsyncView(
  loading: loading,
  error: error,
  onRetry: reload,
  // Keeps the orders on screen while newer ones load.
  refreshing: refreshing,
  empty: orders.isEmpty ? const CEmpty('No orders yet') : null,
  skeleton: const OrdersSkeleton(),
  child: OrderList(orders),
)''',
    child: _AsyncDemo(),
  ),
]);

enum _DemoState { loading, error, empty, content, refreshing }

class _AsyncDemo extends StatefulWidget {
  const new();

  @override
  State<_AsyncDemo> createState() => _AsyncDemoState();
}

class _AsyncDemoState extends State<_AsyncDemo> {
  _DemoState _state = _DemoState.content;

  int _generation = 0;
  Future<void> _retry() async {
    final generation = ++_generation;
    setState(() => _state = _DemoState.loading);
    await Future<void>.delayed(const Duration(milliseconds: 800));
    // Another state may have been picked in the meantime.
    if (mounted && generation == _generation) {
      setState(() => _state = _DemoState.content);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CTabs<_DemoState>(
        value: _state,
        onChanged: (value) => setState(() {
          _generation++;
          _state = value;
        }),
        tabs: const [
          CTab('Content', value: _DemoState.content),
          CTab('Loading', value: _DemoState.loading),
          CTab('Error', value: _DemoState.error),
          CTab('Empty', value: _DemoState.empty),
          CTab('Refreshing', value: _DemoState.refreshing),
        ],
      ),
      CAsyncView(
        loading: _state == _DemoState.loading,
        error: _state == _DemoState.error ? "Couldn't load orders" : null,
        onRetry: _retry,
        refreshing: _state == _DemoState.refreshing,
        empty: _state == _DemoState.empty
            ? CEmpty(
                'No orders yet',
                description: 'New orders show up here as soon as they arrive.',
                icon: DemoIcon.mail.widget,
              )
            : null,
        skeleton: const Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            CSkeleton(height: 20),
            CSkeleton(height: 20),
            CSkeleton(width: 180, height: 16),
          ],
        ),
        child: CList(
          children: [
            for (final order in _orders.take(3))
              CListItem(
                order.customer,
                description: '${order.id} · ${order.status}',
                trailing: Text('\$${order.total.toStringAsFixed(2)}'),
              ),
          ],
        ),
      ),
    ],
  );
}
