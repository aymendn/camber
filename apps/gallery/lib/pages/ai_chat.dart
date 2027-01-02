import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> aiChatPages = [
  GalleryPage(
    id: 'conversation',
    title: 'Conversation',
    summary: 'Follows the latest message, until someone scrolls up.',
    keywords: 'ai chat transcript thread scroll stream jump latest',
    playground: _conversationPlayground,
    builder: _conversation,
  ),
  GalleryPage(
    id: 'message',
    title: 'Message',
    summary: 'Shows a prompt in a bubble, or a reply with room for more.',
    keywords: 'ai chat bubble user assistant avatar reply',
    playground: _messagePlayground,
    builder: _message,
  ),
  GalleryPage(
    id: 'message-actions',
    title: 'Message actions',
    summary: 'Puts small buttons below a message.',
    keywords: 'ai chat copy like feedback retry regenerate',
    playground: _actionsPlayground,
    builder: _actions,
  ),
  GalleryPage(
    id: 'suggestion',
    title: 'Suggestion',
    summary: 'Offers a prompt to start with, or to go on with.',
    keywords: 'ai chat starter follow-up prompt chip',
    playground: _suggestionPlayground,
    builder: _suggestion,
  ),
  GalleryPage(
    id: 'streaming-indicator',
    title: 'Streaming indicator',
    summary: 'Shows that a reply is on its way.',
    keywords: 'ai chat typing thinking loading dots status',
    playground: _indicatorPlayground,
    builder: _indicator,
  ),
];

/// A reply that is made up on the device, a few words at a time.
mixin _Replies<T extends StatefulWidget> on State<T> {
  Timer? _timer;

  /// What there is so far. Empty while waiting for the first word.
  String _reply = '';

  bool get _replying => _timer != null;

  void _answer(String text) {
    _timer?.cancel();
    final words = text.split(' ');
    var count = 0;
    setState(() {
      _reply = '';
      _timer = Timer(const Duration(milliseconds: 1100), () {
        _timer = Timer.periodic(const Duration(milliseconds: 70), (timer) {
          setState(() {
            _reply = words.take(++count).join(' ');
            if (count == words.length) _stop();
          });
        });
      });
    });
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

// Conversation

const _history = [
  'Can you plan a day in Lisbon?',
  'Start in Alfama before it gets busy, then take tram 28 to Estrela.',
  'Where should we have lunch?',
  'Try the market in Campo de Ourique. It has plenty of small kitchens.',
];

Widget _line(int index) {
  final text = Text(_history[index % _history.length]);
  return index.isEven
      ? CMessage.user(child: text)
      : CMessage.assistant(child: text);
}

Playground _conversationPlayground(BuildContext context) {
  const spacing = PlaygroundSlider('Spacing', 24, max: 48, param: 'spacing');
  const width = PlaygroundSlider(
    'Most width',
    768,
    min: 168,
    max: 768,
    divisions: 10,
    param: 'maxWidth',
  );
  const padding = PlaygroundSlider('Padding', 16, max: 32);
  const empty = PlaygroundToggle('Empty', false);
  const label = PlaygroundToggle('Other jump label', false);
  const count = PlaygroundState('Messages', 4);
  return Playground(
    maxWidth: 800,
    controls: const [spacing, width, padding, empty, label, count],
    builder: (context, v) => Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        SizedBox(
          height: 300,
          child: CConversation(
            spacing: v(spacing),
            maxWidth: v(width),
            padding: .all(v(padding)),
            jumpLabel: v(label) ? 'Newest message' : 'Jump to latest',
            empty: const Text('Ask me anything'),
            children: [
              if (!v(empty))
                for (var i = 0; i < v(count); i++) _line(i),
            ],
          ),
        ),
        Align(
          child: CButton(
            'Add a message',
            size: .sm,
            variant: .soft,
            onPressed: () => v(empty)
                ? (v
                    ..set(count, 1)
                    ..set(empty, false))
                : v.set(count, v(count) + 1),
          ),
        ),
      ],
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      'Widget conversation(List<Widget> messages)',
      writeCall('CConversation', [
        ...v.arguments(),
        if (v(padding) != 16)
          'padding: const .all(${playgroundNumber(v(padding))})',
        if (v(label)) "jumpLabel: 'Newest message'",
        "empty: const Text('Ask me anything')",
        'children: messages',
      ]),
    ),
  );
}

