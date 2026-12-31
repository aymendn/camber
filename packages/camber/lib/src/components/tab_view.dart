import 'dart:async';

import 'package:camber/src/foundation/motion.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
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
    required this.children,
    this.onChanged,
    this.swipeable = true,
    super.key,
  }) : assert(
         onChanged != null || !swipeable,
         'Swiping needs an onChanged. Otherwise set swipeable to false.',
       );

  /// The visible view.
  final T value;

  /// Called when the user swipes to another view. Only needed while
  /// [swipeable].
  final ValueChanged<T>? onChanged;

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
    final old = oldWidget.children.keys.toList();
    final now = widget.children.keys.toList();
    if (!listEquals(old, now)) {
      _reorder(old, now);
      if (_index != _shown) {
        // The new views have to be there before going to one of them.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _index != _shown) unawaited(_goTo(_index));
        });
      }
    } else if (_index != _shown) {
      unawaited(_goTo(_index));
    }
  }

  /// Stays at the same view when others come or go before it.
  void _reorder(List<T> old, List<T> now) {
    _move++;
    _moving = false;
    _swapped = null;
    _keys.removeWhere((value, _) => !now.contains(value));
    final at = _shown < old.length ? now.indexOf(old[_shown]) : -1;
    _shown = at < 0 ? _index : at;
    if (!_pages.hasClients) return;
    final position = _pages.position;
    if (position is ScrollPositionWithSingleContext) position.goIdle();
    if (position.hasViewportDimension) {
      position.correctPixels(_shown * position.viewportDimension);
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  /// The view on a page, which is another one while two trade places.
  int _place(int index) => switch (_swapped) {
    (final a, final b) when index == a => b,
    (final a, final b) when index == b => a,
    _ => index,
  };

  Future<void> _goTo(int target) async {
    final move = ++_move;
    _shown = target;
    if (!_pages.hasClients) return;
    final page = (_pages.page ?? target).round();
    final visible = _place(page);
    final movement = CSpring.move.resolve(motionOf(context));
    if (movement.ms == 0 || stillOf(context)) {
      setState(() => _swapped = null);
      _jump(target);
      _moving = false;
      return;
    }
    (int, int)? swapped;
    var from = page;
    if ((target - visible).abs() > 1) {
      // Straight to the neighbor, without showing what is in between.
      from = target > visible ? target - 1 : target + 1;
      swapped = (visible, from);
    } else if (_swapped != null) {
      from = visible;
    }
    if (swapped != _swapped) setState(() => _swapped = swapped);
    if (from != page) _jump(from);
    _moving = true;
    await _pages.animateToPage(
      target,
      duration: Duration(milliseconds: movement.ms),
      curve: Curves.easeOutCubic,
    );
    if (!mounted || move != _move) return;
    _moving = false;
    if (_swapped != null) setState(() => _swapped = null);
  }

  void _jump(int page) {
    _moving = true;
    _pages.jumpToPage(page);
  }

  bool _settled(ScrollEndNotification notification) {
    if (_moving || notification.depth != 0 || _pages.page == null) {
      return false;
    }
    final page = _pages.page!.round();
    if (page == _shown || (_pages.page! - page).abs() > .01) return false;
    _shown = page;
    final value = widget.children.keys.elementAt(page);
    widget.onChanged?.call(value);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Whoever owns the value may have said no.
      if (mounted && _index != _shown) unawaited(_goTo(_index));
    });
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final views = widget.children.entries.toList();
    return NotificationListener<ScrollEndNotification>(
      onNotification: _settled,
      child: PageView.builder(
        controller: _pages,
        physics: widget.swipeable ? null : const NeverScrollableScrollPhysics(),
        // A mouse can drag this one, but not what is in it.
        scrollBehavior: ScrollConfiguration.of(context).copyWith(
          scrollbars: false,
          dragDevices: {...PointerDeviceKind.values},
        ),
        // Views that moved keep their state.
        findChildIndexCallback: (key) {
          final index = views.indexWhere((view) => _keys[view.key] == key);
          return index < 0 ? null : _place(index);
        },
        itemCount: views.length,
        itemBuilder: (context, index) {
          final MapEntry(:key, :value) = views[_place(index)];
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
