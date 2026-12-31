import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

/// The spinner, the skeleton and the overlay, one at a time.
Playground loadingPlayground(BuildContext context) {
  const kind = PlaygroundChoice('Show', 'Spinner', {
    'Spinner': 'Spinner',
    'Skeleton': 'Skeleton',
    'Overlay': 'Overlay',
  });
  final variant = playgroundEnum<CSpinnerVariant>(
    'Spinner',
    CSpinnerVariant.values,
    .arc,
    param: 'variant',
  );
  const size = PlaygroundSlider('Spinner size', 32, min: 12, max: 80);
  const color = PlaygroundColor(initial: .accent);
  final effect = playgroundEnum<CSkeletonEffect>(
    'Skeleton effect',
    CSkeletonEffect.values,
    .shimmer,
  );
  const shape = PlaygroundChoice('Skeleton shape', 'List', {
    'List': 'List',
    'Text': 'Text',
    'Card': 'Card',
    'Circle': 'Circle',
  });
  const blur = PlaygroundSlider('Overlay blur', 0, max: 12);
  const radius = PlaygroundChoice<CRadius>('Overlay corners', .lg, {
    'None': .none,
    'Medium': .md,
    'Large': .lg,
  });
  const cancel = PlaygroundToggle('Overlay can be cancelled', false);
  const loading = PlaygroundToggle('Loading', true);
  Widget placeholder(String shape) => switch (shape) {
    'Text' => const CSkeleton.text(),
    'Card' => const CSkeleton.card(),
    'Circle' => const Center(child: CSkeleton.circle(diameter: 72)),
    _ => const Column(
      spacing: 16,
      children: [CSkeleton.listTile(action: true), CSkeleton.listTile()],
    ),
  };
  return Playground(
    maxWidth: 360,
    controls: [
      kind,
      variant,
      size,
      color,
      effect,
      shape,
      blur,
      radius,
      cancel,
      loading,
    ],
    builder: (context, v) {
      final spinner = CSpinner(
        variant: v(variant),
        color: v(color),
        style: .new(size: v(size)),
      );
      return switch (v(kind)) {
        'Skeleton' => CSkeletonGroup(
          style: .new(effect: v(effect)),
          child: placeholder(v(shape)),
        ),
        'Overlay' => CLoadingOverlay(
          loading: v(loading),
          radius: v(radius),
          style: .new(blur: v(blur)),
          indicator: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              spinner,
              if (v(cancel))
                CButton(
                  'Cancel',
                  size: .sm,
                  variant: .soft,
                  onPressed: () => v.set(loading, false),
                ),
            ],
          ),
          child: CCard(
            title: 'Workspace',
            description: 'Update the name and the billing email.',
            actions: [CButton('Save', onPressed: () => v.set(loading, true))],
          ),
        ),
        _ => spinner,
      };
    },
    code: (v) {
      final spinner = writeCall('CSpinner', [
        ...v.arguments([variant, color]),
        'style: const .new(size: ${playgroundNumber(v(size))})',
      ]);
      const names = {
        'List': 'CSkeleton.listTile()',
        'Text': 'CSkeleton.text()',
        'Card': 'CSkeleton.card()',
        'Circle': 'CSkeleton.circle(diameter: 72)',
      };
      final corners = v(radius) == CRadius.none
          ? '.none'
          : (v(radius) == CRadius.md ? '.md' : '.lg');
      return switch (v(kind)) {
        'Skeleton' => writeCall('CSkeletonGroup', [
          if (v(effect) != .shimmer)
            'style: const .new(effect: .${v(effect).name})',
          'child: const ${names[v(shape)]}',
        ]),
        'Overlay' => writeCall('CLoadingOverlay', [
          'loading: saving',
          'radius: $corners',
          if (v(blur) > 0)
            'style: const .new(blur: ${playgroundNumber(v(blur))})',
          if (v(cancel))
            "indicator: CButton('Cancel', onPressed: cancel)"
          else
            'indicator: $spinner',
          'child: card',
        ]),
        _ => spinner,
      };
    },
  );
}

Playground progressPlayground(BuildContext context) {
  const circle = PlaygroundToggle('Ring', false);
  const value = PlaygroundSlider('Value', .4, max: 1);
  const waiting = PlaygroundToggle('No total yet', false);
  final size = sizeControl();
  const color = PlaygroundColor();
  const label = PlaygroundToggle('Label', true);
  return Playground(
    controls: [value, size, color, circle, waiting, label],
    builder: (context, v) {
      final percent = '${(v(value) * 100).round()}%';
      final done = v(waiting) ? null : v(value);
      return v(circle)
          ? CProgress.circle(
              value: done,
              size: v(size),
              color: v(color),
              semanticLabel: 'Uploading',
              child: v(label) && !v(waiting) && v(size) == .lg
                  ? Text(percent)
                  : null,
            )
          : CProgress(
              value: done,
              size: v(size),
              color: v(color),
              semanticLabel: 'Uploading',
              label: v(label) ? 'Uploading' : null,
              valueText: v(label) && !v(waiting) ? percent : null,
            );
    },
    code: (v) => v.write(
      v(circle) ? 'CProgress.circle' : 'CProgress',
      [
        if (v(waiting))
          'value: null'
        else
          'value: ${playgroundNumber(v(value))}',
        if (v(label) && !v(circle)) "label: 'Uploading'",
        if (v(label) && v(circle) && v(size) == .lg && !v(waiting))
          "child: const Text('${(v(value) * 100).round()}%')",
      ],
      of: [size, color],
    ),
  );
}

