import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_ai/src/status_switcher.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// How far a [CAttachment] is.
enum CAttachmentStatus {
  /// The file is there.
  ready,

  /// The file is on its way. See [CAttachment.progress].
  uploading,

  /// Something went wrong. See [CAttachment.error].
  error,
}

/// How [CAttachments] places its children.
enum CAttachmentLayout {
  /// Tiles of the same width, next to each other while there is room.
  wrap,

  /// Rows as wide as possible, below each other.
  list,
}

/// The look of a [CAttachment].
///
/// ```dart
/// CAttachmentStyle(box: .new(radius: .sm), name: TextStyle(fontSize: 13))
/// ```
@immutable
class CAttachmentStyle extends CStyle<CAttachmentStyle> {
  /// Creates a partial style.
  const new({
    this.box,
    this.preview,
    this.name,
    this.description,
    this.gap,
    this.previewSize,
  });

  /// The box around everything.
  final CPartStyle? box;

  /// The square with the picture or the icon.
  final CPartStyle? preview;

  /// The font of the name.
  final TextStyle? name;

  /// The font of the line below the name.
  final TextStyle? description;

  /// The space between the preview and the name.
  final double? gap;

  /// The width and height of the preview.
  final double? previewSize;

  @override
  CAttachmentStyle merge(CAttachmentStyle closer) => CAttachmentStyle(
    box: CPartStyle.merge(box, closer.box),
    preview: CPartStyle.merge(preview, closer.preview),
    name: name?.merge(closer.name) ?? closer.name,
    description: description?.merge(closer.description) ?? closer.description,
    gap: closer.gap ?? gap,
    previewSize: closer.previewSize ?? previewSize,
  );

  @override
  List<Object?> get props => [
    box,
    preview,
    name,
    description,
    gap,
    previewSize,
  ];
}

/// A file that goes with a message.
///
/// ```dart
/// CAttachment('report.pdf', description: '2.4 MB', onRemove: remove)
/// CAttachment('photo.jpg', image: MemoryImage(bytes), onPressed: preview)
/// CAttachment(
///   'video.mp4',
///   status: .uploading,
///   progress: sent / total,
///   onRemove: cancel,
/// )
/// CAttachment(
///   'notes.txt',
///   status: .error,
///   error: 'Too large',
///   onRetry: retry,
///   onRemove: remove,
/// )
/// ```
///
/// Your app picks, uploads and removes the file. This only shows how it is
/// going. Put several of them in [CAttachments].
class CAttachment extends StatelessWidget {
  /// Creates an attachment called [name].
  const new(
    this.name, {
    this.description,
    this.image,
    this.leading,
    this.status = CAttachmentStatus.ready,
    this.progress,
    this.error,
    this.onPressed,
    this.onRemove,
    this.onRetry,
    this.style,
    super.key,
  }) : assert(
         progress == null || progress >= 0 && progress <= 1,
         'Expected a fraction from 0 to 1.',
       );

  /// The name of the file.
  final String name;

  /// Shown below the name, such as the size or the kind of file.
  final String? description;

  /// A small picture of the file.
  final ImageProvider? image;

  /// Shown in place of the file icon, when there is no [image].
  final Widget? leading;

  /// How far the file is.
  final CAttachmentStatus status;

  /// The fraction that is uploaded, or null while unknown. Only used for
  /// [CAttachmentStatus.uploading].
  final double? progress;

  /// What went wrong, in place of the [description]. Only used for
  /// [CAttachmentStatus.error], where it is `CLabels.loadFailed` by default.
  final String? error;

  /// Called when the file is pressed, usually to open a preview.
  final VoidCallback? onPressed;

  /// Called by the remove button. Without it, there is no such button.
  final VoidCallback? onRemove;

  /// Called by the retry button, which is only there for
  /// [CAttachmentStatus.error].
  final VoidCallback? onRetry;

  /// Changes the look of this attachment only.
  final CAttachmentStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final labels = CLabels.of(context);
    final failed = status == CAttachmentStatus.error;
    final uploading = status == CAttachmentStatus.uploading;
    final style = theme.style(
      CAttachmentStyle(
        box: const .new(
          background: .surface,
          border: .new(.border),
          radius: .md,
          padding: .all(7),
        ),
        preview: const .new(
          background: .neutral,
          foreground: .muted,
          radius: .sm,
        ),
        name: theme.text.sm.medium,
        description: theme.text.xs,
        gap: 10,
        previewSize: 40,
      ),
      this.style,
    );
    final danger = theme.colors.tone(CColor.danger);
    final below = failed ? error ?? labels.loadFailed : description;
    final progress = this.progress;

