// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef SelectableEntry = ({
  String id,
  String title,
  String detail,
  String group,
});

/// A list with a contextual selection bar and async bulk deletion.
class SelectionListScreen extends StatefulWidget {
  const SelectionListScreen({
    required this.title,
    required this.items,
    required this.onDelete,
    required this.onItemPressed,
    super.key,
  });

  final String title;
  final List<SelectableEntry> items;
  final Future<void> Function(Set<String> ids) onDelete;
  final ValueChanged<SelectableEntry> onItemPressed;

  @override
  State<SelectionListScreen> createState() => _SelectionListScreenState();
}

class _SelectionListScreenState extends State<SelectionListScreen> {
  final Set<String> _selected = {};

  bool get _selecting => _selected.isNotEmpty;

  bool get _allSelected =>
      widget.items.isNotEmpty && _selected.length == widget.items.length;

  void _toggle(String id) => setState(() {
    if (!_selected.remove(id)) _selected.add(id);
  });

  void _selectAll() => setState(() {
    _selected
      ..clear()
      ..addAll(widget.items.map((item) => item.id));
  });

  void _clear() => setState(_selected.clear);

  Future<void> _confirmDelete() async {
    final ids = Set<String>.of(_selected);
    final count = ids.length;
    final deleted = await CDialog.confirm(
      context,
      title: count == 1 ? 'Delete 1 item?' : 'Delete $count items?',
      description: 'Removed entries cannot be recovered.',
      confirm: 'Delete',
      color: .danger,
      onConfirm: () => widget.onDelete(ids),
    );
    if (!deleted || !mounted) return;
    setState(() => _selected.removeAll(ids));
    CToast.show(
      context,
      count == 1 ? 'Deleted 1 item' : 'Deleted $count items',
      variant: .soft,
      color: .success,
    );
  }

  @override
  Widget build(BuildContext context) => CScaffold.list(
    style: const CScaffoldStyle(maxWidth: 760),
    appBar: _selecting
        ? CAppBar(
            '${_selected.length} selected',
            size: .compact,
            leading: CButton(
              'Done',
              variant: .ghost,
              size: .sm,
              onPressed: _clear,
            ),
            actions: [
              CButton(
                _allSelected ? 'None' : 'All',
                variant: .ghost,
                size: .sm,
                onPressed: _allSelected ? _clear : _selectAll,
              ),
              CButton(
                'Delete',
                variant: .soft,
                size: .sm,
                color: .danger,
                onPressed: _confirmDelete,
              ),
            ],
          )
        : CAppBar(
            widget.title,
            actions: [
              if (widget.items.isNotEmpty)
                CButton(
                  'Select',
                  variant: .ghost,
                  size: .sm,
                  onPressed: _selectAll,
                ),
            ],
          ),
    spacing: 4,
    itemCount: widget.items.length,
    itemBuilder: (context, index) {
      final item = widget.items[index];
      final selected = _selected.contains(item.id);
      return CListItem(
        item.title,
        description: item.detail,
        selected: selected,
        leading: CCheckbox(
          semanticLabel: 'Select ${item.title}',
          value: selected,
          onChanged: (_) => _toggle(item.id),
        ),
        trailing: CChip(item.group, size: .sm),
        onPressed: () {
          if (_selecting) {
            _toggle(item.id);
          } else {
            widget.onItemPressed(item);
          }
        },
      );
    },
    empty: const CEmpty(
      'All clear',
      description: 'Items you add will appear here.',
    ),
  );
}
