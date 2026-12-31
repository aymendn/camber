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
]);

class _RevealDemo extends StatefulWidget {
  const new();

  @override
  State<_RevealDemo> createState() => _RevealDemoState();
}

class _RevealDemoState extends State<_RevealDemo> {
  bool _visible = true;
  CTransition _transition = CTransition.reveal;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 16,
    children: [
      CTabs<CTransition>(
        value: _transition,
        onChanged: (value) => setState(() => _transition = value),
        tabs: [for (final (name, value) in _reveals) CTab(name, value: value)],
      ),
      Column(
        children: [
          CReveal(
            visible: _visible,
            animateOnMount: true,
            delay: const Duration(milliseconds: 150),
            transition: _transition,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: CAlert(
                'Changes saved',
                description: 'Your preferences are synced across devices.',
                color: CColor.success,
                trailing: CButton(
                  'Undo',
                  size: CSize.sm,
                  variant: CVariant.soft,
                  color: CColor.success,
                  onPressed: () => setState(() => _visible = false),
                ),
              ),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            runSpacing: 8,
            children: [
              CButton(
                _visible ? 'Hide' : 'Show',
                leading: CSpringBuilder(
                  target: _visible ? 1 : 0,
                  builder: (context, value, child) => Transform.rotate(
                    angle: value * math.pi / 4,
                    child: child,
                  ),
                  child: DemoIcon.plus.widget,
                ),
                onPressed: () => setState(() => _visible = !_visible),
                variant: CVariant.soft,
              ),
              CReveal(
                visible: _visible,
                axis: Axis.horizontal,
                animateOnMount: true,
                delay: const Duration(milliseconds: 150),
                transition: const CTransition(
                  opacity: 0,
                  scale: .92,
                  blur: 4,
                  spring: CSpring.press,
                ),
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
        ],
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
