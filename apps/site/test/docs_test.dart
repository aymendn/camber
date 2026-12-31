import 'dart:convert';
import 'dart:io';

import 'package:camber_site/docs/api.dart';
import 'package:camber_site/docs/content.dart';
import 'package:camber_site/docs/highlight.dart';
import 'package:camber_site/docs/site.dart';
import 'package:html/dom.dart' as html;
import 'package:html/parser.dart';
import 'package:jaspr/server.dart';
import 'package:test/test.dart';

import '../tool/navigation.dart';
import '../tool/skill.dart';

void main() {
  Jaspr.initializeApp();
  final library = Library();

  test('playground navigation follows the docs', () {
    expect(
      File(navigationPath).readAsStringSync(),
      navigationSource(library),
      reason: 'Run dart run tool/navigation.dart in apps/site.',
    );
  });

  test('unknown API references fail the build', () {
    expect(() => Api().describe('CUnknown'), throwsStateError);
  });

  test('code samples keep their text and gain colors', () async {
    final page = library.pages.firstWhere((p) => p.slug == 'text-field');
    final response = await renderComponent(document(library, page));
    final dom = parse(utf8.decode(response.body));
    final code = dom.querySelector('pre code')!;
    expect(page.source, contains('```dart\n${code.text}\n```'));
    expect(code.querySelector('.type')?.text, 'CTextField');
    expect(code.querySelector('.label')?.text, 'label');
    expect(code.querySelector('.string')?.text, "'Email'");
  });

  test('highlighting tells keywords from members', () {
    const source = r"""
// A note.
@override
Future<void> save() async {
  final int count = 0x10; /* why */
  await toast.show('Saved $count', delay: null);
}""";
    final code = html.Element.tag('code')..text = source;
    highlight(code);
    expect(code.text, source);
    expect(
      [for (final e in code.children) '${e.className} ${e.text}'],
      containsAllInOrder([
        'comment // A note.',
        'function override',
        'type Future',
        'keyword void',
        'function save',
        'control async',
        'keyword final',
        'type int',
        'number 0x10',
        'comment /* why */',
        'control await',
        'function show',
        'label delay',
        'literal null',
      ]),
    );
  });

  test('the skill for coding agents has the current docs', () {
    for (final MapEntry(key: path, value: text) in skillFiles().entries) {
      final file = File(path);
      expect(
        file.existsSync() ? file.readAsStringSync() : null,
        text,
        reason: 'Run `dart run tool/skill.dart` to update $path.',
      );
    }
  });

  test('all pages render and local links resolve', () async {
    final paths = {'', 'playground/', ...library.files.keys};
    final ids = <String, Set<String>>{};
    final links = <String>{};
    for (final page in library.pages) {
      expect(paths.add(page.path), isTrue);
      final response = await renderComponent(document(library, page));
      expect(response.statusCode, 200);
      final dom = parse(utf8.decode(response.body));
      expect(dom.querySelector('h1')?.text, page.title);
      expect(
        dom
            .querySelectorAll('nav h2 svg path')
            .map((path) => path.attributes['d']),
        orderedEquals(groupIcons.values),
      );
      expect(dom.querySelectorAll('article h2'), isNotEmpty);
      final copy = dom.querySelector('.copy')!;
      expect(library.files, contains(copy.attributes['data-md']));
      expect(copy.attributes['data-url'], page.path);
      ids[page.path] = dom.querySelectorAll('[id]').map((e) => e.id).toSet();
      for (final link in dom.querySelectorAll('a')) {
        links.add(link.attributes['href']!);
      }
      if (!{'Start', 'Theming', 'Guides'}.contains(page.group)) {
        expect(page.source, contains('<Api name="'), reason: page.path);
        expect(dom.querySelectorAll('article table'), isNotEmpty);
        expect(dom.querySelectorAll('iframe'), hasLength(1));
      }
    }
    for (final link in links) {
      final uri = Uri.parse(origin).resolve(link);
      if (!uri.toString().startsWith(origin)) continue;
      final path = uri.path.substring(Uri.parse(origin).path.length);
      expect(paths, contains(path), reason: link);
      if (uri.hasFragment) expect(ids[path], contains(uri.fragment));
    }
  });
}