Widget _conversation(BuildContext context) => demos(const [
  Demo(
    title: 'Ask and watch the reply',
    note:
        'Replies are simulated. Scroll up during one, and it stops following.',
    child: _Chat(),
  ),
  Demo(
    title: 'Read older messages',
    note: 'They appear above, and only new ones at the end move.',
    child: _Older(),
  ),
]);

class _Chat extends StatefulWidget {
  const new();

  @override
  State<_Chat> createState() => _ChatState();
}

class _ChatState extends State<_Chat> with _Replies {
  static const _plan =
      'Here is a short plan:\n\n1. Visit the castle early\n2. Have lunch by '
      'the river\n3. Watch the sunset from Graça\n\nShould I look for a '
      'place to stay too?';
  static const _trams =
      'The trams are busiest around noon. **Before nine** you usually get a '
      'seat, and the light in the old streets is at its best.';

  // What was asked, with the replies that are complete.
  final _turns = <(String, String?)>[];

  void _send(String prompt) {
    _turns.add((prompt, null));
    _answer(_turns.length.isOdd ? _plan : _trams);
  }

  @override
  void _stop() {
    super._stop();
    _turns.last = (_turns.last.$1, _reply.isEmpty ? 'Stopped.' : _reply);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    children: [
      SizedBox(
        height: 360,
        child: CConversation(
          padding: const .symmetric(vertical: 16),
          empty: Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: .center,
            children: [
              for (final text in ['Plan a day in Lisbon', 'When to go?'])
                CSuggestion(text, onPressed: () => _send(text)),
            ],
          ),
          children: [
            for (final (prompt, reply) in _turns) ...[
              CMessage.user(child: Text(prompt)),
              CMessage.assistant(
                actions: reply == null ? null : _Feedback(reply),
                child: switch (reply ?? _reply) {
                  '' => const CStreamingIndicator(),
                  final text => CMarkdown(text),
                },
              ),
            ],
          ],
        ),
      ),
      CPromptInput(
        status: !_replying
            ? .ready
            : _reply.isEmpty
            ? .submitted
            : .streaming,
        onSubmitted: _send,
        onStop: () => setState(_stop),
      ),
    ],
  );
}

class _Older extends StatefulWidget {
  const new();

  @override
  State<_Older> createState() => _OlderState();
}

class _OlderState extends State<_Older> {
  int _first = 0;
  int _end = 4;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      SizedBox(
        height: 260,
        child: CConversation(
          padding: const .symmetric(vertical: 16),
          children: [
            for (var i = _first; i < _end; i++)
              KeyedSubtree(key: ValueKey(i), child: _line(i)),
          ],
        ),
      ),
      DemoRow(
        children: [
          CButton(
            'Load older',
            size: .sm,
            variant: .soft,
            onPressed: () => setState(() => _first -= 2),
          ),
          CButton(
            'Add two',
            size: .sm,
            variant: .soft,
            onPressed: () => setState(() => _end += 2),
          ),
        ],
      ),
    ],
  );
}

// Message

