import 'package:camber/src/components/checkbox.dart';
import 'package:camber/src/components/empty.dart';
import 'package:camber/src/components/skeleton.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart' show CAlign;
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CTable].
@immutable
class CTableStyle extends CStyle<CTableStyle> {
  /// Creates a partial style.
  const new({this.panel, this.header, this.row, this.cell, this.separator});

  /// The box around everything.
  final CPartStyle? panel;

  /// The row with the names of the columns.
  final CPartStyle? header;

  /// Every other row. It is `selected` while it is chosen.
  final CPartStyle? row;

  /// Each cell, also in the header. Only its padding and text are used.
  final CPartStyle? cell;

  /// The lines between rows.
  final CColor? separator;

  @override
  CTableStyle merge(CTableStyle closer) => CTableStyle(
    panel: CPartStyle.merge(panel, closer.panel),
    header: CPartStyle.merge(header, closer.header),
    row: CPartStyle.merge(row, closer.row),
    cell: CPartStyle.merge(cell, closer.cell),
    separator: closer.separator ?? separator,
  );

  @override
  List<Object?> get props => [panel, header, row, cell, separator];
}

/// One column of a [CTable].
@immutable
class CColumn<T extends Object> {
  /// Creates a column.
  const new(
    this.label, {
    required this.cell,
    this.sortBy,
    this.width,
    this.flex = 1,
    this.minWidth = 96,
    this.align = CAlign.start,
    this.maxLines = 1,
    this.headerBuilder,
  });

  /// The name of the column. Leave it empty for a column of buttons.
  final String label;

  /// Builds the cell of a row. Text gets a single line.
  final Widget Function(T row) cell;

  /// What to sort by. With it, pressing the label sorts the rows.
  final Comparable<Object?> Function(T row)? sortBy;

  /// A fixed width. By default, columns share the room.
  final double? width;

  /// The share of the room this column gets.
  final int flex;

  /// The least width when sharing. Where that is too much for all columns, the
  /// table scrolls sideways.
  final double minWidth;

  /// Where the content sits in the column.
  final CAlign align;

  /// How many lines a text can have before it is cut off. Null for all.
  final int? maxLines;

  /// Replaces the [label] in the header, for example with an icon. Give what
  /// has no text a label for screen readers.
  final WidgetBuilder? headerBuilder;
}

/// How a [CTable] is sorted.
@immutable
class CSort {
  /// Sorts by a column, counted from 0.
  const new(this.column, {this.descending = false});

  /// The index of the column.
  final int column;

  /// Whether the largest value comes first.
  final bool descending;

  @override
  bool operator ==(Object other) =>
      other is CSort &&
      other.column == column &&
      other.descending == descending;

  @override
  int get hashCode => Object.hash(column, descending);
}

/// Rows of data in columns, which can be sorted and selected.
///
/// ```dart
/// CTable<Order>(
///   rows: orders,
///   onRowPressed: open,
///   columns: [
///     CColumn('Order', cell: (order) => Text(order.id)),
///     CColumn(
///       'Total',
///       align: .end,
///       sortBy: (order) => order.total,
///       cell: (order) => Text(order.price),
///     ),
///   ],
/// )
/// ```
///
/// Write the type of a row, as above, so that Dart knows it in the columns.
///
/// With a limited height, such as in an [Expanded], the rows scroll below the
/// header and only the visible ones are built. Otherwise it is as tall as all
/// of its rows.
class CTable<T extends Object> extends StatefulWidget {
  /// Creates a table.
  const new({
    required this.rows,
    required this.columns,
    this.onRowPressed,
    this.selected,
    this.onSelected,
    this.sort,
    this.onSort,
    this.empty,
    this.loading = false,
    this.controller,
    this.style,
    super.key,
  }) : assert(
         onSelected == null || selected != null,
         'Say which rows are selected.',
       );

  /// The data, one object for each row.
  final List<T> rows;

  /// What to show of each row.
  final List<CColumn<T>> columns;

  /// Called when a row is pressed.
  final ValueChanged<T>? onRowPressed;

  /// The chosen rows.
  final Set<T>? selected;

  /// Adds checkboxes, and is called with all chosen rows.
  final ValueChanged<Set<T>>? onSelected;

  /// How the rows are sorted at first. With [onSort], how they are now.
  final CSort? sort;

  /// Called when the user wants another order, if you sort the rows yourself,
  /// for example on a server. By default the table sorts them.
  final ValueChanged<CSort?>? onSort;

  /// Shown when there are no rows, usually a [CEmpty].
  final Widget? empty;

  /// Whether the rows are on their way. Shows their outlines if there are none
  /// yet.
  final bool loading;

  /// Controls the scroll position of the rows.
  final ScrollController? controller;

  /// Changes the look of this table only.
  final CTableStyle? style;

  @override
  State<CTable<T>> createState() => _CTableState<T>();
}

class _CTableState<T extends Object> extends State<CTable<T>> {
  static const _checkWidth = 52.0;

