import 'dart:async';
import 'dart:math' as math;

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/colors.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/toast_stack.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

/// Which edge toasts come from.
enum CToastPosition {
  /// Below the status bar.
  top,

  /// Above the home indicator or keyboard.
  bottom,
}

/// The look of a [CToast].
@immutable
class CToastStyle extends CStyle<CToastStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.radius,
    this.padding,
    this.shadows,
  });

  /// The fill.
  final Color? background;

  /// The icon and title.
  final Color? foreground;

  /// The corner radius.
  final double? radius;

  /// The space around the content.
  final EdgeInsetsGeometry? padding;

  /// The elevation.
  final List<BoxShadow>? shadows;

  @override
  CToastStyle merge(CToastStyle? other) => other == null
      ? this
      : CToastStyle(
          background: other.background ?? background,
          foreground: other.foreground ?? foreground,
          radius: other.radius ?? radius,
          padding: other.padding ?? padding,
          shadows: other.shadows ?? shadows,
        );

  @override
  List<Object?> get props => [
    background,
    foreground,
    radius,
    padding,
    ...?shadows,
  ];
}

/// Shows a short message on top of everything, for a few seconds.
///
/// New toasts stack in front of older ones. They stay when the user goes to
/// another page, and can be swiped away.
///
/// ```dart
/// showCToast(
///   context: context,
///   toast: const CToast(color: .success, title: Text('Link copied')),
/// );
/// ```
///
/// Keep the result to change or close it later, for example when something has
/// finished:
///
/// ```dart
/// final toast = showCToast(
///   context: context,
///   duration: null,
///   toast: const CToast(loading: true, title: Text('Uploading…')),
/// );
/// await upload();
/// toast.update(const CToast(color: .success, title: Text('Uploaded')));
/// ```
///
/// Outside of a widget, use the context of your navigator:
/// `navigatorKey.currentContext!`.
///
/// With a [duration] of null, it stays until it is closed. So does one with an
/// action while a screen reader is on.
CToastEntry showCToast({
  required BuildContext context,
  required Widget toast,
  Duration? duration = const Duration(seconds: 4),
  CToastPosition position = CToastPosition.top,
  bool dismissible = true,
}) {
  final navigator = Navigator.of(context, rootNavigator: true);
  final entry = CToastEntry._(
    toast,
    duration,
    dismissible: dismissible,
    themes: InheritedTheme.capture(from: context, to: navigator.context),
  );
  _Toaster.of(navigator.overlay!, position).add(entry);
  return entry;
}

/// A toast on screen, from [showCToast].
class CToastEntry {
  new _(
    this._toast,
    this._duration, {
    required this._dismissible,
    required this._themes,
  });

  Widget _toast;
  Duration? _duration;
  final bool _dismissible;
  final CapturedThemes _themes;
  final _closed = Completer<void>();
  _Toaster? _toaster;

  /// The entry of the toast around [context], for closing it from an action.
  static CToastEntry of(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<_ToastScope>();
    if (scope != null) return scope.entry;
    throw FlutterError(
      'There is no toast around this widget.\n'
      'Use a context from inside of the toast, for example with a Builder.',
    );
  }

  /// Whether the toast is still there. False as soon as it starts closing.
  bool get isOpen => _toaster != null;

  /// Completes when the toast closes, for whatever reason.
  Future<void> get closed => _closed.future;

  /// Shows something else in the same toast, for another [duration].
  void update(Widget toast, {Duration? duration = const Duration(seconds: 4)}) {
    _toast = toast;
    _duration = duration;
    _toaster?.changed(this);
  }

  /// Closes the toast.
  void close() => _close(0);

  void _close(double velocity) {
    final toaster = _toaster;
    if (toaster == null) return;
    _toaster = null;
    _closed.complete();
    toaster.closing(this, velocity);
  }
}

class _ToastScope extends InheritedWidget {
  const new({required this.entry, required super.child});

  final CToastEntry entry;

  @override
  bool updateShouldNotify(_ToastScope oldWidget) => entry != oldWidget.entry;
}

/// All toasts at one edge of an overlay.
class _Toaster {
  factory of(OverlayState overlay, CToastPosition position) =>
      (_all[overlay] ??= {}).putIfAbsent(
        position,
        () => _Toaster._(overlay, position),
      );

  new _(this.overlay, this.position);

  static final _all = Expando<Map<CToastPosition, _Toaster>>();

  final OverlayState overlay;
  final CToastPosition position;

  /// From the oldest to the newest, without the ones that are closing.
  final List<CToastEntry> entries = [];
  OverlayEntry? _layer;
  _ToasterViewState? _view;