Playground _messagePlayground(BuildContext context) {
  const user = PlaygroundChoice('Author', false, {
    'User': true,
    'Assistant': false,
  });
  const avatar = PlaygroundToggle('Avatar', false);
  const header = PlaygroundToggle('Header', false);
  const attachment = PlaygroundToggle('Attachment', false);
  const actions = PlaygroundToggle('Actions', true);
  const long = PlaygroundToggle('Long text', false);
  String body(PlaygroundValues v) => v(long)
      ? 'The new version is ready. It starts faster, keeps drafts when the '
            'connection drops and lets you preview a file before you send it.'
      : 'The new version is ready.';
  return Playground(
    controls: const [user, avatar, header, attachment, actions, long],
    builder: (context, v) {
      final name = v(user) ? 'Ada' : 'Camber';
      final message = v(user) ? CMessage.user : CMessage.assistant;
      return message(
        key: ValueKey(v(user)),
        avatar: v(avatar) ? CAvatar(name, size: .sm) : null,
        header: v(header) ? Text(name) : null,
        attachments: v(attachment)
            ? const CAttachments(children: [CAttachment('notes.pdf')])
            : null,
        actions: v(actions)
            ? CMessageActions(
                children: [
                  CButton(
                    'Copy',
                    size: .sm,
                    variant: .ghost,
                    onPressed: () => _copy(body(v)),
                  ),
                ],
              )
            : null,
        child: Text(body(v)),
      );
    },
    code: (v) {
      final name = v(user) ? 'Ada' : 'Camber';
      final copy = writeCall('CButton', const [
        "'Copy'",
        'size: .sm',
        'variant: .ghost',
        'onPressed: copy',
      ]);
      final buttons = writeCall('CMessageActions', [
        writeItems([copy], name: 'children'),
      ]);
      // Long strings are split, so that the code fits.
      const split =
          'const Text(\n'
          "  'The new version is ready. It starts faster, keeps drafts '\n"
          "  'when the connection drops and lets you preview a file '\n"
          "  'before you send it.',\n"
          ')';
      final text = v(long) ? split : "const Text('${body(v)}')";
      return codeFile(
        [if (v(avatar) || v(actions)) camberImport, aiImport, widgetsImport],
        v(actions) ? 'Widget message(VoidCallback copy)' : 'Widget message()',
        writeCall(v(user) ? 'CMessage.user' : 'CMessage.assistant', [
          if (v(avatar)) "avatar: const CAvatar('$name', size: .sm)",
          if (v(header)) "header: const Text('$name')",
          if (v(attachment))
            writeCall('attachments: const CAttachments', const [
              "children: [CAttachment('notes.pdf')]",
            ]),
          if (v(actions)) 'actions: $buttons',
          'child: $text',
        ]),
      );
    },
  );
}

Widget _message(BuildContext context) => demos(const [
  Demo(
    title: 'From the first word to the last',
    note: 'The buttons arrive once the reply is complete.',
    child: _Streamed(),
  ),
  Demo(
    title: 'Everything in a message',
    child: Column(
      crossAxisAlignment: .stretch,
      spacing: 24,
      children: [
        CMessage.user(
          avatar: CAvatar('Ada Lovelace', size: .sm),
          header: Text('Ada, 9:41'),
          semanticLabel: null,
          attachments: CAttachments(
            layout: .list,
            children: [CAttachment('rollout.pdf', description: '1.2 MB')],
          ),
          child: Text('What is left to do?'),
        ),
        CMessage.assistant(
          avatar: CAvatar('Camber', size: .sm),
          header: Text('Camber, 9:42'),
          semanticLabel: null,
          child: CMarkdown(
            'Two things are open:\n\n- Translate the **settings** page\n'
            '- Send the invitations',
          ),
        ),
      ],
    ),
  ),
]);

class _Streamed extends StatefulWidget {
  const new();

  @override
  State<_Streamed> createState() => _StreamedState();
}

class _StreamedState extends State<_Streamed> with _Replies {
  static const _text =
      'A spring has no fixed end. It settles, and it keeps its speed when '
      'something interrupts it. That is why it feels **natural**.';

  @override
  void initState() {
    super.initState();
    _reply = _text;
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 16,
    children: [
      const CMessage.user(child: Text('Why do springs feel good?')),
      CMessage.assistant(
        actions: _replying ? null : const _Feedback(_text),
        child: _reply.isEmpty ? const CStreamingIndicator() : CMarkdown(_reply),
      ),
      Align(
        alignment: .centerStart,
        child: CButton(
          'Play again',
          size: .sm,
          variant: .soft,
          onPressed: _replying ? null : () => _answer(_text),
        ),
      ),
    ],
  );
}

// Message actions

Future<void> _copy(String text) => Clipboard.setData(ClipboardData(text: text));

