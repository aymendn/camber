import 'package:camber_site/home.dart';
import 'package:camber_site/main.server.options.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

const _description =
    'A premium Flutter UI kit with polished, native-feeling components '
    'and fluid animations.';

void main() {
  Jaspr.initializeApp(options: defaultServerOptions);
  runApp(
    const Document(
      // GitHub Pages serves the site from /camber/.
      // ignore: avoid_redundant_argument_values, differs in release builds
      base: kDebugMode ? '/' : '/camber/',
      title: 'Camber UI',
      lang: 'en',
      meta: {'description': _description, 'theme-color': '#0A0A0B'},
      head: [
        link(rel: 'icon', type: 'image/svg+xml', href: 'favicon.svg'),
        link(rel: 'preconnect', href: 'https://fonts.googleapis.com'),
        link(
          rel: 'stylesheet',
          href: 'https://fonts.googleapis.com/css2?family=Figtree:wght@400;500;700&display=swap',
        ),
        link(rel: 'stylesheet', href: 'styles.css'),
      ],
      body: Home(),
    ),
  );
}