  late CSort? _sort = widget.sort;

  @override
  void didUpdateWidget(CTable<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sort != oldWidget.sort) _sort = widget.sort;
  }

  List<T> get _rows {
    final sort = _sort;
    if (sort == null || widget.onSort != null) return widget.rows;
    final by = widget.columns.elementAtOrNull(sort.column)?.sortBy;
    if (by == null) return widget.rows;
    // Rows that are equal keep their order, also the other way around.
    final sorted = widget.rows.indexed.toList()
      ..sort((a, b) {
        final order = by(a.$2).compareTo(by(b.$2));
        if (order == 0) return a.$1.compareTo(b.$1);
        return sort.descending ? -order : order;
      });
    return [for (final (_, row) in sorted) row];
  }

  void _sortBy(int column) {
    final now = _sort;
    // Up, then down, then as they came.
    final next = now?.column != column
        ? CSort(column)
        : now!.descending
        ? null
        : CSort(column, descending: true);
    if (widget.onSort case final onSort?) return onSort(next);
    setState(() => _sort = next);
  }

  void _toggle(T row) {
    final next = {...widget.selected!};
    if (!next.remove(row)) next.add(row);
    widget.onSelected!(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CTableStyle(
        panel: const .new(
          background: .surface,
          foreground: .foreground,
          shadow: .surface,
          radius: .lg,
        ),
        header: .new(foreground: .muted, text: theme.text.sm.medium),
        row: const .new(selected: .new(background: .fill)),
        cell: .new(
          padding: .symmetric(horizontal: 16, vertical: theme.scaled(10)),
          text: theme.text.sm,
        ),
        separator: .separator,
      ),
      widget.style,
    );
    final rows = _rows;
    return CSurface(
      style: style.panel!,
      clip: true,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final widths = _widths(constraints.maxWidth);
          final total = widths.fold<double>(
            _hasChecks ? _checkWidth : 0,
            (sum, width) => sum + width,
          );
          final scrolls = constraints.hasBoundedHeight;
          final skeleton = widget.loading && rows.isEmpty;
          final line = style.separator!.or(.separator).of(context);

          Widget row(BuildContext context, int index) => _row(
            rows[index],
            widths,
            style,
            line,
            last: index == rows.length - 1,
          );

          final Widget body;
          if (skeleton) {
            body = _skeletons(widths, style, line);
          } else if (rows.isEmpty) {
            body = widget.empty ?? CEmpty(CLabels.of(context).noResults);
          } else if (scrolls) {
            body = ListView.builder(
              controller: widget.controller,
              primary: false,
              padding: EdgeInsets.zero,
              itemCount: rows.length,
              itemBuilder: row,
            );
          } else {
            body = Column(
              children: [for (var i = 0; i < rows.length; i++) row(context, i)],
            );
          }
          final table = Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _header(widths, style, rows),
              if (scrolls) Flexible(child: body) else body,
            ],
          );
          if (!constraints.hasBoundedWidth) {
            return SizedBox(width: total, child: table);
          }
          if (total <= constraints.maxWidth + .5) return table;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            primary: false,
            child: SizedBox(width: total, child: table),
          );
        },
      ),
    );
  }

  Widget _skeletons(List<double> widths, CTableStyle style, Color line) =>
      SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        primary: false,
        child: CSkeletonGroup(
          child: Column(
            children: [
              for (var i = 0; i < 5; i++)
                DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: i == 4 ? const BoxDecoration() : _line(line),
                  child: Row(
                    children: [
                      if (_hasChecks) const SizedBox(width: _checkWidth),
                      for (final (index, column) in widget.columns.indexed)
                        _cell(
                          column,
                          widths[index],
                          style.cell!,
                          CSkeleton(
                            // Not all the same, like real text.
                            width: widths[index] * (.4 + (i + index) % 3 * .1),
                            height: 14,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      );

  bool get _hasChecks => widget.onSelected != null;

  List<double> _widths(double room) {
    final columns = widget.columns;
    var left = room.isFinite ? room : 0.0;
    if (_hasChecks) left -= _checkWidth;
    for (final column in columns) {
      left -= column.width ?? 0;
    }
    // Columns that would get less than they need take that much, and the others
    // share the rest.
    final fixed = <CColumn<T>>{};
    var share = 0.0;
    while (true) {
      final sharing = columns.where(
        (column) => column.width == null && !fixed.contains(column),
      );
      final flex = sharing.fold<int>(0, (sum, column) => sum + column.flex);
      if (flex == 0) break;
      share = left / flex;
      final small = sharing
          .where((column) => column.flex * share < column.minWidth)
          .toList();
      if (small.isEmpty) break;
      for (final column in small) {
        fixed.add(column);
        left -= column.minWidth;
      }
    }
    return [
      for (final column in columns)
        column.width ??
            (fixed.contains(column) ? column.minWidth : column.flex * share),
    ];
  }

  Widget _cell(CColumn<T> column, double width, CPartStyle cell, Widget child) {
    return SizedBox(
      width: width,
      child: Padding(
        padding: cell.padding ?? EdgeInsets.zero,
        child: Align(
          alignment: switch (column.align) {
            CAlign.start => AlignmentDirectional.centerStart,
            CAlign.center => Alignment.center,
            CAlign.end => AlignmentDirectional.centerEnd,
          },
          heightFactor: 1,
          child: DefaultTextStyle.merge(
            maxLines: column.maxLines,
            overflow: TextOverflow.ellipsis,
            textAlign: switch (column.align) {
              CAlign.start => null,
              CAlign.center => TextAlign.center,
              CAlign.end => TextAlign.end,
            },
            child: child,
          ),
        ),
      ),
    );
  }

  Widget _header(List<double> widths, CTableStyle style, List<T> rows) {
    final selected = widget.selected ?? const {};
    final some = rows.any(selected.contains);
    final all = some && rows.every(selected.contains);
    return CSurface(
      style: style.header!,
      child: DecoratedBox(
        decoration: _line(style.separator!.or(.separator).of(context)),
        child: Row(
          children: [
            if (_hasChecks)
              SizedBox(
                width: _checkWidth,
                child: Center(
                  child: CCheckbox(
                    value: all ? true : (some ? null : false),
                    semanticLabel: CLabels.of(context).selectAll,
                    onChanged: rows.isEmpty
                        ? null
                        : (_) => widget.onSelected!(
                            all
                                ? selected.difference(rows.toSet())
                                : {...selected, ...rows},
                          ),
                  ),
                ),
              ),
            for (final (index, column) in widget.columns.indexed)
              _cell(
                column,
                widths[index],
                style.cell!,
                column.sortBy == null
                    ? _title(column)
                    : _SortLabel(
                        label: _title(column),
                        ink: style.header!.foreground,
                        atEnd: column.align == .end,
                        // Null while sorted by something else.
                        descending: _sort?.column == index
                            ? _sort!.descending
                            : null,
                        onPressed: () => _sortBy(index),
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _title(CColumn<T> column) => column.headerBuilder == null
      ? Text(column.label)
      : Builder(builder: column.headerBuilder!);

  Widget _row(
    T row,
    List<double> widths,
    CTableStyle style,
    Color line, {
    required bool last,
  }) {
    final selected = widget.selected?.contains(row) ?? false;
    final cells = DefaultTextStyle.merge(
      style: style.cell!.text,
      child: Row(
        children: [
          if (_hasChecks)
            SizedBox(
              width: _checkWidth,
              child: Center(
                child: CCheckbox(
                  value: selected,
                  semanticLabel: CLabels.of(context).select,
                  onChanged: (_) => _toggle(row),
                ),
              ),
            ),
          for (final (index, column) in widget.columns.indexed)
            _cell(column, widths[index], style.cell!, column.cell(row)),
        ],
      ),
    );
    Widget box(CPressState state) => DecoratedBox(
      position: DecorationPosition.foreground,
      decoration: last ? const BoxDecoration() : _line(line),
      child: CSurface(style: style.row!, state: state, child: cells),
    );
    final onPressed = widget.onRowPressed;
    if (onPressed == null) {
      return box(CPressState(selected: selected ? 1 : 0));
    }
    return CPressable(
      key: ObjectKey(row),
      selected: selected,
      pressedScale: 1,
      onPressed: () => onPressed(row),
      builder: (context, state) => box(state),
    );
  }

  static BoxDecoration _line(Color color) => BoxDecoration(
    border: Border(bottom: BorderSide(color: color, width: 0)),
  );
}

class _SortLabel extends StatelessWidget {
  const new({
    required this.label,
    required this.ink,
    required this.atEnd,
    required this.descending,
    required this.onPressed,
  });

  final Widget label;
  final CColor? ink;

  /// Whether the label ends where the cells end, with the arrow before it.
  final bool atEnd;
  final bool? descending;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CPressable(
    onPressed: onPressed,
    builder: (context, state) {
      final arrow = Opacity(
        opacity: descending == null ? state.hover.clamp(0, .5) : 1,
        child: CSpringBuilder(
          target: (descending ?? false) ? 0 : 1,
          builder: (context, value, child) =>
              Transform.rotate(angle: value * 3.1416, child: child),
          child: const GlyphIcon(Glyph.chevron, size: 14),
        ),
      );
      final labels = CLabels.of(context);
      return Semantics(
        value: switch (descending) {
          null => null,
          true => labels.sortedDescending,
          false => labels.sortedAscending,
        },
        child: CSurface(
          style: .new(
            radius: .xs,
            foreground: descending == null ? ink ?? .muted : .foreground,
            hovered: const .new(
              background: .transparent,
              foreground: .foreground,
            ),
          ),
          state: state,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              if (atEnd) arrow,
              Flexible(child: label),
              if (!atEnd) arrow,
            ],
          ),
        ),
      );
    },
  );
}
