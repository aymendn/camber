import 'dart:convert';

import 'package:camber_site/docs/content.dart';
import 'package:jaspr/dom.dart';
import 'package:jaspr/server.dart';

/// Register the static routes before Jaspr finishes rendering the home page.
void registerDocs() {
  final library = Library();
  ServerApp.addMiddleware(
    (next) => (request) async {
      final path = request.url.path;
      if (path.isEmpty) {
        await Future.wait([
          for (final route in [
            '404.html',
            ...library.pages.map((doc) => doc.path),
            ...library.files.keys,
          ])
            ServerApp.requestRouteGeneration('/$route'),
        ]);
        return await next(request);
      }
      if (library.files[path] case final file?) {
        final mime = switch (path.split('.').last) {
          'json' => 'application/json',
          'xml' => 'application/xml',
          'md' => 'text/markdown',
          _ => 'text/plain',
        };
        return Response.ok(
          file,
          headers: {'content-type': '$mime; charset=utf-8'},
        );
      }
      if (!path.startsWith('docs/') && path != '404.html') {
        return await next(request);
      }
      final doc = library.pages
          .where((page) => page.path == path || page.path == '$path/')
          .firstOrNull;
      final response = await renderComponent(
        document(library, doc),
        request: request,
      );
      return Response(
        doc == null && path != '404.html' ? 404 : response.statusCode,
        body: response.body,
        headers: response.headers,
      );
    },
  );
}

/// Render a complete document with a project-relative base on GitHub Pages.
Component document(Library library, Doc? doc) => Document(
  lang: 'en',
  // ignore: avoid_redundant_argument_values, differs in release builds
  base: kDebugMode ? '/' : '/camber/',
  title: '${doc?.title ?? 'Page not found'} · Camber Docs',
  meta: {
    'description': doc?.description ?? 'Find your way back to Camber.',
    if (doc == null) 'robots': 'noindex',
  },
  head: [
    const RawText('''
<script>
let root=document.documentElement, system=matchMedia('(prefers-color-scheme: dark)'), preference;
try { preference=localStorage.getItem('camber-docs') } catch {}
function applyTheme() {
  root.dataset.mode=preference || (system.matches?'dark':'light')
}
applyTheme()
</script>'''),
    if (doc != null) link(rel: 'canonical', href: '$origin${doc.path}'),
    const link(rel: 'icon', href: 'favicon.svg'),
    const link(rel: 'stylesheet', href: 'docs.css'),
    const RawText('<script defer src="docs.js"></script>'),
  ],
  body: RawText(_layout(library.pages, doc)),
);

