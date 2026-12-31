import 'dart:async';
import 'dart:math' as math;
import 'dart:ui';

import 'package:camber/src/components/button.dart';
import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/popup.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/primitives/toast_stack.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/rendering.dart' show OverflowBoxFit;
import 'package:flutter/widgets.dart';

/// How a [CToast] is filled.
enum CToastVariant {
  /// Raised on the overlay surface, with a colored icon and title.
  surface,

  /// Tinted with its color, for stronger status recognition.
  soft,
}

/// The look of a [CToast].
@immutable
class CToastStyle extends CStyle<CToastStyle> {
  /// Creates a partial style.
  const new({
    this.variant,
    this.panel,
    this.title,
    this.description,
    this.action,
    this.maxWidth,
    this.maxToasts,
  }) : assert(maxToasts == null || maxToasts >= 1, 'Allow at least one toast.');

  /// The default fill style of toasts in this theme.
  final CToastVariant? variant;

  /// The toast itself. Its foreground is the color of the icon and title.
  final CPartStyle? panel;

  /// The font of the title.
  final TextStyle? title;

  /// The font of the description.
  final TextStyle? description;

  /// The button.
  final CButtonStyle? action;

  /// The width on large screens.
  final double? maxWidth;

  /// Maximum number of open toasts at one edge. Older toasts close when a new
  /// one arrives past this limit.
  final int? maxToasts;

  @override
  CToastStyle merge(CToastStyle closer) => CToastStyle(
    variant: closer.variant ?? variant,
    panel: CPartStyle.merge(panel, closer.panel),
    title: title?.merge(closer.title) ?? closer.title,
    description: description?.merge(closer.description) ?? closer.description,
    action: closer.action == null
        ? action
        : action?.merge(closer.action!) ?? closer.action,
    maxWidth: closer.maxWidth ?? maxWidth,
    maxToasts: closer.maxToasts ?? maxToasts,
  );

  @override
  List<Object?> get props => [
    variant,
    panel,
    title,
    description,
    action,
    maxWidth,
    maxToasts,
  ];
}

/// The button of a [CToast]. Pressing it also closes the toast.
@immutable
class CToastAction {
  /// Creates an action.
  const new(this.label, {required this.onPressed});

  /// What it does, in a word.
  final String label;

  /// Called when pressed.
  final VoidCallback onPressed;
}

/// A short message on top of everything, for a few seconds.
///
/// ```dart
/// CToast.show(context, 'Link copied');
/// CToast.show(context, 'Saved', color: .success);
/// CToast.show(context, 'Deleted', action: .new('Undo', onPressed: restore));
/// ```
///
/// New toasts stack in front of older ones. They stay when the user goes to
/// another page, and can be swiped away.
abstract final class CToast {
  /// Shows a toast with a [title] of a few words.
  ///
  /// Keep the result to change or close it later, for example when something
  /// has finished:
  ///
  /// ```dart
  /// final toast = CToast.show(context, 'Uploading…', loading: true);
  /// await upload();
  /// toast.update('Uploaded', color: .success);
  /// ```
  ///
  /// Outside of a widget, use the context of your navigator:
  /// `navigatorKey.currentContext!`.
  ///
  /// The [color] is the meaning of the message, and also picks an icon, unless
  /// there is a [leading] one. The [side] is top or bottom.
  ///
  /// With a [duration] of null, it stays until it is closed. The same goes for
  /// one that is [loading], and for one with an [action] while a screen reader
  /// is on.
  static CToastEntry show(
    BuildContext context,
    String title, {
    String? description,
    CToastVariant? variant,
    CColor? color,
    Widget? leading,
    bool loading = false,
    CToastAction? action,
    bool closeButton = false,
    Duration? duration = const Duration(seconds: 4),
    CSide side = CSide.top,
    CAlign align = CAlign.center,
    bool dismissible = true,
    CToastStyle? style,
  }) => _show(
    context,
    _Toast(
      title: title,
      description: description,
      variant: variant,
      color: color,
      leading: leading,
      loading: loading,
      action: action,
      closeButton: closeButton,
      style: style,
    ),
    duration: loading ? null : duration,
    side: side,
    align: align,
    dismissible: dismissible,
    style: style,
  );