  void add(CToastEntry entry) {
    entry._toaster = this;
    entries.add(entry);
    _view?.add(entry);
    if (_layer == null) {
      // Routes pushed from now on go below it.
      overlay.insert(
        _layer = OverlayEntry(
          builder: (context) => _ToasterView(toaster: this),
        ),
      );
    }
  }

  void changed(CToastEntry entry) => _view?.changed(entry);

  void closing(CToastEntry entry, double velocity) {
    entries.remove(entry);
    _view?.close(entry, velocity);
  }

  void empty() {
    _layer?.remove();
    _layer?.dispose();
    _layer = null;
  }
}

class _ToasterView extends StatefulWidget {
  const new({required this.toaster});

  final _Toaster toaster;

  @override
  State<_ToasterView> createState() => _ToasterViewState();
}

class _ToasterViewState extends State<_ToasterView>
    with TickerProviderStateMixin {
  late final _Toaster _toaster = widget.toaster;
  late final _expanded = AnimationController.unbounded(vsync: this);

  /// Everything on screen, including the ones that are closing.
  final Map<CToastEntry, ToastMotion> _motions = {};
  final Map<CToastEntry, Timer> _timers = {};
  Timer? _leaving;
  bool _held = false;
  bool _hovered = false;

  bool get _top => _toaster.position == CToastPosition.top;

  @override
  void initState() {
    super.initState();
    _toaster._view = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    for (final entry in _toaster.entries) {
      if (!_motions.containsKey(entry)) _enter(entry);
    }
  }

  @override
  void dispose() {
    _toaster._view = null;
    // Only when the app itself goes away with toasts on screen.
    for (final entry in _toaster.entries) {
      entry
        .._toaster = null
        .._closed.complete();
    }
    _toaster.entries.clear();
    _leaving?.cancel();
    for (final timer in _timers.values) {
      timer.cancel();
    }
    for (final motion in _motions.values) {
      motion.dispose();
    }
    _expanded.dispose();
    super.dispose();
  }

  void _enter(CToastEntry entry) {
    _motions[entry] = ToastMotion(vsync: this)..show(context);
    _arrange();
    _startTimer(entry);
  }

  void add(CToastEntry entry) => setState(() => _enter(entry));

  void changed(CToastEntry entry) => setState(() => _startTimer(entry));

  void close(CToastEntry entry, double velocity) {
    _timers.remove(entry)?.cancel();
    final motion = _motions[entry];
    if (motion == null) return;
    _arrange();
    setState(() {});
    motion.hide(context, velocity, () {
      if (!mounted) return;
      setState(() => _motions.remove(entry));
      motion.dispose();
      if (_motions.isEmpty) _toaster.empty();
    });
  }

  /// Moves every toast to its place in the stack.
  void _arrange() {
    final entries = _toaster.entries;
    for (final (index, entry) in entries.indexed) {
      _motions[entry]?.moveTo(context, entries.length - 1 - index);
    }
  }

  void _startTimer(CToastEntry entry) {
    _timers.remove(entry)?.cancel();
    final duration = entry._duration;
    final toast = entry._toast;
    if (duration == null ||
        _held ||
        !entry.isOpen ||
        toast is CToast &&
            toast.action != null &&
            MediaQuery.accessibleNavigationOf(context)) {
      return;
    }
    _timers[entry] = Timer(duration, entry.close);
  }

  /// Keeps all toasts on screen while the user is busy with one.
  void _hold({required bool held}) {
    if (_held == held) return;
    _held = held;
    _toaster.entries.forEach(_startTimer);
  }

  void _hover({required bool inside}) {
    _leaving?.cancel();
    _hovered = inside;
    if (inside) {
      _hold(held: true);
      expandToasts(context, _expanded, 1);
      return;
    }
    // Crossing the gap between two toasts isn't leaving.
    _leaving = Timer(const Duration(milliseconds: 150), () {
      _hold(held: false);
      expandToasts(context, _expanded, 0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ToastStack(
      expanded: _expanded,
      motions: _motions.values.toList(),
      top: _top,
      insets: EdgeInsets.fromLTRB(
        media.padding.left + 12,
        media.padding.top + 8,
        media.padding.right + 12,
        math.max(media.padding.bottom, media.viewInsets.bottom) + 12,
      ),
      children: [
        for (final MapEntry(key: entry, value: motion) in _motions.entries)
          KeyedSubtree(key: ObjectKey(entry), child: _item(entry, motion)),
      ],
    );
  }

  Widget _item(CToastEntry entry, ToastMotion motion) {
    final themed = entry._themes.wrap(
      _ToastScope(entry: entry, child: entry._toast),
    );
    return IgnorePointer(
      ignoring: !entry.isOpen,
      child: MouseRegion(
        onEnter: (_) => _hover(inside: true),
        onExit: (_) => _hover(inside: false),
        child: Semantics(
          container: true,
          liveRegion: true,
          onDismiss: entry._dismissible ? entry.close : null,
          child: entry._dismissible
              ? _swipeable(entry, motion, themed)
              : themed,
        ),
      ),
    );
  }

  Widget _swipeable(CToastEntry entry, ToastMotion motion, Widget child) {
    final towardsEdge = _top ? -1 : 1;
    void letGo(double velocity) {
      if (motion.shouldClose(velocity)) {
        entry._close(velocity);
      } else {
        motion.dragBack(context);
      }
      _hold(held: _hovered);
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onVerticalDragStart: (_) => _hold(held: true),
      onVerticalDragUpdate: (details) =>
          motion.dragBy(details.primaryDelta! * towardsEdge),
      onVerticalDragEnd: (details) =>
          letGo(details.primaryVelocity! * towardsEdge),
      child: child,
    );
  }
}

/// The content of a toast. Show it with [showCToast].
class CToast extends StatelessWidget {
  /// Creates a toast.
  const new({
    required this.title,
    this.description,
    this.color = CColor.neutral,
    this.icon,
    this.loading = false,
    this.action,
    this.closeButton = false,
    this.closeLabel = 'Close',
    this.style,
    super.key,
  });

  /// The main message. A few words are enough.
  final Widget title;

  /// More detail.
  final Widget? description;

  /// The meaning of the message.
  final CColor color;

  /// Replaces the default icon. Neutral toasts have none by default.
  final Widget? icon;

  /// Whether to show a spinner instead of an icon.
  final bool loading;

  /// Shown at the end, usually a small button.
  final Widget? action;

  /// Whether to show a button that closes the toast.
  final bool closeButton;

  /// Read by screen readers for the close button.
  final String closeLabel;

  /// Changes the look of this toast only.
  final CToastStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final style = theme.resolveStyle(
      CToastStyle(
        background: colors.overlay,
        foreground: colors.tone(color).softForeground,
        radius: theme.radii.xl,
        padding: const EdgeInsets.all(16),
        shadows: theme.shadows.overlay,
      ),
      when: [color],
      style: this.style,
    );
    final description = this.description;
    final action = this.action;
    final radius = math.max<double>(0, style.radius!);
    final icon = loading
        ? const CSpinner(size: CSize.sm)
        : this.icon ??
              switch (color) {
                CColor.neutral => null,
                CColor.accent => const GlyphIcon(Glyph.info),
                CColor.success => const GlyphIcon(Glyph.check),
                CColor.warning || CColor.danger => const GlyphIcon(Glyph.alert),
              };

    return DecoratedBox(
      decoration: boxShape(
        radius: radius,
        color: style.background,
        shadows: style.shadows,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(radius),
        // Behind another toast, there may be less room than it needs.
        child: OverflowBox(
          alignment: Alignment.topCenter,
          minHeight: 0,
          maxHeight: double.infinity,
          fit: OverflowBoxFit.deferToChild,
          child: ToastContent(
            child: Padding(
              padding: style.padding!,
              child: Row(
                crossAxisAlignment: description == null
                    ? CrossAxisAlignment.center
                    : CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  if (icon != null)
                    SizedBox(
                      height: 24,
                      width: 20,
                      child: IconTheme.merge(
                        data: IconThemeData(color: style.foreground, size: 20),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (child, animation) =>
                              FadeTransition(
                                opacity: animation,
                                child: ScaleTransition(
                                  scale: Tween<double>(
                                    begin: .6,
                                    end: 1,
                                  ).animate(animation),
                                  child: child,
                                ),
                              ),
                          child: Center(
                            key: ValueKey((loading, color)),
                            child: icon,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        DefaultTextStyle(
                          style: theme.typography.base.medium.copyWith(
                            color: style.foreground,
                          ),
                          child: title,
                        ),
                        if (description != null)
                          DefaultTextStyle(
                            style: theme.typography.sm.copyWith(
                              color: colors.muted,
                            ),
                            child: description,
                          ),
                      ],
                    ),
                  ),
                  ?action,
                  if (closeButton)
                    CButton.icon(
                      variant: CButtonVariant.ghost,
                      semanticLabel: closeLabel,
                      style: CButtonStyle(
                        height: 32,
                        radius: 16,
                        iconSize: 18,
                        foreground: colors.muted,
                      ),
                      icon: const GlyphIcon(Glyph.close),
                      onPressed: () => CToastEntry.of(context).close(),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