String _layout(List<Doc> pages, Doc? doc) {
  const escape = HtmlEscape();
  final i = doc == null ? -1 : pages.indexOf(doc);
  final nav = StringBuffer();
  for (final group in groups) {
    nav.write(
      '<h2><svg aria-hidden="true" viewBox="0 0 24 24"> '
      '<path d="${groupIcons[group]}"/></svg>$group</h2>',
    );
    for (final p in pages.where((p) => p.group == group)) {
      final current = p == doc ? 'aria-current="page"' : '';
      nav.write('<a href="${p.path}" $current>${escape.convert(p.title)}</a>');
    }
  }
  String adjacent(Doc p, {required bool next}) =>
      '''
<a class="${next ? 'next' : 'prev'}" href="${p.path}">
<small>${next ? 'Next' : 'Previous'}</small>${escape.convert(p.title)} ${next ? '→' : ''}</a>''';
  return '''
<a class="skip" href="${doc?.path ?? '404.html'}#main">Skip to content</a>
<header><div>
<button id="menu" aria-label="Open navigation" aria-expanded="false" aria-controls="nav">
<svg viewBox="0 0 24 24"><path d="M3 7h18M3 17h18"/></svg></button>
<a href="./"><img src="logo.svg" width="126" alt="Camber"></a>
<a class="docs" href="docs/">Docs</a>
<a class="play" href="playground/">Playground</a>
<button id="find" aria-label="Search documentation">
<svg viewBox="0 0 24 24"><circle cx="10" cy="10" r="7"/><path d="m15 15 6 6"/></svg>
<span>Search docs</span><kbd>/</kbd></button>
<button id="theme" aria-label="Toggle color theme">
<svg viewBox="0 0 24 24"><path class="moon" d="M21 14A9 9 0 0 1 10 3a9 9 0 1 0 11 11Z"/>
<g class="sun"><circle cx="12" cy="12" r="4"/><path d="M12 2v2m0 16v2M2 12h2m16 0h2M5 5l1 1m12 12 1 1M5 19l1-1M18 6l1-1"/></g></svg></button>
<a class="git" href="https://github.com/aymendn/camber"><img width="20" src="github.svg" alt="GitHub"></a>
</div></header>
<div class="layout">
<nav id="nav" aria-label="Documentation">
<a class="mobile" href="playground/">Playground ↗</a>$nav</nav>
<main id="main">
${doc == null ? '<h1>Page not found</h1><p><a href="docs/">Return to the documentation</a></p>' : '''
<div class="top"><div class="section">${doc.group}</div>${_copyMenu(doc)}</div>
<h1>${escape.convert(doc.title)}</h1>
<p class="lead">${escape.convert(doc.description)}</p>
${doc.example == null ? '' : '''
<div class="preview"><span>Loading example…</span>
<iframe title="${escape.convert(doc.title)} example" loading="lazy"
data-url="playground/?c=${doc.example}&amp;embed=1${doc.demo == null ? '' : '&amp;demo=${doc.demo}'}"></iframe></div>
<noscript><a href="playground/?c=${doc.example}">Open example</a></noscript>'''}
<article>${doc.html}</article>
<footer>${i > 0 ? adjacent(pages[i - 1], next: false) : ''}
${i + 1 < pages.length ? adjacent(pages[i + 1], next: true) : ''}</footer>'''}
</main>
<aside><h2>On this page</h2>
${doc?.headings.entries.map((h) => '<a href="${doc.path}#${h.key}">${escape.convert(h.value)}</a>').join() ?? ''}
</aside>
</div>
<dialog aria-label="Search documentation">
<input type="search" aria-label="Search docs" placeholder="Search docs…" autofocus>
<div id="results"></div><small>↑ ↓ Navigate　 Enter Open　 Esc Close</small>
</dialog>''';
}

/// Hands the page to people and agents, as Markdown or as a link.
String _copyMenu(Doc doc) {
  final prompt = Uri.encodeQueryComponent(
    'Read $origin${doc.rawPath} so I can ask questions about it.',
  );
  String icon(String paths) =>
      '<svg viewBox="0 0 24 24" aria-hidden="true">$paths</svg>';
  String label(String title, String note) =>
      '<span>$title<small>$note</small></span>';
  final copy = icon(
    '<rect x="8" y="8" width="13" height="13" rx="3"/> '
    '<path d="M16 8V6a3 3 0 0 0-3-3H6a3 3 0 0 0-3 3v7a3 3 0 0 0 3 3h2"/>',
  );
  final chat = icon('<path d="M20 4H4v13h4v4l5-4h7ZM8 9h8M8 13h5"/>');
  String external(String title, String url) =>
      '''
<a role="menuitem" tabindex="-1" target="_blank" rel="noopener" href="$url$prompt">
$chat${label('$title ↗', 'Ask questions about this page')}</a>''';
  return '''
<div class="copy" data-md="${doc.rawPath}" data-url="${doc.path}">
<button data-copy="md">$copy<span aria-live="polite">Copy page</span></button>
<button class="more" aria-label="More page actions" aria-haspopup="menu" aria-expanded="false" aria-controls="page-menu">
${icon('<path d="m6 9 6 6 6-6"/>')}</button>
<div id="page-menu" role="menu" aria-label="Page actions">
<button role="menuitem" tabindex="-1" data-copy="md">
$copy${label('Copy page', 'Copy as Markdown for agents')}</button>
<button role="menuitem" tabindex="-1" data-copy="link">
${icon('<path d="M10 14a4 4 0 0 0 6 0l4-4a4 4 0 0 0-6-6l-1 1m1 5a4 4 0 0 0-6 0l-4 4a4 4 0 0 0 6 6l1-1"/>')}${label('Copy link', 'Copy the address of this page')}</button>
<a role="menuitem" tabindex="-1" target="_blank" href="${doc.rawPath}">
${icon('<path d="M3 5h18v14H3ZM7 15V9l3 3 3-3v6m4-6v6m-2-2 2 2 2-2"/>')}${label('View as Markdown ↗', 'Open the plain text version')}</a>
${external('Open in ChatGPT', 'https://chatgpt.com/?q=')}
${external('Open in Claude', 'https://claude.ai/new?q=')}
</div></div>''';
}
