import 'package:jaspr/dom.dart';

const _title = 'Camber — Beautifully polished components for Flutter';
const _image = 'https://aymendn.github.io/camber/camber.png';
const _description =
    'Try real Flutter components, change their theme and see the Dart code.';

const homeHead = [
  meta(attributes: {'property': 'og:title'}, content: _title),
  meta(attributes: {'property': 'og:type'}, content: 'website'),
  meta(attributes: {'property': 'og:description'}, content: _description),
  meta(attributes: {'property': 'og:image'}, content: _image),
  meta(attributes: {'property': 'og:image:width'}, content: '1200'),
  meta(attributes: {'property': 'og:image:height'}, content: '630'),
  meta(
    attributes: {'property': 'og:image:alt'},
    content: 'Camber card controls',
  ),
  meta(name: 'twitter:card', content: 'summary_large_image'),
  meta(name: 'twitter:title', content: _title),
  meta(name: 'twitter:description', content: _description),
  meta(name: 'twitter:image', content: _image),
];