Playground _actionsPlayground(BuildContext context) {
  const icons = PlaygroundChoice('Buttons', true, {
    'Icons': true,
    'Text': false,
  });
  final size = playgroundEnum('Size', CSize.values, CSize.sm);
  const copy = PlaygroundToggle('Copy', true);
  const like = PlaygroundToggle('Like', true);
  const share = PlaygroundToggle('Share', true);
  const liked = PlaygroundState('Liked', false);
  return Playground(
    controls: [icons, size, copy, like, share, liked],
    builder: (context, v) => CMessageActions(
      children: [
        for (final (control, icon) in [
          (copy, DemoIcon.copy.widget),
          (like, _Heart(filled: v(liked))),
          (share, DemoIcon.share.widget),
        ])
          if (v(control))
            _action(
              control.label,
              icon,
              icons: v(icons),
              size: v(size),
              color: control == like && v(liked) ? .danger : null,
              onPressed: () => control == like
                  ? v.set(liked, !v(liked))
                  : CToast.show(context, '${control.label} pressed'),
            ),
      ],
    ),
    code: (v) {
      final shown = [
        for (final control in [copy, like, share])
          if (v(control)) control.label,
      ];
      final parameters = [
        for (final label in shown) ...[
          'required VoidCallback ${label.toLowerCase()}',
          if (v(icons)) 'required Widget ${label.toLowerCase()}Icon',
        ],
      ];
      return codeFile(
        [if (shown.isNotEmpty) camberImport, aiImport, widgetsImport],
        shown.isEmpty
            ? 'Widget actions()'
            : 'Widget actions({\n  ${parameters.join(',\n  ')},\n})',
        shown.isEmpty
            ? 'const CMessageActions(children: [])'
            : writeCall('CMessageActions', [
                writeItems(name: 'children', [
                  for (final label in shown)
                    writeCall(v(icons) ? 'CButton.icon' : 'CButton', [
                      if (v(icons)) ...[
                        '${label.toLowerCase()}Icon',
                        "label: '$label'",
                      ] else ...[
                        "'$label'",
                        'variant: .ghost',
                      ],
                      if (v(size) != CSize.md) 'size: .${v(size).name}',
                      if (label == like.label && v(liked)) 'color: .danger',
                      'onPressed: ${label.toLowerCase()}',
                    ]),
                ]),
              ]),
      );
    },
  );
}

Widget _action(
  String label,
  Widget icon, {
  required VoidCallback onPressed,
  bool icons = true,
  CSize size = .sm,
  CColor? color,
}) => icons
    ? CButton.icon(
        icon,
        label: label,
        size: size,
        color: color,
        onPressed: onPressed,
      )
    : CButton(
        label,
        size: size,
        variant: .ghost,
        color: color,
        onPressed: onPressed,
      );

Widget _actions(BuildContext context) => demos([
  const Demo(
    title: 'Copy and rate',
    note: 'The buttons answer right away.',
    child: CMessage.assistant(
      actions: _Feedback('Water the basil in the morning.'),
      child: Text('Water the basil in the morning.'),
    ),
  ),
  const Demo(
    title: 'Try again',
    note: 'The buttons leave during the new reply.',
    child: _Retry(),
  ),
  Demo(
    title: 'More than fits',
    note: 'They go on below each other.',
    child: Align(
      alignment: .centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 260),
        child: CMessageActions(
          children: [
            for (final text in ['Shorter', 'Longer', 'Friendlier', 'Translate'])
              CButton(
                text,
                size: .sm,
                variant: .soft,
                onPressed: () => CToast.show(context, text),
              ),
          ],
        ),
      ),
    ),
  ),
]);

/// Copies [text] and takes a like. Both show that they worked.
class _Feedback extends StatefulWidget {
  const new(this.text, {this.onRetry, super.key});

  final String text;
  final VoidCallback? onRetry;

  @override
  State<_Feedback> createState() => _FeedbackState();
}

class _FeedbackState extends State<_Feedback> {
  Timer? _timer;
  bool _liked = false;