const _errorBuilder = '''
errorBuilder: (context, error, retry) =>
    CButton('Try again', onPressed: retry)''';

enum AsyncState { loading, error, empty, content }

Playground asyncViewPlayground(BuildContext context) {
  final state = playgroundEnum<AsyncState>(
    'State',
    AsyncState.values,
    .content,
  );
  const refreshing = PlaygroundToggle('Refreshing', false);
  const skeleton = PlaygroundToggle('Skeleton', true);
  const own = PlaygroundToggle('Your own error', false);
  return Playground(
    controls: [state, refreshing, skeleton, own],
    builder: (context, v) => _AsyncPreview(
      state: v(state),
      refreshing: v(refreshing),
      skeleton: v(skeleton),
      own: v(own),
      onLoad: () => v.set(state, AsyncState.loading),
      onLoaded: () => v.set(state, AsyncState.content),
    ),
    code: (v) => writeCall('CAsyncView', [
      'loading: loading',
      'error: error',
      'onRetry: reload',
      if (v(refreshing)) 'refreshing: refreshing',
      "empty: orders.isEmpty ? const CEmpty('No orders yet') : null",
      if (v(skeleton)) 'skeleton: const CSkeleton.text()',
      if (v(own)) _errorBuilder,
      'child: OrderList(orders)',
    ]),
  );
}

class _AsyncPreview extends StatefulWidget {
  const new({
    required this.state,
    required this.refreshing,
    required this.skeleton,
    required this.own,
    required this.onLoad,
    required this.onLoaded,
  });

  final AsyncState state;
  final bool refreshing;
  final bool skeleton;
  final bool own;
  final VoidCallback onLoad;
  final VoidCallback onLoaded;

  @override
  State<_AsyncPreview> createState() => _AsyncPreviewState();
}

class _AsyncPreviewState extends State<_AsyncPreview> {
  Timer? _timer;

  void _retry() {
    widget.onLoad();
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 900), () {
      _timer = null;
      widget.onLoaded();
    });
  }

  @override
  void didUpdateWidget(_AsyncPreview oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Another state was picked while it loaded.
    if (widget.state != .loading) _timer?.cancel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CAsyncView(
    loading: widget.state == .loading,
    error: widget.state == .error ? "Couldn't load orders" : null,
    onRetry: _retry,
    refreshing: widget.refreshing,
    empty: widget.state == .empty ? const CEmpty('No orders yet') : null,
    skeleton: widget.skeleton ? const CSkeleton.text() : null,
    errorBuilder: widget.own
        ? (context, error, retry) => CAlert(
            error,
            color: .danger,
            trailing: CButton('Try again', size: .sm, onPressed: retry),
          )
        : null,
    child: const CList(
      children: [
        CListItem('Ana Silva', description: '#1042 · Paid'),
        CListItem('Kenji Mori', description: '#1041 · Open'),
      ],
    ),
  );
}

Playground motionPlayground(BuildContext context) {
  const ms = PlaygroundSlider(
    'Length (ms)',
    400,
    min: 100,
    max: 1200,
    divisions: 22,
  );
  const bounce = PlaygroundSlider('Bounce', .2, max: .8, divisions: 16);
  const speed = PlaygroundSlider(
    'Speed',
    1,
    min: .25,
    max: 2,
    divisions: 7,
    param: 'speed',
  );
  const end = PlaygroundState('end', false);
  return Playground(
    controls: const [ms, bounce, speed, end],
    builder: (context, v) {
      final spring = CSpring(ms: v(ms).round(), bounce: v(bounce));
      return CTheme(
        data: CThemeData(
          motion: .new(
            press: spring,
            move: spring,
            pop: spring,
            speed: v(speed),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 20,
          children: [
            CSpringBuilder(
              target: v(end) ? 1 : 0,
              spring: .move,
              builder: (context, value, child) => Align(
                alignment: AlignmentDirectional(value * 1.2 - .6, 0),
                child: child,
              ),
              child: CIconBadge(DemoIcon.bolt.widget, color: .accent),
            ),
            DemoRow(
              children: [
                CButton('Move it', onPressed: () => v.set(end, !v(end))),
                CSwitch(
                  semanticLabel: 'Example',
                  value: v(end),
                  onChanged: (value) => v.set(end, value),
                ),
                CMenu(
                  items: const [
                    CMenuItem('Hello', onPressed: _noop),
                    CMenuItem('There', onPressed: _noop),
                  ],
                  builder: (context, menu) =>
                      CButton('Menu', variant: .soft, onPressed: menu.toggle),
                ),
              ],
            ),
          ],
        ),
      );
    },
    code: (v) {
      final spring =
          '.new(ms: ${v(ms).round()}, bounce: ${playgroundNumber(v(bounce))})';
      return writeCall('CThemeData', [
        'motion: ${writeCall('const .new', [
          'press: $spring',
          'move: $spring',
          'pop: $spring',
          ...v.arguments([speed]),
        ])}',
      ]);
    },
  );
}

void _noop() {}
