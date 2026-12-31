// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef Metric = ({String name, String value, String change, bool good});
typedef Order = ({String id, String customer, bool paid, double total});

/// Numbers at a glance, and the latest orders below them.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.metrics,
    required this.orders,
    required this.onOrderPressed,
    required this.onRefresh,
    super.key,
  });

  final List<Metric> metrics;
  final List<Order> orders;
  final ValueChanged<Order> onOrderPressed;
  final Future<void> Function() onRefresh;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _unpaidOnly = false;

  @override
  Widget build(BuildContext context) => CScaffold(
    title: 'Overview',
    onRefresh: widget.onRefresh,
    style: const CScaffoldStyle(maxWidth: 1000),
    children: [
      LayoutBuilder(
        builder: (context, constraints) {
          final columns = constraints.maxWidth < 560 ? 2 : 4;
          final width = (constraints.maxWidth - 12 * (columns - 1)) / columns;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final metric in widget.metrics)
                SizedBox(width: width, child: _MetricCard(metric)),
            ],
          );
        },
      ),
      CTabs(
        value: _unpaidOnly,
        onChanged: (value) => setState(() => _unpaidOnly = value),
        tabs: [
          const CTab('All orders', value: false),
          CTab(
            'Unpaid',
            value: true,
            badge: widget.orders.where((order) => !order.paid).length,
          ),
        ],
      ),
      CTable<Order>(
        rows: [
          for (final order in widget.orders)
            if (!_unpaidOnly || !order.paid) order,
        ],
        onRowPressed: widget.onOrderPressed,
        empty: const CEmpty(
          'No orders here',
          description: 'New orders show up as soon as they come in.',
        ),
        columns: [
          CColumn(
            'Customer',
            flex: 2,
            sortBy: (order) => order.customer,
            cell: (order) => Text(order.customer),
          ),
          CColumn(
            'Status',
            cell: (order) => CChip(
              order.paid ? 'Paid' : 'Open',
              color: order.paid ? .success : .warning,
            ),
          ),
          CColumn(
            'Total',
            align: .end,
            sortBy: (order) => order.total,
            cell: (order) => Text('\$${order.total.toStringAsFixed(2)}'),
          ),
        ],
      ),
    ],
  );
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(this.metric);

  final Metric metric;

  @override
  Widget build(BuildContext context) => CCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          metric.name,
          style: context.text.sm.copyWith(color: context.colors.muted),
        ),
        Text(metric.value, style: context.text.xl),
        Text(
          metric.change,
          style: context.text.sm.copyWith(
            color: metric.good ? context.colors.success : context.colors.danger,
          ),
        ),
      ],
    ),
  );
}
