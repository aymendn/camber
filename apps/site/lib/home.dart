import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class Home extends StatelessComponent {
  const new({super.key});

  @override
  Component build(BuildContext context) {
    return const .fragment([
      header([img(src: 'logo.svg', alt: 'Camber', height: 40)]),
      main_([
        h1([.text('Flutter components with a spring in them')]),
        p([
          .text(
            'A mobile-first UI kit with crisp curves and real spring motion. '
            'No Material or Cupertino underneath.',
          ),
        ]),
        p(classes: 'status', [
          .text('In development. The bottom sheet is up first.'),
        ]),
      ]),
      // The logo's three layers, rising into place as the page loads.
      div(
        classes: 'curve',
        attributes: {'aria-hidden': 'true'},
        [div([]), div([]), div([])],
      ),
    ]);
  }
}