    final content = Semantics(
      value: !uploading
          ? null
          : progress == null
          ? labels.loading
          : '${(progress * 100).round()}%',
      child: Row(
        spacing: style.gap!,
        children: [
          ExcludeSemantics(child: _preview(theme, style, danger)),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: style.name,
                ),
                if (below != null)
                  Semantics(
                    liveRegion: failed,
                    child: Text(
                      below,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: style.description!.copyWith(
                        color: failed
                            ? danger.softForeground
                            : theme.colors.muted,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );

    return LimitedBox(
      // In a row or a horizontal list, there is no width to fill.
      maxWidth: 240,
      child: CSurface(
        style: !failed
            ? style.box!
            : CPartStyle.merge(
                style.box,
                CPartStyle(
                  border: .new(.from(danger.solid.withValues(alpha: .5))),
                ),
              )!,
        child: Row(
          children: [
            Expanded(
              child: onPressed == null
                  ? Semantics(container: true, child: content)
                  : CPressable(
                      onPressed: onPressed,
                      builder: (context, state) => CSurface(
                        style: .new(radius: style.preview!.radius),
                        state: state,
                        child: content,
                      ),
                    ),
            ),
            _Retry(
              child: failed && onRetry != null
                  ? _action(_FileGlyph.retry, '${labels.retry} $name', onRetry!)
                  : null,
            ),
            if (onRemove != null)
              _action(_FileGlyph.remove, '${labels.remove} $name', onRemove!),
          ],
        ),
      ),
    );
  }

  Widget _preview(CThemeValues theme, CAttachmentStyle style, CTone danger) {
    final size = style.previewSize!;
    final image = this.image;
    final failed = status == CAttachmentStatus.error;
    final uploading = status == CAttachmentStatus.uploading;
    final ring = CProgress.circle(
      value: progress,
      size: .sm,
      style: .new(
        diameter: 24,
        thickness: 3,
        // The usual track would not show on the gray of the preview.
        track: .new(background: CColor.muted.withOpacity(.25)),
      ),
    );
    final part = !failed || image != null
        ? style.preview!
        : CPartStyle.merge(
            style.preview,
            CPartStyle(
              background: .from(danger.soft),
              foreground: .from(danger.softForeground),
            ),
          )!;
    return SizedBox.square(
      dimension: size,
      child: CSurface(
        style: part,
        clip: true,
        child: IconTheme.merge(
          data: const IconThemeData(size: 20),
          child: image == null
              ? StatusSwitcher(
                  child: Center(
                    key: ValueKey(status),
                    child: uploading
                        ? ring
                        : leading ?? const _FileIcon(_FileGlyph.file),
                  ),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    CImage(image, width: size, height: size, radius: .none),
                    StatusSwitcher(
                      scale: 1,
                      child: uploading
                          ? ColoredBox(
                              key: const ValueKey(true),
                              color: theme.colors.surface.withValues(
                                alpha: .75,
                              ),
                              child: Center(child: ring),
                            )
                          : const SizedBox.expand(key: ValueKey(false)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _action(_FileGlyph glyph, String label, VoidCallback onPressed) =>
      CButton.icon(
        _FileIcon(glyph),
        label: label,
        size: .sm,
        style: const .new(
          height: 36,
          iconSize: 16,
          radius: .full,
          foreground: .muted,
        ),
        onPressed: onPressed,
      );
}

/// Several [CAttachment]s, as tiles or as a list.
///
/// ```dart
/// CAttachments(
///   layout: .list,
///   children: [
///     for (final file in files)
///       CAttachment(
///         file.name,
///         key: ValueKey(file.id),
///         onRemove: () => remove(file),
///       ),
///   ],
/// )
/// ```
///
/// It is as high as its children. `CPromptInput.attachments` scrolls them.
///
/// Attachments that are added later spring in, and the others move to make
/// room. Give each one a key, so that it also fades out when it is removed.
class CAttachments extends StatefulWidget {
  /// Creates a group of attachments.
  const new({
    required this.children,
    this.layout = CAttachmentLayout.wrap,
    this.spacing = CSpacing.sm,
    this.itemWidth = 220,
    super.key,
  });

  /// The attachments, usually each a [CAttachment].
  final List<Widget> children;

  /// How they are placed.
  final CAttachmentLayout layout;

  /// The space between them.
  final double spacing;

  /// The width of each one in [CAttachmentLayout.wrap]. Less if there is no
  /// room for it.
  final double itemWidth;

  @override
  State<CAttachments> createState() => _CAttachmentsState();
}

/// One attachment, which stays around for a moment after it is removed.
class _Entry {
  new(this.id, this.child, {required this.from});

  /// The key of the child, or its place among those without one.
  final Object id;
  final focus = FocusNode(
    debugLabel: 'Attachment',
    canRequestFocus: false,
    skipTraversal: true,
  );
  Widget child;

  /// How visible it was when the last change started.
  double from;
  bool leaving = false;

  double get to => leaving ? 0 : 1;
}

class _CAttachmentsState extends State<CAttachments>
    with TickerProviderStateMixin {
  /// Moves everything to its new place. Never overshoots, unless the theme
  /// says so.
  late final _room = AnimationController.unbounded(vsync: this, value: 1);

  /// Shows what arrives and hides what leaves.
  late final _look = AnimationController.unbounded(vsync: this, value: 1);

  /// Those that leave come first, so that they are behind the others.
  late List<_Entry> _entries = [
    for (final (id, child) in _identified(widget.children))
      _Entry(id, child, from: 1),
  ];
  int _change = 0;

  static Iterable<(Object, Widget)> _identified(List<Widget> children) sync* {
    var unnamed = 0;
    for (final child in children) {
      yield (child.key ?? unnamed++, child);
    }
  }

  bool get _still => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_still && (_room.isAnimating || _look.isAnimating)) {
      _room.value = 1;
      _look.value = 1;
      _settle();
    }
  }

  @override
  void didUpdateWidget(CAttachments oldWidget) {
    super.didUpdateWidget(oldWidget);
    final before = _entries;
    final present = [
      for (final entry in before)
        if (!entry.leaving) entry,
    ];
    final known = {for (final entry in before) entry.id: entry};
    final next = [
      for (final (id, child) in _identified(widget.children))
        (known[id]?..child = child) ?? _Entry(id, child, from: 0),
    ];
    final kept = next.toSet();
    final ids = [for (final entry in next) entry.id];
    final same =
        oldWidget.layout == widget.layout &&
        present.length == ids.length &&
        present.indexed.every((item) => item.$2.id == ids[item.$1]);
    if (same) return;

    _moveFocus(present, kept);
    for (final entry in before) {
      entry.from = (entry.from + (entry.to - entry.from) * _look.value).clamp(
        0,
        1,
      );
    }
    final gone = <_Entry>[];
    for (final entry in before) {
      if (kept.contains(entry)) continue;
      // Without a key there is no telling which one was removed, and a global
      // key may already be in use somewhere else.
      if (entry.id is LocalKey) {
        gone.add(entry..leaving = true);
      } else {
        entry.focus.dispose();
      }
    }
    for (final entry in next) {
      entry.leaving = false;
    }
    _entries = [...gone, ...next];
    _change++;
    _run(_room, CSpring.move);
    _run(_look, CSpring.pop);
    _settle();
  }

  /// Keeps the focus near an attachment that is removed with the keyboard.
  void _moveFocus(List<_Entry> present, Set<_Entry> kept) {
    final i = present.indexWhere((entry) => entry.focus.hasFocus);
    if (i < 0 || kept.contains(present[i])) return;
    final near =
        present.skip(i + 1).where(kept.contains).firstOrNull ??
        present.take(i).where(kept.contains).lastOrNull;
    near?.focus.traversalDescendants.lastOrNull?.requestFocus();
  }

  void _run(AnimationController controller, CSpring spring) {
    final movement = spring.resolve(CTheme.of(context).motion);
    if (_still || movement.ms == 0) {
      controller.value = 1;
      return;
    }
    controller.value = 0;
    unawaited(
      controller.animateWith(movement.simulate(0, 1)).then((_) => _settle()),
    );
  }

  void _settle() {
    if (!mounted || _room.isAnimating || _look.isAnimating) return;
    final gone = _entries.where((entry) => entry.leaving).toList();
    setState(() {
      _entries = [
        for (final entry in _entries)
          if (!entry.leaving) entry..from = 1,
      ];
    });
    for (final entry in gone) {
      entry.focus.dispose();
    }
  }

  @override
  void dispose() {
    _room.dispose();
    _look.dispose();
    for (final entry in _entries) {
      entry.focus.dispose();
    }
    super.dispose();
  }

  Widget _build(_Entry entry) {
    final leaving = entry.leaving;
    Animation<double> between(double hidden) => entry.from == entry.to
        ? kAlwaysCompleteAnimation
        : _look.drive(
            Tween(
              begin: hidden + (1 - hidden) * entry.from,
              end: hidden + (1 - hidden) * entry.to,
            ),
          );
    return IgnorePointer(
      // Wrapped, because a global key can only be used once.
      key: ValueKey(entry.id),
      ignoring: leaving,
      child: ExcludeSemantics(
        excluding: leaving,
        child: ExcludeFocus(
          excluding: leaving,
          child: Focus(
            focusNode: entry.focus,
            includeSemantics: false,
            child: FadeTransition(
              opacity: between(0),
              child: ScaleTransition(scale: between(.85), child: entry.child),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => _Places(
    room: _room,
    change: _change,
    leaving: _entries.where((entry) => entry.leaving).length,
    itemWidth: widget.layout == CAttachmentLayout.list
        ? null
        : widget.itemWidth,
    spacing: widget.spacing,
    direction: Directionality.of(context),
    children: [for (final entry in _entries) _build(entry)],
  );
}

/// Places tiles of [itemWidth], or rows when it is null. After a [change],
/// they move from where they were as [room] goes from 0 to 1.
class _Places extends MultiChildRenderObjectWidget {
  const new({
    required this.room,
    required this.change,
    required this.leaving,
    required this.itemWidth,
    required this.spacing,
    required this.direction,
    required super.children,
  });

  final Animation<double> room;
  final int change;

  /// How many of the first children stay where they are and take no space.
  final int leaving;
  final double? itemWidth;
  final double spacing;
  final TextDirection direction;

  @override
  _RenderPlaces createRenderObject(BuildContext context) => _RenderPlaces(this);

  @override
  void updateRenderObject(BuildContext context, _RenderPlaces renderObject) =>
      renderObject.update(this);
}

class _Place extends ContainerBoxParentData<RenderBox> {
  /// Where it was when the last change started, or null if it is new.
  Offset? from;
}

class _RenderPlaces extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  new(this._config);

  /// Room for shadows and focus rings while clipping.
  static const _bleed = 4.0;

  _Places _config;
  Size? _from;
  final _clip = LayerHandle<ClipRectLayer>();

  void update(_Places config) {
    final old = _config;
    _config = config;
    if (config.change != old.change) {
      if (hasSize) _from = size;
      // Children that are new are not here yet, and have nowhere to come from.
      for (var child = firstChild; child != null; child = childAfter(child)) {
        final place = child.parentData! as _Place;
        place.from = place.offset;
      }
    } else if (config.leaving == old.leaving &&
        config.itemWidth == old.itemWidth &&
        config.spacing == old.spacing &&
        config.direction == old.direction) {
      return;
    }
    markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _config.room.addListener(markNeedsLayout);
  }

  @override
  void detach() {
    _config.room.removeListener(markNeedsLayout);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  /// Finds the place of each child, as if it was read from left to right.
  Size _place(
    double maxWidth,
    Size Function(RenderBox child, BoxConstraints constraints) measure, [
    void Function(RenderBox child, Offset offset)? put,
  ]) {
    final itemWidth = _config.itemWidth;
    final spacing = _config.spacing;
    final width = itemWidth == null ? maxWidth : math.min(itemWidth, maxWidth);
    final constraints = width.isFinite
        ? BoxConstraints.tightFor(width: width)
        : const BoxConstraints();
    var (x, y, bottom, right, i) = (0.0, 0.0, 0.0, 0.0, 0);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final size = measure(child, constraints);
      if (i++ < _config.leaving) continue;
      if (i > _config.leaving + 1 &&
          (itemWidth == null || x + size.width > maxWidth)) {
        x = 0;
        y = bottom + spacing;
      }
      put?.call(child, Offset(x, y));
      bottom = math.max(bottom, y + size.height);
      right = math.max(right, x + size.width);
      x += size.width + spacing;
    }
    return Size(right, bottom);
  }

  @override
  void performLayout() {
    final to = _place(constraints.maxWidth, (child, constraints) {
      child.layout(constraints, parentUsesSize: true);
      return child.size;
    }, (child, offset) => (child.parentData! as _Place).offset = offset);
    final t = _config.room.value;
    final from = _from ?? to;
    size = constraints.constrain(
      t == 1 ? to : Size.lerp(from, to, t.clamp(0, 1))!,
    );
    final width = constraints.constrain(to).width;
    final mirrored = _config.direction == TextDirection.rtl;
    var i = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final place = child.parentData! as _Place;
      if (i++ < _config.leaving) {
        place.offset = place.from ?? place.offset;
        continue;
      }
      final offset = mirrored
          ? Offset(width - place.offset.dx - child.size.width, place.offset.dy)
          : place.offset;
      final start = place.from;
      place.offset = start == null || t == 1
          ? offset
          : Offset.lerp(start, offset, t)!;
    }
  }

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.constrain(
    _place(
      constraints.maxWidth,
      (child, constraints) => child.getDryLayout(constraints),
    ),
  );

  double _sum(double Function(RenderBox child) widthOf) {
    final itemWidth = _config.itemWidth;
    var (widest, total) = (0.0, 0.0);
    for (var child = firstChild; child != null; child = childAfter(child)) {
      if (itemWidth == null) {
        widest = math.max(widest, widthOf(child));
      } else {
        total += itemWidth + (total == 0 ? 0 : _config.spacing);
      }
    }
    return itemWidth == null ? widest : total;
  }

  @override
  double computeMinIntrinsicWidth(double height) => _config.itemWidth == null
      ? _sum((child) => child.getMinIntrinsicWidth(double.infinity))
      : childCount == 0
      ? 0
      : _config.itemWidth!;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      _sum((child) => child.getMaxIntrinsicWidth(double.infinity));

  double _heightFor(double width) => _place(
    width,
    (child, constraints) => Size(
      constraints.maxWidth,
      child.getMaxIntrinsicHeight(constraints.maxWidth),
    ),
  ).height;

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  @override
  double? computeDistanceToActualBaseline(TextBaseline baseline) =>
      defaultComputeDistanceToHighestActualBaseline(baseline);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) {
    if (_config.room.value == 1 && _config.leaving == 0) {
      _clip.layer = null;
      defaultPaint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      (Offset.zero & size).inflate(_bleed),
      defaultPaint,
      oldLayer: _clip.layer,
    );
  }
}

/// Reveals the retry button, and keeps its place in the focus order when it
/// goes.
class _Retry extends StatefulWidget {
  const new({required this.child});

  final Widget? child;

  @override
  State<_Retry> createState() => _RetryState();
}

class _RetryState extends State<_Retry> {
  final _focus = FocusNode(debugLabel: 'CAttachment', skipTraversal: true);

  @override
  void didUpdateWidget(_Retry oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.child == null && _focus.hasFocus) _focus.requestFocus();
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Focus(
    focusNode: _focus,
    includeSemantics: false,
    child: CReveal(
      visible: widget.child != null,
      axis: Axis.horizontal,
      transition: const .new(opacity: 0, scale: .6, spring: .pop),
      child: widget.child,
    ),
  );
}

enum _FileGlyph { file, retry, remove }

/// Draws a glyph in the color and size of the icons around it.
class _FileIcon extends StatelessWidget {
  const new(this.glyph);

  final _FileGlyph glyph;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final close = CTheme.of(context).icons.close;
    if (glyph == _FileGlyph.remove && close != null) return Icon(close);
    return CustomPaint(
      size: Size.square(icon.size ?? 20),
      painter: _FilePainter(glyph, icon.color ?? context.colors.foreground),
    );
  }
}

class _FilePainter extends CustomPainter {
  const new(this.glyph, this.color);

  final _FileGlyph glyph;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    switch (glyph) {
      case _FileGlyph.file:
        path
          ..moveTo(14, 3)
          ..lineTo(7, 3)
          ..quadraticBezierTo(5, 3, 5, 5)
          ..lineTo(5, 19)
          ..quadraticBezierTo(5, 21, 7, 21)
          ..lineTo(17, 21)
          ..quadraticBezierTo(19, 21, 19, 19)
          ..lineTo(19, 8)
          ..lineTo(14, 3)
          ..lineTo(14, 8)
          ..lineTo(19, 8)
          ..moveTo(9, 13)
          ..lineTo(15, 13)
          ..moveTo(9, 17)
          ..lineTo(13, 17);
      case _FileGlyph.retry:
        path
          ..addArc(
            Rect.fromCircle(center: const Offset(12, 12), radius: 8),
            -.6,
            5.2,
          )
          ..moveTo(19.5, 3.5)
          ..lineTo(19.5, 8)
          ..lineTo(15, 8);
      case _FileGlyph.remove:
        stroke.strokeWidth = 2.5;
        path
          ..moveTo(6, 6)
          ..lineTo(18, 18)
          ..moveTo(18, 6)
          ..lineTo(6, 18);
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_FilePainter oldDelegate) =>
      oldDelegate.glyph != glyph || oldDelegate.color != color;
}