  void _copied() {
    unawaited(_copy(widget.text));
    _timer?.cancel();
    setState(() {
      _timer = Timer(
        const Duration(seconds: 2),
        () => setState(() => _timer = null),
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CMessageActions(
    children: [
      _action(
        _timer == null ? 'Copy' : 'Copied',
        _Swap(
          second: _timer != null,
          children: (DemoIcon.copy.widget, DemoIcon.check.widget),
        ),
        color: _timer == null ? null : .success,
        onPressed: _copied,
      ),
      _action(
        _liked ? 'Remove like' : 'Like',
        _Swap(
          second: _liked,
          children: const (_Heart(filled: false), _Heart(filled: true)),
        ),
        color: _liked ? .danger : null,
        onPressed: () => setState(() => _liked = !_liked),
      ),
      if (widget.onRetry case final retry?)
        CButton('Retry', size: .sm, variant: .ghost, onPressed: retry),
    ],
  );
}

/// One icon that pops into another.
class _Swap extends StatelessWidget {
  const new({required this.second, required this.children});

  final bool second;
  final (Widget, Widget) children;

  @override
  Widget build(BuildContext context) => Stack(
    alignment: .center,
    children: [
      for (final (visible, child) in [
        (!second, children.$1),
        (second, children.$2),
      ])
        CReveal(
          visible: visible,
          keepSpace: true,
          transition: const CTransition(opacity: 0, scale: .4, spring: .pop),
          child: child,
        ),
    ],
  );
}

class _Heart extends StatelessWidget {
  const new({required this.filled});

  final bool filled;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    return CustomPaint(
      size: Size.square(theme.size ?? 20),
      painter: LineIconPainter(
        DemoIcon.heart.data,
        theme.color ?? CTheme.of(context).colors.foreground,
        filled: filled,
      ),
    );
  }
}

class _Retry extends StatefulWidget {
  const new();

  @override
  State<_Retry> createState() => _RetryState();
}

class _RetryState extends State<_Retry> with _Replies {
  static const _names = [
    'How about **Harbor**? It is short, calm and easy to spell.',
    'Maybe **Lantern**. It is warm and people will remember it.',
    'Try **Juniper**. It sounds fresh and works in many languages.',
  ];
  int _tries = 0;

  @override
  void initState() {
    super.initState();
    _reply = _names.first;
  }

  @override
  Widget build(BuildContext context) => CMessage.assistant(
    actions: _replying
        ? null
        : _Feedback(
            _reply,
            key: ValueKey(_tries),
            onRetry: () => _answer(_names[++_tries % _names.length]),
          ),
    child: _reply.isEmpty
        ? const CStreamingIndicator(label: 'Thinking again')
        : CMarkdown(_reply),
  );
}

// Suggestion

Playground _suggestionPlayground(BuildContext context) {
  const label = PlaygroundChoice('Prompt', 'Explain this error', {
    'Short': 'Explain this error',
    'Long': 'Compare both plans and tell me which one costs less over a year',
  });
  const icon = PlaygroundToggle('Icon', false);
  const waits = PlaygroundToggle('Takes a moment', false);
  const enabled = interactiveControl;
  return Playground(
    controls: const [label, icon, waits, enabled],
    builder: (context, v) => CSuggestion(
      v(label),
      leading: v(icon) ? DemoIcon.bolt.widget : null,
      onPressed: !v(enabled)
          ? null
          : v(waits)
          ? () => Future<void>.delayed(const Duration(seconds: 1))
          : () => CToast.show(context, 'Sent'),
    ),
    code: (v) {
      final parameters = [
        if (v(enabled) && v(waits))
          'required Future<void> Function() send'
        else if (v(enabled))
          'required VoidCallback send',
        if (v(icon)) 'required Widget icon',
      ];
      return codeFile(
        [aiImport, widgetsImport],
        parameters.isEmpty
            ? 'Widget suggestion()'
            : 'Widget suggestion({\n  ${parameters.join(',\n  ')},\n})',
        writeCall('CSuggestion', [
          "'${v(label)}'",
          if (v(icon)) 'leading: icon',
          if (v(enabled)) 'onPressed: send' else 'onPressed: null',
        ]),
      );
    },
  );
}

Widget _suggestion(BuildContext context) => demos(const [
  Demo(
    title: 'Fill in a prompt',
    note: 'The text can still change before it is sent.',
    child: _FillIn(),
  ),
  Demo(
    title: 'Go on with a follow-up',
    note: 'A press sends it. New ones arrive after the reply.',
    child: _FollowUps(),
  ),
]);

class _FillIn extends StatefulWidget {
  const new();

  @override
  State<_FillIn> createState() => _FillInState();
}

class _FillInState extends State<_FillIn> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String? _sent;

  void _fill(String prompt) {
    _text.value = TextEditingValue(
      text: prompt,
      selection: .collapsed(offset: prompt.length),
    );
    _focus.requestFocus();
  }

  @override
  void dispose() {
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final (text, icon) in [
            ('Write a thank-you note', DemoIcon.edit),
            ('Plan a week of meals', DemoIcon.leaf),
            ('Name my project', DemoIcon.star),
          ])
            CSuggestion(
              text,
              leading: icon.widget,
              onPressed: () => _fill(text),
            ),
        ],
      ),
      CPromptInput(
        controller: _text,
        focusNode: _focus,
        onSubmitted: (prompt) => setState(() => _sent = prompt),
      ),
      CReveal(
        visible: _sent != null,
        child: _sent == null ? null : Text('Sent: $_sent'),
      ),
    ],
  );
}

