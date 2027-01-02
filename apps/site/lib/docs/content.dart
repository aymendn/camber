import 'dart:convert';
import 'dart:io';

import 'package:camber_site/docs/api.dart';
import 'package:camber_site/docs/highlight.dart';
import 'package:html/dom.dart';
import 'package:html/parser.dart';
import 'package:markdown/markdown.dart' show ExtensionSet, markdownToHtml;
import 'package:yaml/yaml.dart';

/// The public project URL, also used outside the browser in Markdown.
const origin = 'https://aymendn.github.io/camber/';

/// Ordered by reading path. Each page declares its own position in a group.
const groupIcons = {
  'Start': 'M3 11 L12 3 L21 11 M5 10 V21 H10 V14 H14 V21 H19 V10',
  'Theming':
      'M12 3 C0 3 0 21 12 21 H14 C18 21 12 14 18 14 C24 14 21 3 12 3 Z '
      'M7 11 H8 M10 7 H11 M15 8 H16',
  'Actions': 'M13 2 L4 14 H11 L10 22 L20 9 H13 Z',
  'Forms': 'M4 3 H20 V21 H4 Z M8 8 H16 M8 12 H16 M8 16 H12',
  'Dates': 'M3 6 H21 V21 H3 Z M3 11 H21 M8 3 V8 M16 3 V8 M8 16 H10',
  'App structure': 'M3 4 H21 V20 H3 Z M3 9 H21 M10 9 V20',
  'Gestures': 'M3 12 H21 M8 7 L3 12 L8 17 M16 7 L21 12 L16 17',
  'Navigation': 'M21 3 L14 21 L11 13 L3 10 Z',
  'Overlays': 'M8 8 H21 V21 H8 Z M4 16 H3 V3 H16 V4',
  'Display':
      'M3 3 H10 V10 H3 Z M14 3 H21 V10 H14 Z '
      'M3 14 H10 V21 H3 Z M14 14 H21 V21 H14 Z',
  'AI':
      'M12 3 L14 10 L21 12 L14 14 L12 21 L10 14 L3 12 L10 10 Z '
      'M19 3 V7 M17 5 H21',
  'Feedback': 'M4 17 H20 L18 14 V10 C18 1 6 1 6 10 V14 Z M10 21 H14 M12 2 V3',
  'Guides': 'M12 6 Q7 3 2 5 V19 Q7 17 12 20 Q17 17 22 19 V5 Q17 3 12 6 V20',
};

/// The same order drives the documentation and playground navigation.
final List<String> groups = groupIcons.keys.toList(growable: false);

/// Source and derived artifacts for a single document.
class Doc {
  new _(this.slug, this._meta, this.source);

  /// Reads and validates front matter.
  factory read(File file) {
    final parts = file.readAsStringSync().split(
      RegExp(r'^---\s*$', multiLine: true),
    );
    final meta = loadYaml(parts[1]) as YamlMap;
    final slug = file.uri.pathSegments.last.split('.').first;
    final doc = Doc._(slug, meta, parts[2].trim());
    if (!groups.contains(doc.group)) {
      throw FormatException('Invalid group in $file');
    }
    return doc;
  }

  final YamlMap _meta;

  /// File stem.
  final String slug;

  /// Markdown body.
  final String source;

  /// Display title.
  String get title => _meta['title'] as String;

  /// Navigation section.
  String get group => _meta['group'] as String;

  /// Order within the section.
  int get order => groups.indexOf(group) * 1000 + (_meta['order'] as int);

  /// Lead sentence and search description.
  String get description => _meta['description'] as String;

  /// Gallery id for interactive examples.
  String? get example => _meta['example'] as String?;

  /// Optional example within a gallery page.
  int? get demo => _meta['demo'] as int?;

  /// Site-relative URL.
  String get path => slug == 'introduction' ? 'docs/' : 'docs/$slug/';

  /// Published plain text version.
  String get rawPath => 'docs/$slug.md';

  /// Outline, keyed by fragment.
  final headings = <String, String>{};
  final _search = <String, String>{};

  /// Complete Markdown with expanded tables.
  late final String raw;

  /// Rendered article.
  late final String html;

