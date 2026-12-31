import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A static preview that can be replaced in place by the gallery.
class Example extends StatelessComponent {
  const new(this.page, this.description, {this.demo, super.key});

  final String page;
  final String description;
  final int? demo;

  @override
  Component build(BuildContext context) => div(
    classes: 'example $page',
    attributes: {'data-page': page, if (demo != null) 'data-demo': '$demo'},
    [
      .element(
        tag: 'picture',
        children: [
          if (page == 'showcase')
            const .element(
              tag: 'source',
              attributes: {
                'media': '(max-width: 739px)',
                'srcset': 'narrow-light.webp',
              },
            ),
          if (page == 'showcase')
            const .element(
              tag: 'source',
              attributes: {
                'media': '(max-width: 900px)',
                'srcset': 'mid-light.webp',
              },
            ),
          img(
            src: '$page-light.webp',
            alt: description,
            attributes: {
              if (demo != null) 'loading': 'lazy' else 'fetchpriority': 'high',
            },
          ),
        ],
      ),
      a(href: 'playground/?c=$page', classes: 'launch', const [
        span([.text('Try it live')]),
      ]),
    ],
  );
}

const _accents = {
  'Blue': '2954F5',
  'Violet': '7C3AED',
  'Pink': 'EC4899',
  'Orange': 'F97316',
  'Green': '16A34A',
};

const themeCode = '''
CApp(
  mode: .light,
  theme: const CThemeData(
    accent: .new(0xFF2954F5),
    radius: 24,
  ),
  home: const HomePage(),
)''';

class ThemeControls extends StatelessComponent {
  const new({super.key});

  @override
  Component build(BuildContext context) => div(classes: 'controls', [
    div(classes: 'swatches', [
      for (final entry in _accents.entries)
        button(
          attributes: {
            'aria-label': '${entry.key} accent',
            'aria-pressed': '${entry.key == 'Blue'}',
            'data-accent': entry.value,
            'style': '--swatch: #${entry.value}',
          },
          const [],
        ),
    ]),
    const label([
      .text('Radius '),
      span(id: 'amount', [.text('24')]),
      .element(
        tag: 'input',
        attributes: {
          'type': 'range',
          'min': '0',
          'max': '36',
          'value': '24',
          'aria-label': 'Corner radius',
        },
      ),
    ]),
    div(classes: 'modes', [
      for (final mode in ['Light', 'Dark'])
        button(
          attributes: {
            'data-mode': mode.toLowerCase(),
            'aria-pressed': '${mode == 'Light'}',
          },
          [.text(mode)],
        ),
    ]),
  ]);
}
