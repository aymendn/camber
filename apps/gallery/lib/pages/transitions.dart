import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const transitionsPage = GalleryPage(
  id: 'transitions',
  title: 'Page transitions',
  summary: 'Moves between pages the way each platform does.',
  builder: _transitions,
);

const List<(String, CTransition)> _all = [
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
        'on an iPhone.',
    code: '''
Navigator.push(
  context,
  CPageRoute(builder: (context) => const Details()),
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
          _Phone(transition: transition),
        ],
      ),
    ),
  ),
]);

/// A small app in a frame, with its own pages.
class _Phone extends StatefulWidget {
  const new({required this.transition});

  final CTransition transition;

  @override
  State<_Phone> createState() => _PhoneState();
}

class _PhoneState extends State<_Phone> {
  final GlobalKey<NavigatorState> _navigator = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Container(
      width: 320,
      height: 480,
      decoration: ShapeDecoration(
        shape: const CShape(36),
        shadows: theme.shadows.overlay,
      ),
      child: ClipRSuperellipse(
        borderRadius: BorderRadius.circular(36),
        child: MediaQuery.removePadding(
          context: context,
          removeTop: true,
          removeBottom: true,
          child: _Transition(
            transition: widget.transition,
            // Lets the back button of Android go back in here first.
            child: NavigatorPopHandler<void>(
              onPopWithResult: (_) => _navigator.currentState!.maybePop(),
              child: Navigator(
                key: _navigator,
                onGenerateRoute: (settings) => CPageRoute<void>(
                  settings: settings,
                  transition: CTransition.slide,
                  builder: (_) => const _Inbox(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
          Text('Inbox', style: theme.text.xl.semibold),
          const SizedBox(height: 12),
          for (final (name, text) in _messages)
            CPressable(
              onPressed: () => Navigator.push(
                context,
                CPageRoute<void>(
                  transition: context
                      .getInheritedWidgetOfExactType<_Transition>()!
                      .transition,
                  builder: (_) => _Message(name: name, text: text),
                ),
              ),
              builder: (context, state) => Padding(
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
