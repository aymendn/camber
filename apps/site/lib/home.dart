import 'dart:io';

import 'package:camber_site/button.dart';
import 'package:camber_site/docs/content.dart';
import 'package:camber_site/home/examples.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

const _repo = 'https://github.com/aymendn/camber';

// The docs declare the live examples, including shared gallery pages.
final List<Doc> _components =
    Directory('content/docs')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.md'))
        .map(Doc.read)
        .where((doc) => doc.example != null)
        .toList()
      ..sort((left, right) => left.title.compareTo(right.title));

const _links = [
  a(href: 'docs/', [.text('Docs')]),
  a(href: 'playground/', [.text('Playground')]),
  a(href: _repo, [
    img(src: 'github.svg', alt: ''),
    span([.text('GitHub')]),
  ]),
];

const _dependency =
    '''
dependencies:
  camber:
    git:
      url: $_repo.git
      path: packages/camber''';

const _setup = '''
final themes = CThemeController();

WidgetsApp(
  color: const Color(0xFF0A0A0B),
  pageRouteBuilder: CPageRoute.from,
  builder: (context, child) =>
      CThemeRoot(controller: themes, child: child!),
  home: const Home(),
)''';

class Home extends StatelessComponent {
  const new({super.key});

  @override
  Component build(BuildContext context) => div(
    classes: 'landing',
    attributes: const {'tabindex': '-1'},
    [
      const header(classes: 'wrap', [
        img(src: 'logo.svg', alt: 'Camber', height: 26),
        nav(_links),
      ]),
      main_([
        const section(classes: 'intro', [
          h1([
            .text('Beautifully polished '),
            br(),
            .text('components for Flutter'),
          ]),
          p([.text('Built from scratch, without Material or Cupertino.')]),
          div(classes: 'actions', [
            Button(
              label: 'Open playground',
              href: 'playground/',
              primary: true,
            ),
            Button(label: 'Docs', href: 'docs/'),
            Button(label: 'GitHub', href: _repo, icon: 'github.svg'),
          ]),
          div(
            classes: 'curve',
            attributes: {'aria-hidden': 'true'},
            [div([]), div([]), div([])],
          ),
        ]),
        const section(classes: 'studio', [
          div(classes: 'stage wrap', [
            Example(
              'showcase',
              'Notification switches, a daily spending limit '
                  'and receipt tracking',
            ),
            ThemeControls(),
          ]),
          div(classes: 'theme wrap', [
            div([
              h2([.text('Make it yours')]),
              p([
                .text('Change the accent, corners or mode across every card.'),
              ]),
            ]),
            pre([
              code(id: 'theme-code', [.text(themeCode)]),
            ]),
          ]),
        ]),
        const section(classes: 'motion wrap', [
          h2([.text('Try the gestures')]),
          div(classes: 'pair', [
            article([
              h3([.text('Bottom sheet')]),
              p([
                .text('Drag the sheet up, then keep going to scroll the list.'),
              ]),
              Example('sheet', 'A ride picker in a draggable sheet', demo: 1),
            ]),
            article([
              h3([.text('Swipe back')]),
              p([
                .text(
                  'Open a message in Slide mode, then drag from the left edge.',
                ),
              ]),
              Example(
                'transitions',
                'Inbox with three page transitions',
                demo: 0,
              ),
            ]),
          ]),
        ]),
        const section(classes: 'setup', [
          div(classes: 'wrap', [
            h2([.text('Get started')]),
            p([
              .text(
                'Camber is in early development and isn’t on pub.dev yet. '
                'Expect breaking changes.',
              ),
            ]),
            div(classes: 'pair', [
              div([
                h3([.text('Add Camber to pubspec.yaml')]),
                pre([
                  code([.text(_dependency)]),
                ]),
              ]),
              div([
                h3([.text('Wrap your navigator in CThemeRoot')]),
                pre([
                  code([.text(_setup)]),
                ]),
              ]),
            ]),
            a(href: 'docs/', [.text('Read the docs →')]),
          ]),
        ]),
        section(classes: 'directory', [
          div(classes: 'index wrap', [
            const h2([.text('All components')]),
            div([
              for (final doc in _components)
                a(href: doc.path, [.text(doc.title)]),
            ]),
          ]),
        ]),
      ]),
      const footer([
        div(classes: 'wrap', [
          a(href: '$_repo/blob/main/LICENSE', [.text('MIT license')]),
          nav(_links),
        ]),
      ]),
      const script(src: 'home.js', defer: true),
    ],
  );
}