  /// Shows any widget as a toast. Close it with `CToastEntry.of(context)`.
  static CToastEntry custom(
    BuildContext context, {
    required Widget child,
    Duration? duration = const Duration(seconds: 4),
    CSide side = CSide.top,
    CAlign align = CAlign.center,
    bool dismissible = true,
    CToastStyle? style,
  }) => _show(
    context,
    child,
    duration: duration,
    side: side,
    align: align,
    dismissible: dismissible,
    style: style,
  );

  static CToastEntry _show(
    BuildContext context,
    Widget toast, {
    required Duration? duration,
    required CSide side,
    required CAlign align,
    required bool dismissible,
    CToastStyle? style,
  }) {
    assert(
      side == CSide.top || side == CSide.bottom,
      'Toasts come from the top or the bottom.',
    );
    final resolved = CTheme.of(context)
        .style(const CToastStyle(maxWidth: 420), style);
    final overlay = _overlayOf(context);
    final entry = CToastEntry._(
      toast,
      duration,
      dismissible: dismissible,
      maxWidth: resolved.maxWidth!,
      themes: InheritedTheme.capture(
        from: context,
        to:
            Navigator.maybeOf(context, rootNavigator: true)?.context ??
            overlay.context,
      ),
    );
    _Toaster.of(overlay, side, align).add(entry, maxToasts: resolved.maxToasts);
    return entry;
  }

  /// Closes all toasts, also those that would wait for the user.
  static void dismissAll(BuildContext context) {
    final toasters = _Toaster._all[_overlayOf(context)]?.values;
    for (final toaster in [...?toasters]) {
      for (final entry in [...toaster.entries]) {
        entry.close();
      }
    }
  }

  static OverlayState _overlayOf(BuildContext context) {
    final overlay =
        Navigator.maybeOf(context, rootNavigator: true)?.overlay ??
        Overlay.maybeOf(context, rootOverlay: true);
    if (overlay != null) return overlay;
    throw FlutterError(
      'There is no Navigator or Overlay around this context.\n'
      'Toasts need the one that CApp brings. Use a context from inside of a '
      'page, not the one that builds the app.',
    );
  }
}

/// A toast on screen, from [CToast.show].
class CToastEntry {
  new _(
    this._toast,
    this._duration, {
    required this._maxWidth,
    required this._dismissible,
    required this._themes,
  });

