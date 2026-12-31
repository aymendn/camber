// Written for copying into other apps, whose Dart may be older.
// ignore_for_file: unnecessary_type_name_in_constructor

import 'dart:async';

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

typedef SearchEntry = ({
  String id,
  String title,
  String subtitle,
  String category,
  String badge,
});

typedef SearchPage = ({List<SearchEntry> items, bool hasMore});

/// Search, category filter, skeleton loading, and guarded infinite scroll.
class PaginatedSearchScreen extends StatefulWidget {
  const PaginatedSearchScreen({
    required this.title,
    required this.categories,
    required this.onLoad,
    required this.onItemPressed,
    super.key,
  });

  final String title;
  final List<COption<String>> categories;
  final Future<SearchPage> Function(String query, String? category, int page)
  onLoad;
  final ValueChanged<SearchEntry> onItemPressed;

  @override
  State<PaginatedSearchScreen> createState() => _PaginatedSearchScreenState();
}

class _PaginatedSearchScreenState extends State<PaginatedSearchScreen> {
  final List<SearchEntry> _items = [];
  String _query = '';
  String? _category;
  int _page = 0;
  int _generation = 0;
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;
  String? _error;
  String? _loadMoreError;

  @override
  void initState() {
    super.initState();
    unawaited(_reload());
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    setState(() {
      _loading = true;
      _loadingMore = false;
      _error = null;
      _loadMoreError = null;
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    try {
      final result = await widget.onLoad(_query, _category, 0);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items
          ..clear()
          ..addAll(result.items);
        _page = 1;
        _hasMore = result.hasMore;
        _loading = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loading = false;
        _error = 'Could not load results.';
      });
    }
  }

  Future<void> _loadMore() async {
    if (_loading || _loadingMore || !_hasMore) return;
    final generation = _generation;
    setState(() {
      _loadingMore = true;
      _loadMoreError = null;
    });
    try {
      final result = await widget.onLoad(_query, _category, _page);
      if (!mounted || generation != _generation) return;
      setState(() {
        _items.addAll(result.items);
        _page++;
        _hasMore = result.hasMore;
        _loadingMore = false;
      });
    } on Object {
      if (!mounted || generation != _generation) return;
      setState(() {
        _loadingMore = false;
        _loadMoreError = 'Could not load more items.';
      });
    }
  }

  void _search(String value) {
    _query = value;
    unawaited(_reload());
  }

  void _selectCategory(String? value) {
    _category = value;
    unawaited(_reload());
  }

  @override
  Widget build(BuildContext context) => CScaffold.list(
    title: widget.title,
    style: const CScaffoldStyle(maxWidth: 720),
    onRefresh: _reload,
    header: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CTextField.search(placeholder: 'Search', onChanged: _search),
        CChipGroup<String>(
          value: _category,
          options: widget.categories,
          layout: .scroll,
          onChanged: _selectCategory,
          onCleared: () => _selectCategory(null),
        ),
      ],
    ),
    itemCount: _items.length,
    itemBuilder: (context, index) {
      final item = _items[index];
      return CCard(
        onPressed: () => widget.onItemPressed(item),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(item.title, style: context.text.base.semibold),
                  Text(
                    item.subtitle,
                    style: context.text.sm.copyWith(
                      color: context.colors.muted,
                    ),
                  ),
                ],
              ),
            ),
            CChip(item.badge, size: .sm),
          ],
        ),
      );
    },
    empty: CAsyncView(
      loading: _loading,
      error: _error,
      onRetry: _reload,
      empty: const CEmpty(
        'No results',
        description: 'Try another search or clear the filter.',
      ),
      skeleton: const Column(
        spacing: 12,
        children: [_ResultSkeleton(), _ResultSkeleton(), _ResultSkeleton()],
      ),
      child: const SizedBox.shrink(),
    ),
    onLoadMore: _items.isEmpty ? null : _loadMore,
    hasMore: _hasMore && _loadMoreError == null,
    listFooter: _loadMoreError != null
        ? CAlert(
            _loadMoreError!,
            variant: .soft,
            color: .danger,
            trailing: CButton(
              'Retry',
              size: .sm,
              color: .danger,
              onPressed: _loadMore,
            ),
          )
        : _loadingMore
        ? const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CSpinner(size: .sm)),
          )
        : null,
  );
}

class _ResultSkeleton extends StatelessWidget {
  const _ResultSkeleton();

  @override
  Widget build(BuildContext context) => const CCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        CSkeleton(width: 160, height: 16),
        CSkeleton(width: 240, height: 13),
      ],
    ),
  );
}
