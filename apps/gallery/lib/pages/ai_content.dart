import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> aiContentPages = [
  GalleryPage(
    id: 'markdown',
    title: 'Markdown',
    summary: 'Shows a formatted reply, also while it is still arriving.',
    keywords: 'ai chat stream text rich table list link',
    playground: _markdownPlayground,
    builder: _markdown,
  ),
  GalleryPage(
    id: 'code-block',
    title: 'Code block',
    summary: 'Shows code with its language and a button that copies it.',
    keywords: 'ai chat snippet copy clipboard',
    playground: _codePlayground,
    builder: _code,
  ),
];

// Markdown

const _samples = {
  'Text':
      '## Release notes\n\n'
      'Drafts can now be **previewed** before you publish them. '
      'Read the [guide](https://example.com/guide) first.',
  'List':
      'Before you publish:\n\n'
      '1. Preview the draft\n2. Check its sources\n3. Approve it',
  'Table': '| Plan | Drafts |\n|---|--:|\n| Free | 3 |\n| Team | 50 |',
  'Code': 'Add the package:\n\n```bash\nflutter pub add camber_ai\n```',
};

Playground _markdownPlayground(BuildContext context) {
  final sample = PlaygroundChoice<String>('Content', 'Text', {
    for (final name in _samples.keys) name: name,
  });
  const links = PlaygroundToggle('Links', true);
  const selectable = PlaygroundToggle('Selectable', true, param: 'selectable');
  const spacing = PlaygroundSlider('Space between blocks', 12, max: 32);
  const opened = PlaygroundState<String?>('Opened', null);
  return Playground(
    controls: [sample, links, selectable, spacing, opened],
    builder: (context, v) => Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        CMarkdown(
          _samples[v(sample)]!,
          selectable: v(selectable),
          onLinkTap: v(links) ? (href) => v.set(opened, href) : null,
          style: .new(spacing: v(spacing)),
        ),
        if (v(opened) case final href? when v(links)) _Note('Opened $href'),
      ],
    ),
    code: (v) {
      final space = v(spacing).round();
      return codeFile(
        [aiImport, widgetsImport],
        v(links)
            ? 'Widget reply(String text, ValueChanged<String> openLink)'
            : 'Widget reply(String text)',
        v.write('CMarkdown', [
          'text',
          if (v(links)) 'onLinkTap: openLink',
          if (space != 12) writeStyle(['spacing: $space']),
        ]),
      );
    },
  );
}

Widget _markdown(BuildContext context) => demos(const [
  Demo(
    title: 'A reply that is arriving',
    note: 'New text fades in, and what is already there stays still.',
    child: _Stream(),
  ),
  Demo(
    title: 'Everything it can show',
    child: CMarkdown('''
### Formatting

**Bold**, *italic*, ~~struck~~ and `inline code`.

- One
- Two
  - Nested

> A quote from the source.

| Feature | Status |
|---|---|
| Preview | Done |
| Approval | In review |

---

Raw HTML like <b>this</b> stays text.'''),
  ),
]);

const _reply = '''
## What changed

Drafts now open in a **preview**, so you can check them before anyone else does.

- Compare the draft with its source
- Approve or send it back
- Publish when it is ready

```dart
final draft = await drafts.preview(id);
await drafts.publish(draft);
```

| Step | Who |
|---|---|
| Preview | You |
| Approve | Your team |

Nothing is public until you *publish* it.''';

class _Stream extends StatefulWidget {
  const new();

  @override
  State<_Stream> createState() => _StreamState();
}

class _StreamState extends State<_Stream> {
  Timer? _timer;
  int _end = _reply.length;
  int _run = 0;

  void _start() {
    _timer?.cancel();
    setState(() {
      _end = 0;
      _run++;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 55), (timer) {
      // A few characters at a time, up to the end of a word.
      final next = _reply.indexOf(
        RegExp(r'\s'),
        math.min(_end + 5, _reply.length),
      );
      setState(() => _end = next < 0 ? _reply.length : next);
      if (_end == _reply.length) _stop();
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() => _timer = null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .start,
    spacing: 16,
    children: [
      CButton(
        _timer == null ? 'Stream it again' : 'Stop',
        size: .sm,
        variant: .soft,
        onPressed: _timer == null ? _start : _stop,
      ),
      if (_end == 0)
        const CStreamingIndicator()
      else
        CMarkdown(_reply.substring(0, _end), key: ValueKey(_run)),
    ],
  );
}

// Code block

const _snippets = {
  'dart': '''
Future<void> publish(Draft draft) async {
  final approved = await review(draft);
  if (!approved) return;
  await releases.create(title: draft.title, notes: draft.body);
}''',
  'bash': 'flutter pub add camber camber_ai',
  'json': '{\n  "name": "camber_ai",\n  "stream": true\n}',
};

Playground _codePlayground(BuildContext context) {
  final language = PlaygroundChoice<String>('Language', 'dart', {
    for (final name in _snippets.keys) name: name,
  });
  const header = PlaygroundToggle('Show language', true);
  const selectable = PlaygroundToggle('Selectable', true, param: 'selectable');
  const padding = PlaygroundSlider('Padding', 16, min: 8, max: 32);
  const copies = PlaygroundState('Copies', 0);
  return Playground(
    controls: [language, header, selectable, padding, copies],
    builder: (context, v) => Column(
      crossAxisAlignment: .stretch,
      spacing: 12,
      children: [
        CCodeBlock(
          _snippets[v(language)]!,
          language: v(header) ? v(language) : null,
          selectable: v(selectable),
          onCopied: () => v.set(copies, v(copies) + 1),
          style: v(padding).round() == 16
              ? null
              : .new(padding: .all(v(padding).roundToDouble())),
        ),
        if (v(copies) > 0) _Note('Copied ${v(copies)}×'),
      ],
    ),
    code: (v) {
      final space = v(padding).round();
      return codeFile(
        [aiImport, widgetsImport],
        'Widget snippet(String code, VoidCallback onCopied)',
        v.write('CCodeBlock', [
          'code',
          if (v(header)) "language: '${v(language)}'",
          'onCopied: onCopied',
          if (space != 16) writeStyle(['padding: const .all($space)']),
        ]),
      );
    },
  );
}

Widget _code(BuildContext context) => demos([
  const Demo(
    title: 'Copy it',
    note: 'The icon springs into a check, and back two seconds later.',
    child: CCodeBlock('flutter pub add camber_ai', language: 'bash'),
  ),
  Demo(
    title: 'Long lines scroll',
    child: CCodeBlock(_snippets['dart']!, language: 'dart'),
  ),
  const Demo(
    title: 'Your own look',
    child: CCodeBlock(
      'Build finished in 12.4s\n0 warnings',
      style: .new(
        container: .new(background: .fill, border: .none, radius: .lg),
        padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
    ),
  ),
]);

class _Note extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: theme.text.sm.copyWith(color: theme.colors.muted),
      ),
    );
  }
}
