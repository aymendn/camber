import 'package:camber_site/button.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

class Home extends StatelessComponent {
  const new({super.key});

  @override
  Component build(BuildContext context) {
    return const .fragment([
      header([img(src: 'logo.svg', alt: 'Camber', height: 40)]),
      main_([
        h1([.text('Beautifully polished components for Flutter')]),
        p([
          .text(
            'Camber is a premium UI kit for apps that look refined and feel '
            'native, with fluid animations in every detail.',
          ),
        ]),
        p(classes: 'status', [
          .text('In development. More components are on the way.'),
        ]),
        div(classes: 'actions', [
          Button(label: 'Open playground', href: 'playground/', primary: true),
          Button(
            label: 'GitHub',
            href: 'https://github.com/aymendn/camber',
            icon: 'github.svg',
          ),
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