  Widget _toast;
  Duration? _duration;
  final double _maxWidth;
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
  void update(
    String title, {
    String? description,
    CToastVariant? variant,
    CColor? color,
    Widget? leading,
    bool loading = false,
    CToastAction? action,
    Duration? duration = const Duration(seconds: 4),
  }) {
    final old = _toast;
    _toast = _Toast(
      title: title,
      description: description,
      variant: variant ?? (old is _Toast ? old.variant : null),
      color: color,
      leading: leading,
      loading: loading,
      action: action,
      closeButton: old is _Toast && old.closeButton,
      style: old is _Toast ? old.style : null,
    );
    _duration = loading ? null : duration;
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
  factory of(OverlayState overlay, CSide position, CAlign align) =>
      (_all[overlay] ??= {}).putIfAbsent((
        position,
        align,
      ), () => _Toaster._(overlay, position, align));

  new _(this.overlay, this.position, this.align);

  static final _all = Expando<Map<(CSide, CAlign), _Toaster>>();

  final OverlayState overlay;
  final CSide position;
  final CAlign align;

  /// From the oldest to the newest, without the ones that are closing.
  final List<CToastEntry> entries = [];
  OverlayEntry? _layer;
  _ToasterViewState? _view;

  void add(CToastEntry entry, {int? maxToasts}) {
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
    if (maxToasts != null) {
      while (entries.length > maxToasts) {
        entries.first.close();
      }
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

  /// Whether a tap has spread the toasts out.
  bool _tapped = false;

  bool get _top => _toaster.position == CSide.top;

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
    _motions[entry] = ToastMotion(vsync: this, maxWidth: entry._maxWidth)
      ..show(context);
    _arrange();
    _startTimer(entry);
  }

  void add(CToastEntry entry) => setState(() => _enter(entry));

  void changed(CToastEntry entry) => setState(() => _startTimer(entry));

  void close(CToastEntry entry, double velocity) {
    _timers.remove(entry)?.cancel();
    final motion = _motions[entry];
    if (motion == null) return;
    if (_tapped && _toaster.entries.length < 2) _tap();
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
        toast is _Toast &&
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

  /// Spreads the toasts out where nothing can hover, or stacks them again.
  void _tap() {
    _tapped = !_tapped;
    _hover(inside: _tapped);
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ToastStack(
      align: switch (_toaster.align) {
        CAlign.start => AlignmentDirectional.centerStart,
        CAlign.center => AlignmentDirectional.center,
        CAlign.end => AlignmentDirectional.centerEnd,
      }.resolve(Directionality.of(context)).x,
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
        child: TapRegion(
          groupId: _toaster,
          onTapOutside: (_) {
            if (_tapped) _tap();
          },
          child: GestureDetector(
            excludeFromSemantics: true,
            onTapUp: (details) {
              if (details.kind == PointerDeviceKind.mouse) return;
              if (_tapped || _toaster.entries.length > 1) _tap();
            },
            child: Semantics(
              container: true,
              liveRegion: true,
              onDismiss: entry._dismissible ? entry.close : null,
              child: entry._dismissible
                  ? _swipeable(entry, motion, themed)
                  : themed,
            ),
          ),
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
          letGo((details.primaryVelocity ?? 0) * towardsEdge),
      onVerticalDragCancel: () {
        if (_held && entry.isOpen) letGo(0);
      },
      child: child,
    );
  }
}

class _Toast extends StatelessWidget {
  const new({
    required this.title,
    required this.description,
    required this.variant,
    required this.color,
    required this.leading,
    required this.loading,
    required this.action,
    required this.closeButton,
    required this.style,
  });

  final String title;
  final String? description;
  final CToastVariant? variant;
  final CColor? color;
  final Widget? leading;
  final bool loading;
  final CToastAction? action;
  final bool closeButton;
  final CToastStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final color = this.color;
    final resolvedVariant =
        variant ??
        theme.style(const CToastStyle(), this.style).variant ??
        CToastVariant.surface;
    final plain = color == null || color == CColor.neutral;
    final tone = color == null ? null : colors.tone(color);
    final soft = resolvedVariant == CToastVariant.soft;
    final background = soft
        ? CColor.from(
            plain
                ? colors.surfaceSecondary
                : Color.alphaBlend(tone!.soft, colors.overlay),
          )
        : CColor.overlay;
    final border = soft
        ? CBorder(
            plain
                ? CColor.border
                : CColor.from(tone!.solid.withValues(alpha: .28)),
          )
        : null;
    final style = theme.style(
      CToastStyle(
        variant: resolvedVariant,
        panel: .new(
          background: background,
          foreground: color == null
              ? CColor.foreground
              : .from(tone!.softForeground),
          border: border,
          shadow: .overlay,
          radius: .lg,
          padding: const .all(16),
        ),
        title: theme.text.base.medium,
        description: theme.text.sm.copyWith(color: colors.muted),
        action: const .new(height: 36),
        maxWidth: 420,
      ),
      this.style,
    );
    final description = this.description;
    final action = this.action;
    final icon = loading
        ? const CSpinner(size: CSize.sm)
        : leading ??
              switch (color) {
                null || CColor.neutral => null,
                CColor.success => const GlyphIcon(Glyph.check),
                CColor.warning || CColor.danger => const GlyphIcon(Glyph.alert),
                _ => const GlyphIcon(Glyph.info),
              };

    return Align(
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: style.maxWidth!),
        child: CSurface(
          style: withoutPadding(style.panel!),
          clip: true,
          // Behind another toast, there may be less room than it needs.
          child: OverflowBox(
            alignment: Alignment.topCenter,
            minHeight: 0,
            maxHeight: double.infinity,
            fit: OverflowBoxFit.deferToChild,
            child: ToastContent(
              child: Padding(
                padding: style.panel!.padding ?? EdgeInsets.zero,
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
                          data: const IconThemeData(size: 20),
                          child: AnimatedSwitcher(
                            duration: Duration(
                              milliseconds: stillOf(context) ? 0 : 200,
                            ),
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
                          Text(title, style: style.title),
                          if (description != null)
                            Text(description, style: style.description),
                        ],
                      ),
                    ),
                    if (action != null)
                      CButton(
                        action.label,
                        variant: CVariant.soft,
                        size: CSize.sm,
                        style: style.action,
                        onPressed: () {
                          CToastEntry.of(context).close();
                          action.onPressed();
                        },
                      ),
                    if (closeButton)
                      CButton.icon(
                        const GlyphIcon(Glyph.close),
                        label: CLabels.of(context).close,
                        style: const .new(
                          height: 32,
                          radius: .full,
                          iconSize: 18,
                          foreground: .muted,
                        ),
                        onPressed: () => CToastEntry.of(context).close(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
