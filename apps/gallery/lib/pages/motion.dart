import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const motionPage = GalleryPage(
  id: 'motion',
  title: 'Motion',
  summary: 'Decides how everything moves, and lets you add your own.',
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
  Demo(
    title: 'Your own widgets',
    note: 'CReveal makes room while something comes and goes.',
    code: '''
CReveal(
  visible: saved,
  transition: const .new(opacity: 0, scale: .6, spring: .pop),
  child: const CAlert('Saved'),
);''',
    child: Stateful<bool>(
      initial: true,
      builder: (visible, onChanged) => Column(
        children: [
          CReveal(
            visible: visible,
            transition: const .new(opacity: 0, scale: .6, spring: .pop),
            child: const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: CAlert('Saved'),
            ),
          ),
          CButton(
            visible ? 'Hide' : 'Show',
            onPressed: () => onChanged(!visible),
            variant: .soft,
          ),
        ],
      ),
    ),
  ),
]);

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
