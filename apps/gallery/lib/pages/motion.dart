import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/feedback.dart';
import 'package:flutter/widgets.dart';

const motionPage = GalleryPage(
  id: 'motion',
  title: 'Motion',
  summary: 'Decides how everything moves, and lets you add your own.',
  keywords: 'animation spring reveal',
  playground: motionPlayground,
  builder: _motion,
);

const List<(String, CMotion)> _presets = [
  ('Standard', CMotion.standard),
  ('Calm', CMotion.calm),
  ('Lively', CMotion.lively),
  (
    'Yours',
    CMotion(
      press: .new(ms: 500, bounce: .5),
      pop: .new(ms: 700, bounce: .55),
      dialog: .custom(_drop, spring: .new(ms: 600, bounce: .35)),
      menu: .new(opacity: 0, turns: -.02, blur: 10, spring: .bouncy),
    ),
  ),
  ('None', CMotion.none),
];

const List<(String, CTransition)> _reveals = [
  ('Reveal', CTransition.reveal),
  (
    'Zoom',
    CTransition(
      opacity: 0,
      scale: .92,
      alignment: Alignment.topCenter,
      spring: .pop,
    ),
  ),
  ('Rise', CTransition(opacity: 0, offset: Offset(0, .14))),
  ('Fade', CTransition.fade),
];

/// A dialog that swings in from above.
Widget _drop(BuildContext context, Animation<double> animation, Widget child) =>
    AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Opacity(
        opacity: animation.value.clamp(0, 1),
        child: Transform(
          alignment: Alignment.topCenter,
          transform: Matrix4.identity()
            ..setEntry(3, 2, .001)
            ..rotateX((1 - animation.value) * math.pi / 3),
          child: child,
        ),
      ),
      child: child,
    );

