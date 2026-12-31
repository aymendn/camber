import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/navigation.dart';
import 'package:flutter/widgets.dart';

const transitionsPage = GalleryPage(
  id: 'transitions',
  title: 'Page transitions',
  summary: 'Moves between pages the way each platform does.',
  keywords: 'route',
  playground: transitionsPlayground,
  builder: _transitions,
);

const List<(String, CTransition)> _all = [
  ('Adaptive', CTransition.adaptive),
  ('Slide', CTransition.slide),
  ('Rise', CTransition.rise),
  ('Fade', CTransition.fade),
  (
    'Yours',
    CTransition(
      opacity: 0,
      scale: .7,
      turns: -.03,
      blur: 20,
      spring: .new(ms: 500, bounce: .25),
    ),
  ),
];

Widget _transitions(BuildContext context) => demos([
  Demo(
    title: 'Try them',
    note:
        'Open a message. With Slide, drag from the left edge to go back, like '
        'on an iPhone. Adaptive does what this device does.',
    code: '''
Navigator.push(
  context,
  CPageRoute(builder: (context) => const Details()),
);

// Comes up from the bottom, for a task of its own.
CPageRoute(
  fullscreenDialog: true,
  transition: .slide,
  builder: (context) => const Compose(),
);

// Your own. Use CMotion.page in the theme to change all pages.
CPageRoute(
  transition: const .new(
    opacity: 0,
    scale: .7,
    blur: 20,
    spring: .new(ms: 500, bounce: .25),
  ),
  builder: (context) => const Details(),
);''',
    child: Stateful<CTransition>(
      initial: CTransition.slide,
      builder: (transition, onChanged) => Column(
        spacing: 16,
        children: [
          CTabs(
            value: transition,
            onChanged: onChanged,
            tabs: [for (final (name, value) in _all) CTab(name, value: value)],
          ),
          TransitionPhone(transition: transition),
        ],
      ),
    ),
  ),
]);

/// An inbox whose messages open with a [transition].
class TransitionPhone extends StatelessWidget {
  const new({required this.transition, super.key});

  final CTransition transition;

  @override
  Widget build(BuildContext context) => _Transition(
    transition: transition,
    child: const Phone(width: 320, height: 480, child: _Inbox()),
  );
}

class _Transition extends InheritedWidget {
  const new({required this.transition, required super.child});

  final CTransition transition;

  @override
  bool updateShouldNotify(_Transition oldWidget) =>
      transition != oldWidget.transition;
}

const _messages = [
  ('Lina Haddad', 'The new screens look great'),
  ('Omar Saleh', 'Lunch on Thursday?'),
  ('Maya Chen', 'I left two comments'),
  ('Noah Weber', 'Your ticket is confirmed'),
];

class _Inbox extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return ColoredBox(
      color: theme.colors.background,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              Expanded(child: Text('Inbox', style: theme.text.xl.semibold)),
              CButton.icon(
                DemoIcon.edit.widget,
                label: 'New message',
                onPressed: () => Navigator.push(
                  context,
                  CPageRoute<void>(
                    fullscreenDialog: true,
                    transition: CTransition.slide,
                    builder: (_) => const _Compose(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          for (final (name, text) in _messages)
            CPressable.child(
              onPressed: () => Navigator.push(
                context,
                CPageRoute<void>(
                  transition: context
                      .getInheritedWidgetOfExactType<_Transition>()!
                      .transition,
                  builder: (_) => _Message(name: name, text: text),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  spacing: 12,
                  children: [
                    CAvatar(name),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.text.base.medium),
                          Text(
                            text,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.text.sm.copyWith(
                              color: theme.colors.muted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Compose extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: CTheme.of(context).colors.surface,
    child: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('New message', style: CTheme.of(context).text.xl.semibold),
        const SizedBox(height: 16),
        const CTextField(label: 'To'),
        const SizedBox(height: 16),
        CButton('Close', onPressed: () => Navigator.pop(context)),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const new({required this.name, required this.text});

  final String name;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return ColoredBox(
      color: theme.colors.surface,
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CButton.icon(
              DemoIcon.back.widget,
              size: CSize.sm,
              label: 'Back',
              onPressed: () => Navigator.pop(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                CAvatar(name, size: CSize.lg),
                Text(name, style: theme.text.lg.medium),
                Text(text, style: TextStyle(color: theme.colors.muted)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
