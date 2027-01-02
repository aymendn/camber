import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/playground.dart';
import 'package:flutter/widgets.dart';

const aiPage = GalleryPage(
  id: 'ai',
  title: 'AI chat',
  keywords: 'assistant chat conversation prompt markdown agent tool artifact',
  summary: 'Compose a prompt, stream a reply and review an agent action.',
  playground: _playground,
  builder: _examples,
);

Playground _playground(BuildContext context) {
  const user = PlaygroundToggle('User message', false);
  const header = PlaygroundToggle('Show author', true);
  const body = 'What changed in the last release?';
  const reply = 'You can now review a draft before publishing it.';
  return Playground(
    controls: const [user, header],
    builder: (context, v) {
      final name = v(header) ? Text(v(user) ? 'You' : 'Assistant') : null;
      return v(user)
          ? CMessage.user(header: name, child: const Text(body))
          : CMessage.assistant(header: name, child: const Text(reply));
    },
    code: (v) =>
        '''
import 'package:camber_ai/camber_ai.dart';
import 'package:flutter/widgets.dart';

const message = CMessage.${v(user) ? 'user' : 'assistant'}(
${v(header) ? "  header: Text('${v(user) ? 'You' : 'Assistant'}'),\n" : ''}  child: Text('${v(user) ? body : reply}'),
);''',
  );
}

Widget _examples(BuildContext context) => demos([
  const Demo(
    title: 'Streaming conversation',
    note: 'Try a suggestion or type a prompt. Replies are simulated locally.',
    child: _Chat(),
  ),
  Demo(
    title: 'Review an action',
    note: 'This example never publishes anything.',
    child: Stateful<CApprovalDecision?>(
      initial: null,
      builder: (value, change) => Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          const CReasoning(
            label: 'How the draft was prepared',
            child: Text('Grouped related changes and removed duplicates.'),
          ),
          const CToolCall(
            'Read changelog',
            status: .completed,
            child: Text('Found 3 entries in CHANGELOG.md.'),
          ),
          const CSources(
            children: [CCitation('CHANGELOG.md'), CCitation('Release plan')],
          ),
          CApproval(
            'Publish release notes?',
            description:
                'The draft will be visible to everyone on the project.',
            value: value,
            onChanged: change,
          ),
          if (value != null)
            Align(
              alignment: .centerStart,
              child: CSuggestion(
                'Reset example',
                onPressed: () => change(null),
              ),
            ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'An interactive result',
    child: CArtifact(
      'Release notes',
      preview: CMarkdown(
        '**Draft previews**\n\nReview your changes before publishing.',
      ),
      source: CCodeBlock(
        '**Draft previews**\n\nReview your changes before publishing.',
        language: 'md',
      ),
    ),
  ),
  Demo(
    title: 'Voice input',
    note: 'Toggle the listening state. This demo never uses the microphone.',
    child: Stateful<bool>(
      initial: false,
      builder: (listening, change) => DemoRow(
        children: [
          CVoiceButton(listening: listening, onChanged: change, level: .7),
          Text(listening ? 'Listening' : 'Microphone off'),
        ],
      ),
    ),
  ),
]);

class _Chat extends StatefulWidget {
  const new();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> {
  final _messages = <Widget>[];
  Timer? _timer;
  String _reply = '';
  String _last = '';
  bool _attached = false;
  String _model = 'Fast';

  void _send(String prompt, {bool retry = false}) {
    if (_timer != null) return;
    _last = prompt;
    if (!retry) {
      _messages.add(
        CMessage.user(
          attachments: _attached ? const CAttachment('CHANGELOG.md') : null,
          child: Text(prompt),
        ),
      );
      _attached = false;
    }
    final words =
        (prompt.toLowerCase().contains('code')
                ? 'Use **CMessage** to render the reply.\n\n```dart\n'
                      'CMessage.assistant(child: Text("Hi"))\n```'
                : '**Release notes**\n\nYou can now preview a draft, '
                      'check its source and approve it before publishing.')
            .split(' ');
    setState(() {
      _reply = '';
      var count = 0;
      _timer = Timer.periodic(
        Duration(milliseconds: _model == 'Fast' ? 140 : 260),
        (timer) {
          setState(() {
            _reply = words.take(++count).join(' ');
            if (count == words.length) _finish();
          });
        },
      );
    });
  }

  void _finish({bool stopped = false}) {
    _timer?.cancel();
    _timer = null;
    _messages.add(
      CMessage.assistant(
        child: CMarkdown(stopped ? '$_reply\n\n*Stopped*' : _reply),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    children: [
      SizedBox(
        height: 320,
        child: CConversation(
          empty: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: .center,
            children: [
              for (final text in ['Draft release notes', 'Show code'])
                CSuggestion(text, onPressed: () => _send(text)),
            ],
          ),
          children: [
            ..._messages,
            if (_timer != null)
              CMessage.assistant(
                child: _reply.isEmpty
                    ? const CStreamingIndicator()
                    : CMarkdown(_reply),
              )
            else if (_messages.isNotEmpty)
              CMessageActions(
                children: [
                  CSuggestion(
                    'Retry',
                    onPressed: () {
                      _messages.removeLast();
                      _send(_last, retry: true);
                    },
                  ),
                ],
              ),
          ],
        ),
      ),
      CPromptInput(
        status: _timer == null
            ? .ready
            : _reply.isEmpty
            ? .submitted
            : .streaming,
        attachments: _attached
            ? CAttachments(
                children: [
                  CAttachment(
                    'CHANGELOG.md',
                    onRemove: () => setState(() => _attached = false),
                  ),
                ],
              )
            : null,
        leading: [
          if (!_attached)
            CButton(
              'Attach sample',
              size: .sm,
              variant: .ghost,
              onPressed: () => setState(() => _attached = true),
            ),
          CModelSelector<String>(
            models: const [
              COption('Fast', value: 'Fast'),
              COption('Slow', value: 'Slow'),
            ],
            value: _model,
            onChanged: (model) => setState(() => _model = model),
          ),
        ],
        onSubmitted: _send,
        onStop: () => setState(() => _finish(stopped: true)),
      ),
    ],
  );
}