  void _compile(Api api) {
    final expanded = source
        .replaceAllMapped(
          RegExp(r'^<Api name="(\w+)"\s*/>$', multiLine: true),
          (m) => api.describe(m[1]!),
        )
        .replaceAllMapped(
          RegExp(r'^<Screen name="(\w+)"\s*/>$', multiLine: true),
          (m) => _screen(m[1]!),
        );
    if (expanded.contains('<Api ') || expanded.contains('<Screen ')) {
      throw FormatException('Invalid API tag in $slug');
    }
    raw = '# $title\n\n$description\n\n$expanded\n'
        .replaceAll('](docs/', '](${origin}docs/')
        .replaceAll('](playground/', '](${origin}playground/');
    final fragment = parseFragment(
      markdownToHtml(expanded, extensionSet: ExtensionSet.gitHubFlavored),
    );
    for (final h in fragment.querySelectorAll('h2,h3,h4')) {
      final id = h.text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-');
      h.id = id;
      _search[id] = h.text;
      if (h.localName == 'h2') headings[id] = h.text;
      if (h.text.endsWith('Style') && h.localName == 'h3') {
        final summary = Element.tag('summary');
        final body = Element.tag('div');
        final details = Element.tag('details')
          ..id = id
          ..append(summary)
          ..append(body);
        h.replaceWith(details);
        while (details.nextElementSibling != null) {
          final next = details.nextElementSibling!;
          if (['h2', 'h3'].contains(next.localName)) break;
          body.append(next);
        }
        h.attributes.remove('id');
        final count = body.querySelectorAll('tbody tr').length;
        summary
          ..append(h)
          ..append(
            Element.tag('small')
              ..text = '$count ${count == 1 ? 'property' : 'properties'}',
          )
          ..append(
            Element.html(
              '<svg viewBox="0 0 24 24"><path d="m6 9 6 6 6-6"/></svg>',
            ),
          );
      }
    }
    for (final pre in fragment.querySelectorAll('pre')) {
      final code = pre.querySelector('code')!;
      if (code.classes.contains('language-dart')) {
        highlight(code);
      } else {
        code.text = code.text.trimRight();
      }
      final block = Element.tag('div')..className = 'code';
      pre.replaceWith(block);
      block
        ..append(pre)
        ..append(Element.tag('button')..text = 'Copy');
    }
    // Jaspr indents every line of raw HTML, which would shift code samples.
    html = fragment.outerHtml.replaceAllMapped(
      RegExp('<pre>.*?</pre>', dotAll: true),
      (m) => m[0]!.replaceAll('\n', '&#10;'),
    );
  }
}

/// The code of a screen in the gallery, without the notes for its linter.
String _screen(String name) {
  final code = File('../gallery/lib/screens/$name.dart').readAsStringSync();
  return '```dart\n${code.substring(code.indexOf('import ')).trim()}\n```';
}

/// Builds one set of documents and companion files per server process.
class Library {
  new() {
    final api = Api();
    for (final doc in pages) {
      doc._compile(api);
      files[doc.rawPath] = doc.raw;
    }
    files['docs/search.json'] = jsonEncode([
      for (final doc in pages) ...[
        [doc.title, doc.path],
        for (final h in doc._search.entries)
          ['${doc.title} / ${h.value}', '${doc.path}#${h.key}'],
      ],
    ]);
    files['llms.txt'] = [
      '# Camber',
      '',
      '> Flutter widgets, themes and page transitions.',
      '',
      '## Documentation',
      '',
      for (final doc in pages)
        '- [${doc.title}]($origin${doc.rawPath}): ${doc.description}',
    ].join('\n');
    files['sitemap.xml'] = [
      '<?xml version="1.0" encoding="UTF-8"?>',
      '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
      for (final path in ['', 'playground/', ...pages.map((p) => p.path)])
        '<url><loc>$origin$path</loc></url>',
      '</urlset>',
    ].join('\n');
  }

  /// All navigation entries.
  final List<Doc> pages =
      Directory('content/docs')
          .listSync()
          .whereType<File>()
          .where((file) => file.path.endsWith('.md'))
          .map(Doc.read)
          .toList()
        ..sort((a, b) {
          final order = a.order.compareTo(b.order);
          return order == 0 ? a.slug.compareTo(b.slug) : order;
        });

  /// Non-HTML routes.
  final files = <String, String>{};
}
