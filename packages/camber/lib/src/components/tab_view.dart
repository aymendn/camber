import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The content below a `CTabs`. Swiping sideways goes to the next tab.
///
/// ```dart
/// CTabs(value: tab, onChanged: select, tabs: tabs),
/// Expanded(
///   child: CTabView(
///     value: tab,
///     onChanged: select,
///     children: const {'photos': Photos(), 'albums': Albums()},
///   ),
/// ),
/// ```
///
/// Every view keeps its state and scroll position, and is built when it is
/// first shown. The view fills the height it is given, so put it in an
/// [Expanded] or a [SizedBox] when it is in a column.
class CTabView<T extends Object> extends StatefulWidget {
  /// Creates the views.
  const new({
    required this.value,
    required this.onChanged,
    required this.children,
    this.swipeable = true,
    super.key,
  });

  /// The visible view.
  final T value;

  /// Called when the user swipes to another view.
  final ValueChanged<T> onChanged;

  /// The view of each tab, in the same order as the tabs.
  final Map<T, Widget> children;

  /// Whether swiping changes the view. Turn it off for content that is dragged
  /// itself, such as a map.
  final bool swipeable;

  @override
  State<CTabView<T>> createState() => _CTabViewState<T>();
}

class _CTabViewState<T extends Object> extends State<CTabView<T>> {
  late final _pages = PageController(initialPage: _index);
  final Map<T, GlobalKey> _keys = {};

  /// The view the page view rests at, or is heading to.
  late int _shown;

  /// Two views that trade places while moving past the ones in between.
  (int, int)? _swapped;
  int _move = 0;

  /// Whether it moves by itself, and not because of a finger.
  bool _moving = false;

  int get _index {
    final index = widget.children.keys.toList().indexOf(widget.value);
    assert(index >= 0, 'There is no view for ${widget.value}.');
    return index < 0 ? 0 : index;
  }

  @override
  void initState() {
    super.initState();
    _shown = _index;
  }

  @override
  void didUpdateWidget(CTabView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_index != _shown) unawaited(_goTo(_index));
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Future<void> _goTo(int target) async {
    final move = ++_move;
    final from = _shown;
    _shown = target;
    if (!_pages.hasClients) return;
    final movement = CSpring.move.resolve(motionOf(context));
    if (movement.ms == 0 || MediaQuery.disableAnimationsOf(context)) {
      _swapped = null;
      _moving = true;
      _pages.jumpToPage(target);
      _moving = false;
      return;
    }
    _moving = true;
    if ((target - from).abs() > 1) {
      // Straight to the neighbor, without showing what is in between.
      final near = target > from ? target - 1 : target + 1;
      _swapped = (from, near);
      _pages.jumpToPage(near);
    }
    await _pages.animateToPage(
      target,
      duration: Duration(milliseconds: movement.ms),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || move != _move) return;
    _moving = false;
    if (_swapped != null) setState(() => _swapped = null);
  }

  bool _settled(ScrollEndNotification notification) {
    if (_moving || notification.depth != 0 || _pages.page == null) {
      return false;
    }
    final page = _pages.page!.round();
    if (page == _shown || (_pages.page! - page).abs() > .01) return false;
    _shown = page;
    final value = widget.children.keys.elementAt(page);
    widget.onChanged(value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Whoever owns the value may have said no.
      if (mounted && _index != _shown) unawaited(_goTo(_index));
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final views = widget.children.entries.toList();
    int place(int index) => switch (_swapped) {
      (final a, final b) when index == a => b,
      (final a, final b) when index == b => a,
      _ => index,
    };
    return NotificationListener<ScrollEndNotification>(
      onNotification: _settled,
      child: PageView.builder(
        controller: _pages,
        physics: widget.swipeable ? null : const NeverScrollableScrollPhysics(),
        itemCount: views.length,
        itemBuilder: (context, index) {
          final MapEntry(:key, :value) = views[place(index)];
          return _Kept(
            key: _keys.putIfAbsent(key, GlobalKey.new),
            child: value,
          );
        },
      ),
    );
  }
}

/// Stays alive while another view is visible.
class _Kept extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<_Kept> createState() => _KeptState();
}

class _KeptState extends State<_Kept> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