Widget _motion(BuildContext context) => demos([
  Demo(
    title: 'One setting for the whole app',
    note: 'Pick one, then try the controls.',
    code: '''
const CThemeData(motion: .lively)

// Or only what you want to change:
CThemeData(
  motion: .new(
    press: .new(ms: 500, bounce: .5),
    dialog: .custom(swingIn, spring: .new(ms: 600, bounce: .35)),
    menu: const .new(opacity: 0, turns: -.02, blur: 10, spring: .bouncy),
  ),
)''',
    child: Stateful<CMotion>(
      initial: CMotion.lively,
      builder: (motion, onChanged) => Column(
        spacing: 24,
        children: [
          CTabs(
            value: motion,
            onChanged: onChanged,
            tabs: [
              for (final (name, value) in _presets) CTab(name, value: value),
            ],
          ),
          CTheme(
            data: CThemeData(motion: motion),
            child: const _Playground(),
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Your own widgets',
    note:
        'CReveal opens room smoothly, follows the theme motion, and exits '
        'crisply.',
    code: '''
CReveal(
  visible: saved,
  animateOnMount: true,
  delay: const Duration(milliseconds: 150),
  transition: CTransition.reveal,
  child: const CAlert(
    'Changes saved',
    description: 'Your preferences are synced across devices.',
    color: .success,
  ),
);''',
    child: _RevealDemo(),
  ),
  const Demo(
    title: 'Springs and speed',
    note:
        'Press Move twice quickly: a spring turns around without stopping '
        'first.',
    code: '''
CTheme(
  data: const CThemeData(motion: .new(speed: .5)),
  child: CSpringBuilder(
    target: open ? 1 : 0,
    spring: .move,
    builder: (context, value, child) => Align(
      alignment: AlignmentDirectional(value * 2 - 1, 0),
      child: child,
    ),
    child: const Knob(),
  ),
)''',
    child: _SpringDemo(),
  ),
]);

class _RevealDemo extends StatefulWidget {
  const new();

  @override
  State<_RevealDemo> createState() => _RevealDemoState();
}

class _RevealDemoState extends State<_RevealDemo> {
  bool _visible = true;
  CTransition _transition = CTransition.reveal;
  Timer? _again;

  /// Only the first entrance waits, so that a press answers right away.
  Duration _delay = const Duration(milliseconds: 150);

  void _show({required bool visible}) => setState(() {
    _again?.cancel();
    _delay = Duration.zero;
    _visible = visible;
  });

  /// Leaves, and comes back with the new transition.
  void _pick(CTransition transition) {
    _show(visible: false);
    _transition = transition;
    _again = Timer(
      const Duration(milliseconds: 350),
      () => _show(visible: true),
    );
  }

  @override
  void dispose() {
    _again?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    // The button may not move when the chip leaves.
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      CTabs<CTransition>(
        value: _transition,
        onChanged: _pick,
        tabs: [for (final (name, value) in _reveals) CTab(name, value: value)],
      ),
      // Above what it opens, so it stays under the finger.
      Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        runSpacing: 8,
        children: [
          CButton(
            _visible ? 'Hide' : 'Show',
            leading: CSpringBuilder(
              target: _visible ? 1 : 0,
              builder: (context, value, child) =>
                  Transform.rotate(angle: value * math.pi / 4, child: child),
              child: DemoIcon.plus.widget,
            ),
            onPressed: () => _show(visible: !_visible),
            variant: CVariant.soft,
          ),
          CReveal(
            visible: _visible,
            axis: Axis.horizontal,
            animateOnMount: true,
            delay: _delay,
            transition: _transition,
            child: Padding(
              padding: const EdgeInsetsDirectional.only(start: 8),
              child: CChip(
                'Synced',
                color: CColor.success,
                leading: DemoIcon.check.widget,
              ),
            ),
          ),
        ],
      ),
      CReveal(
        visible: _visible,
        animateOnMount: true,
        delay: _delay,
        transition: _transition,
        child: CAlert(
          'Changes saved',
          description: 'Your preferences are synced across devices.',
          color: CColor.success,
          trailing: CButton(
            'Undo',
            size: CSize.sm,
            variant: CVariant.soft,
            color: CColor.success,
            onPressed: () => _show(visible: false),
          ),
        ),
      ),
    ],
  );
}

class _SpringDemo extends StatefulWidget {
  const new();

  @override
  State<_SpringDemo> createState() => _SpringDemoState();
}

class _SpringDemoState extends State<_SpringDemo> {
  double _speed = 1;
  bool _end = false;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      CTheme(
        data: CThemeData(motion: CMotion(speed: _speed)),
        child: Column(
          spacing: 8,
          children: [
            for (final (name, spring) in const [
              ('Press', CSpring.press),
              ('Move', CSpring.move),
              ('Pop', CSpring.pop),
            ])
              Row(
                children: [
                  SizedBox(
                    width: 72,
                    child: Text(name, style: CTheme.of(context).text.sm),
                  ),
                  Expanded(
                    child: CSpringBuilder(
                      target: _end ? 1 : 0,
                      spring: spring,
                      builder: (context, value, child) => Align(
                        // Room for what overshoots.
                        alignment: AlignmentDirectional(value * 1.6 - .8, 0),
                        child: child,
                      ),
                      child: const CIconBadge(
                        SizedBox.square(dimension: 8),
                        color: .accent,
                      ),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
      CSlider(
        label: 'Speed',
        value: _speed,
        min: .25,
        max: 2,
        divisions: 7,
        format: (value) => '$value×',
        onChanged: (value) => setState(() => _speed = value),
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CButton(
          'Move',
          variant: .soft,
          onPressed: () => setState(() => _end = !_end),
        ),
      ),
    ],
  );
}

class _Playground extends StatefulWidget {
  const new();

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  bool _on = true;
  int _count = 3;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 20,
    runSpacing: 16,
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CSwitch(
        value: _on,
        semanticLabel: 'Example',
        onChanged: (value) => setState(() => _on = value),
      ),
      CBadge(
        count: _count,
        visible: _count > 0,
        child: CButton.icon(
          DemoIcon.bell.widget,
          label: 'Messages',
          onPressed: () => setState(() => _count = _count == 0 ? 3 : 0),
          variant: .soft,
        ),
      ),
      CButton(
        'Dialog',
        onPressed: () => unawaited(
          CDialog.show<void>(
            context,
            builder: (context) => CDialog(
              title: 'Hello',
              description: 'This is how dialogs arrive.',
              actions: [
                CButton('Close', onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
        ),
      ),
      CPopover(
        content: (_) => const Text('This is how menus and popovers arrive.'),
        builder: (_, popover) =>
            CButton('Popover', onPressed: popover.toggle, variant: .soft),
      ),
    ],
  );
}
