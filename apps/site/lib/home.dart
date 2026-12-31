import 'dart:io';

import 'package:camber_site/button.dart';
import 'package:camber_site/docs/content.dart';
import 'package:camber_site/home/examples.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

const _package = 'https://pub.dev/packages/camber';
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

/// The shortest app, also checked by a test.
const setupCode = '''
void main() => runApp(
  CApp(
    home: CScaffold(
      title: 'Hello',
      children: [CButton('Save', onPressed: save)],
    ),
  ),
);''';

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
            Button(label: 'pub.dev', href: _package),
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
                .text(
                  'Change the accent and corner radius across every card. '
                  'In your app, scope the same theme to one screen or '
                  'a single button.',
                ),
              ]),
            ]),
            pre([
              code(id: 'theme-code', [.text(themeCode)]),
            ]),
          ]),
        ]),
        const section(classes: 'details wrap', [
          a(href: 'docs/select/', [
            h3([.text('One select, two layouts')]),
            p([.text('A sheet on phones becomes a menu on wider screens.')]),
            span([.text('Explore Select →')]),
          ]),
          a(href: 'docs/navigation-bar/', [
            h3([.text('Room to navigate')]),
            p([
              .text(
                'A bottom bar moves to the side as a rail '
                'when the window gets wider.',
              ),
            ]),
            span([.text('Explore Navigation bar →')]),
          ]),
          a(href: 'docs/accessibility/', [
            h3([.text('More ways to interact')]),
            p([
              .text(
                'Use a keyboard or screen reader, '
                'enlarge text or reduce motion.',
              ),
            ]),
            span([.text('Accessibility guide →')]),
          ]),
        ]),
        const section(classes: 'motion wrap', [
          h2([.text('Try the gestures')]),
          p(classes: 'lead', [
            .text(
              'Drag slowly, pause, then let go. Springs carry the motion '
              'from where your finger left off.',
            ),
          ]),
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
                'Camber is in early development, so expect breaking changes.',
              ),
            ]),
            div(classes: 'pair', [
              div([
                h3([.text('Add Camber to your app')]),
                pre([
                  code([.text('flutter pub add camber')]),
                ]),
                a(href: _package, [.text('View on pub.dev →')]),
              ]),
              div([
                h3([.text('Start with a page')]),
                pre([
                  code([.text(setupCode)]),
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
              for (final group in groups)
                if (_components.any((doc) => doc.group == group))
                  section([
                    h3([.text(group)]),
                    for (final doc in _components.where(
                      (doc) => doc.group == group,
                    ))
                      a(href: doc.path, [.text(doc.title)]),
                  ]),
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