class _FollowUps extends StatefulWidget {
  const new();

  @override
  State<_FollowUps> createState() => _FollowUpsState();
}

class _FollowUpsState extends State<_FollowUps> with _Replies {
  static const _topics = {
    'Why is the sky blue?':
        'Air scatters blue light more than red light, so blue reaches you '
        'from every direction.',
    'And at sunset?':
        'The light takes a longer way through the air. Most of the blue is '
        'gone by then, and red is left.',
    'What about Mars?':
        'It is the other way around. The sky is reddish by day, and blue '
        'around the setting sun.',
  };

  String _topic = _topics.keys.first;

  @override
  void initState() {
    super.initState();
    _reply = _topics.values.first;
  }

  void _ask(String topic) {
    _topic = topic;
    _answer(_topics[topic]!);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 16,
    children: [
      CMessage.user(child: Text(_topic)),
      CMessage.assistant(
        child: _reply.isEmpty ? const CStreamingIndicator() : Text(_reply),
      ),
      CReveal(
        visible: !_replying,
        transition: const CTransition(
          opacity: 0,
          offset: Offset(0, .2),
          spring: .pop,
        ),
        child: Wrap(
          key: ValueKey(_topic),
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final topic in _topics.keys)
              if (topic != _topic)
                CSuggestion(topic, onPressed: () => _ask(topic)),
          ],
        ),
      ),
    ],
  );
}

// Streaming indicator

Playground _indicatorPlayground(BuildContext context) {
  const label = PlaygroundChoice<String?>('Label', null, {
    'None': null,
    'Thinking': 'Thinking',
    'Reading': 'Reading 3 files',
  }, param: 'label');
  final semantics = PlaygroundToggle.on(
    'Screen reader label',
    "semanticLabel: 'Camber is replying'",
  );
  return Playground(
    controls: [label, semantics],
    builder: (context, v) => CStreamingIndicator(
      label: v(label),
      semanticLabel: v(semantics) ? 'Camber is replying' : null,
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      'Widget indicator()',
      v.write('const CStreamingIndicator', const []),
    ),
  );
}

Widget _indicator(BuildContext context) => demos(const [
  Demo(
    title: 'Say what is going on',
    note: 'The label changes, and the dots keep going.',
    child: _Steps(),
  ),
  Demo(
    title: 'Below a reply that is not done',
    child: CMessage.assistant(
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          Text('I found the first two sources. Here is what they say so far.'),
          CStreamingIndicator(label: 'Looking for more'),
        ],
      ),
    ),
  ),
]);

class _Steps extends StatefulWidget {
  const new();

  @override
  State<_Steps> createState() => _StepsState();
}

class _StepsState extends State<_Steps> {
  static const _labels = ['Thinking', 'Reading 3 files', 'Writing a summary'];

  Timer? _timer;
  int _step = 0;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    _step = 0;
    _timer = Timer.periodic(const Duration(milliseconds: 1600), (timer) {
      setState(() => _step = _step + 1);
      if (_step == _labels.length) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _step == _labels.length;
    return CMessage.assistant(
      actions: done
          ? CMessageActions(
              children: [
                CButton(
                  'Play again',
                  size: .sm,
                  variant: .soft,
                  onPressed: () => setState(_start),
                ),
              ],
            )
          : null,
      child: done
          ? const Text('All three files agree on the date.')
          : CStreamingIndicator(label: _labels[_step]),
    );
  }
}
