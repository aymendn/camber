import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:camber_gallery/scenes.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> aiComposerPages = [
  GalleryPage(
    id: 'prompt-input',
    title: 'Prompt input',
    summary: 'Writes a prompt, sends it and stops the reply.',
    keywords: 'ai chat composer message textarea send stop',
    playground: _promptPlayground,
    builder: _prompt,
  ),
  GalleryPage(
    id: 'attachment',
    title: 'Attachment',
    summary: 'Shows a file and how far its upload is.',
    keywords: 'ai chat file upload image progress retry',
    playground: _attachmentPlayground,
    builder: _attachment,
  ),
  GalleryPage(
    id: 'attachments',
    title: 'Attachments',
    summary: 'Groups files as tiles or as a list.',
    keywords: 'ai chat files upload tiles wrap',
    playground: _attachmentsPlayground,
    builder: _attachments,
  ),
  GalleryPage(
    id: 'model-selector',
    title: 'Model selector',
    summary: 'Chooses which model answers.',
    keywords: 'ai chat llm picker menu',
    playground: _modelPlayground,
    builder: _model,
  ),
  GalleryPage(
    id: 'voice-button',
    title: 'Voice button',
    summary: 'Turns voice input on and off, and shows how loud it is.',
    keywords: 'ai chat microphone speech dictation record listening',
    playground: _voicePlayground,
    builder: _voice,
  ),
];

// Prompt input

Playground _promptPlayground(BuildContext context) {
  final status = playgroundEnum(
    'Status',
    CPromptStatus.values,
    CPromptStatus.ready,
    param: 'status',
  );
  const lines = PlaygroundSlider(
    'Most lines',
    8,
    min: 1,
    max: 12,
    param: 'maxLines',
  );
  const attachment = PlaygroundToggle('Attachment', false);
  const actions = PlaygroundToggle('Extra buttons', false);
  final error = PlaygroundToggle.on(
    'Error message',
    "error: 'No connection. Try again.'",
  );
  final enter = PlaygroundToggle.on(
    'Enter always sends',
    'submitOnEnter: true',
  );
  const clear = PlaygroundToggle(
    'Clear when sent',
    true,
    param: 'clearOnSubmit',
  );
  const enabled = enabledControl;
  const model = PlaygroundState('Model', 'fast');
  return Playground(
    controls: [
      status,
      lines,
      attachment,
      actions,
      error,
      enter,
      clear,
      enabled,
      model,
    ],
    builder: (context, v) => CPromptInput(
      status: v(status),
      maxLines: v(lines).round(),
      error: v(error) ? 'No connection. Try again.' : null,
      submitOnEnter: v(enter) ? true : null,
      clearOnSubmit: v(clear),
      enabled: v(enabled),
      attachments: v(attachment)
          ? CAttachments(
              children: [
                CAttachment(
                  'brief.pdf',
                  key: const ValueKey('brief.pdf'),
                  description: '2.4 MB',
                  onRemove: () => v.set(attachment, false),
                ),
              ],
            )
          : null,
      trailing: [
        if (v(actions))
          CModelSelector(
            value: v(model),
            onChanged: (value) => v.set(model, value),
            models: const [
              COption('Fast', value: 'fast'),
              COption('Smart', value: 'smart'),
            ],
          ),
      ],
      onSubmitted: (_) => v.set(status, CPromptStatus.streaming),
      onStop: () => v.set(status, CPromptStatus.ready),
    ),
    code: (v) {
      final parameters = [
        'required ValueChanged<String> send',
        'required VoidCallback stop',
        if (v(attachment)) 'required VoidCallback removeFile',
        if (v(actions)) 'required ValueChanged<String> chooseModel',
      ];
      final file = writeCall('CAttachment', const [
        "'brief.pdf'",
        "key: const ValueKey('brief.pdf')",
        "description: '2.4 MB'",
        'onRemove: removeFile',
      ]);
      final files = writeCall('CAttachments', [
        writeItems([file], name: 'children'),
      ]);
      final selector = writeCall('CModelSelector', [
        "value: '${v(model)}'",
        'onChanged: chooseModel',
        writeItems(name: 'models', const [
          "const COption('Fast', value: 'fast')",
          "const COption('Smart', value: 'smart')",
        ]),
      ]);
      return codeFile(
        [if (v(actions)) camberImport, aiImport, widgetsImport],
        'Widget promptInput({\n  ${parameters.join(',\n  ')},\n})',
        v.write('CPromptInput', [
          'onSubmitted: send',
          'onStop: stop',
          if (v(attachment)) 'attachments: $files',
          if (v(actions)) writeItems([selector], name: 'trailing'),
        ]),
      );
    },
  );
}

Widget _prompt(BuildContext context) => demos(const [
  Demo(
    title: 'Send, wait and stop',
    note: 'Replies are simulated. Shift+Enter starts a new line on a computer.',
    child: _PromptDemo(),
  ),
  Demo(
    title: 'Keep a prompt that failed',
    note: 'The first try fails, and the text stays to send it again.',
    child: _FailingPrompt(),
  ),
]);

class _PromptDemo extends StatefulWidget {
  const new();

  @override
  State<_PromptDemo> createState() => _PromptDemoState();
}

class _PromptDemoState extends State<_PromptDemo> {
  CPromptStatus _status = .ready;
  List<int> _files = const [];
  int _added = 0;
  String _model = 'fast';
  String? _result;
  Timer? _timer;

  void _send(String prompt) {
    setState(() {
      _status = .submitted;
      _result = null;
      _files = const [];
    });
    _timer = Timer(const Duration(milliseconds: 900), () {
      setState(() => _status = .streaming);
      _timer = Timer(const Duration(seconds: 3), () => _finish('Answered'));
    });
  }

  void _finish(String result) {
    _timer?.cancel();
    setState(() {
      _status = .ready;
      _result = result;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 8,
    children: [
      CPromptInput(
        status: _status,
        canSubmit: _files.isEmpty ? null : true,
        attachments: _files.isEmpty
            ? null
            : CAttachments(
                children: [
                  for (final file in _files)
                    CAttachment(
                      'notes-$file.txt',
                      key: ValueKey(file),
                      description: '${file * 3} KB',
                      onRemove: () => setState(
                        () => _files = [
                          for (final other in _files)
                            if (other != file) other,
                        ],
                      ),
                    ),
                ],
              ),
        leading: [
          CButton.icon(
            DemoIcon.plus.widget,
            label: 'Attach a sample file',
            size: .sm,
            onPressed: () => setState(() => _files = [..._files, ++_added]),
          ),
        ],
        trailing: [
          CModelSelector(
            value: _model,
            onChanged: (value) => setState(() => _model = value),
            models: const [
              COption('Fast', value: 'fast'),
              COption('Smart', value: 'smart'),
            ],
          ),
        ],
        onSubmitted: _send,
        onStop: () => _finish('Stopped'),
      ),
      _Status(switch (_status) {
        .submitted => 'Waiting for a reply',
        .streaming => 'Replying',
        _ => _result ?? 'Ready',
      }),
    ],
  );
}

class _Status extends StatelessWidget {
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

class _FailingPrompt extends StatefulWidget {
  const new();

  @override
  State<_FailingPrompt> createState() => _FailingPromptState();
}

class _FailingPromptState extends State<_FailingPrompt> {
  final _text = TextEditingController(text: 'Summarize the release plan');
  CPromptStatus _status = .ready;
  bool _failed = false;
  Timer? _timer;

  void _send(String prompt) {
    setState(() => _status = .submitted);
    _timer = Timer(const Duration(milliseconds: 1200), () {
      setState(() {
        _status = _failed ? .ready : .error;
        if (_failed) _text.clear();
        _failed = !_failed;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CPromptInput(
    controller: _text,
    status: _status,
    clearOnSubmit: false,
    error: _status == .error ? 'No connection. Try again.' : null,
    onSubmitted: _send,
  );
}

// Attachment

Playground _attachmentPlayground(BuildContext context) {
  final status = playgroundEnum(
    'Status',
    CAttachmentStatus.values,
    CAttachmentStatus.ready,
    param: 'status',
  );
  const progress = PlaygroundSlider('Progress', .4, max: 1);
  const known = PlaygroundToggle('Known progress', true);
  const preview = PlaygroundChoice('Preview', 'File', {
    'File': 'File',
    'Photo': 'Photo',
    'Icon': 'Icon',
  });
  final description = PlaygroundToggle.on(
    'Description',
    "description: '2.4 MB'",
    initial: true,
  );
  const open = PlaygroundToggle('Opens', false);
  const remove = PlaygroundToggle('Removable', true);
  return Playground(
    maxWidth: 320,
    controls: [status, preview, progress, known, description, open, remove],
    builder: (context, v) => CAttachment(
      v(preview) == 'Photo' ? 'lake.jpg' : 'report.pdf',
      description: v(description) ? '2.4 MB' : null,
      image: v(preview) == 'Photo' ? const SceneImage(.ocean) : null,
      leading: v(preview) == 'Icon' ? DemoIcon.star.widget : null,
      status: v(status),
      progress: v(known) ? v(progress) : null,
      onPressed: v(open) ? () => CToast.show(context, 'Opened') : null,
      onRemove: v(remove) ? () {} : null,
      onRetry: () => v.set(status, CAttachmentStatus.uploading),
    ),
    code: (v) {
      final photo = v(preview) == 'Photo';
      final icon = v(preview) == 'Icon';
      final failed = v(status) == CAttachmentStatus.error;
      final parameters = [
        if (photo) 'required ImageProvider photo',
        if (icon) 'required Widget icon',
        if (v(open)) 'required VoidCallback open',
        if (v(remove)) 'required VoidCallback remove',
        if (failed) 'required VoidCallback retry',
      ];
      return codeFile(
        [aiImport, widgetsImport],
        parameters.isEmpty
            ? 'Widget attachment()'
            : 'Widget attachment({\n  ${parameters.join(',\n  ')},\n})',
        v.write('CAttachment', [
          if (photo) "'lake.jpg'" else "'report.pdf'",
          if (photo) 'image: photo',
          if (icon) 'leading: icon',
          if (v(status) == CAttachmentStatus.uploading && v(known))
            'progress: ${playgroundNumber(v(progress))}',
          if (v(open)) 'onPressed: open',
          if (v(remove)) 'onRemove: remove',
          if (failed) 'onRetry: retry',
        ]),
      );
    },
  );
}

Widget _attachment(BuildContext context) => demos([
  const Demo(
    title: 'Upload, fail and retry',
    note: 'Nothing leaves your device. The first upload fails halfway.',
    child: _UploadDemo(),
  ),
  Demo(
    title: 'Open a picture',
    child: Align(
      alignment: .centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: CAttachment(
          'sunset.jpg',
          description: 'Opens a preview',
          image: const SceneImage(.sunset),
          onPressed: () => CDialog.show<void>(
            context,
            builder: (_) => const CDialog(
              title: 'sunset.jpg',
              closeButton: true,
              child: AspectRatio(
                aspectRatio: 1.5,
                child: CImage(SceneImage(.sunset)),
              ),
            ),
          ),
        ),
      ),
    ),
  ),
]);

class _UploadDemo extends StatefulWidget {
  const new();

  @override
  State<_UploadDemo> createState() => _UploadDemoState();
}

class _UploadDemoState extends State<_UploadDemo> {
  CAttachmentStatus? _status;
  double _progress = 0;
  bool _failed = false;
  Timer? _timer;

  void _upload() {
    _timer?.cancel();
    setState(() {
      _status = .uploading;
      _progress = 0;
    });
    _timer = Timer.periodic(const Duration(milliseconds: 250), (timer) {
      setState(() {
        _progress = math.min(1, _progress + .125);
        if (_progress == .5 && !_failed) {
          _failed = true;
          _status = .error;
          timer.cancel();
        } else if (_progress == 1) {
          _status = .ready;
          timer.cancel();
        }
      });
    });
  }

  void _remove() {
    _timer?.cancel();
    setState(() {
      _status = null;
      _failed = false;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    children: [
      CAttachments(
        itemWidth: 320,
        children: [
          if (_status case final status?)
            CAttachment(
              'launch-video.mp4',
              key: const ValueKey('video'),
              description: status == .ready ? '18 MB' : 'Uploading',
              status: status,
              progress: _progress,
              error: 'Connection lost',
              onRetry: _upload,
              onRemove: _remove,
            ),
        ],
      ),
      CReveal(
        visible: _status == null,
        child: Align(
          alignment: .centerStart,
          child: CButton('Upload a sample', size: .sm, onPressed: _upload),
        ),
      ),
    ],
  );
}

// Attachments

const _names = [
  'brief.pdf',
  'budget.xlsx',
  'notes.txt',
  'logo.svg',
  'plan.md',
  'data.csv',
];

Playground _attachmentsPlayground(BuildContext context) {
  final layout = playgroundEnum(
    'Layout',
    CAttachmentLayout.values,
    CAttachmentLayout.wrap,
    param: 'layout',
  );
  const spacing = PlaygroundSlider('Spacing', 8, max: 24, param: 'spacing');
  const width = PlaygroundSlider(
    'Tile width',
    220,
    min: 140,
    max: 320,
    divisions: 9,
    param: 'itemWidth',
  );
  const removable = PlaygroundToggle('Removable', true);
  const files = PlaygroundState<List<String>>('Files', [
    'brief.pdf',
    'budget.xlsx',
    'notes.txt',
  ]);
  return Playground(
    maxWidth: 520,
    controls: [layout, spacing, width, removable, files],
    builder: (context, v) {
      final next = _names.where((name) => !v(files).contains(name)).firstOrNull;
      return Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          CAttachments(
            layout: v(layout),
            spacing: v(spacing),
            itemWidth: v(width),
            children: [
              for (final name in v(files))
                CAttachment(
                  name,
                  key: ValueKey(name),
                  onRemove: v(removable)
                      ? () => v.set(files, [
                          for (final other in v(files))
                            if (other != name) other,
                        ])
                      : null,
                ),
            ],
          ),
          Align(
            child: CButton(
              'Add a file',
              size: .sm,
              variant: .soft,
              onPressed: next == null
                  ? null
                  : () => v.set(files, [...v(files), next]),
            ),
          ),
        ],
      );
    },
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      v(removable)
          ? 'Widget attachments(ValueChanged<String> remove)'
          : 'Widget attachments()',
      v.write('CAttachments', [
        if (v(files).isEmpty)
          'children: const []'
        else
          writeItems(name: 'children', [
            for (final name in v(files))
              writeCall('CAttachment', [
                "'$name'",
                "key: const ValueKey('$name')",
                if (v(removable)) "onRemove: () => remove('$name')",
              ]),
          ]),
      ]),
    ),
  );
}

Widget _attachments(BuildContext context) => demos([
  Demo(
    title: 'Switch between tiles and rows',
    note: 'The files move to their new places.',
    child: Stateful<CAttachmentLayout>(
      initial: .wrap,
      builder: (layout, change) => Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          CTabs<CAttachmentLayout>(
            expand: true,
            size: .sm,
            value: layout,
            onChanged: change,
            tabs: const [
              CTab('Tiles', value: .wrap),
              CTab('Rows', value: .list),
            ],
          ),
          CAttachments(
            layout: layout,
            children: const [
              CAttachment(
                'sunset.jpg',
                key: ValueKey('sunset'),
                description: '1.2 MB',
                image: SceneImage(.sunset),
              ),
              CAttachment(
                'forest.jpg',
                key: ValueKey('forest'),
                description: '980 KB',
                image: SceneImage(.forest),
              ),
              CAttachment(
                'itinerary.pdf',
                key: ValueKey('itinerary'),
                description: '64 KB',
              ),
            ],
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'In a sent message',
    note: 'Without buttons, they only show what was sent.',
    child: CMessage.user(
      attachments: CAttachments(
        layout: .list,
        children: [
          CAttachment('CHANGELOG.md', description: '12 KB'),
          CAttachment('release-plan.pdf', description: '240 KB'),
        ],
      ),
      child: Text('Do these two agree?'),
    ),
  ),
]);

// Model selector

Playground _modelPlayground(BuildContext context) {
  const descriptions = PlaygroundToggle('Descriptions', true);
  const unavailable = PlaygroundToggle('One unavailable', false);
  const empty = PlaygroundToggle('Nothing chosen', false);
  final label = PlaygroundToggle.on('Other label', "label: 'Assistant'");
  final side = sideControl(.top);
  final align = alignControl(.end);
  const enabled = interactiveControl;
  const model = PlaygroundState('Model', 'fast');
  const models = [
    ('Fast', 'fast', 'For everyday questions'),
    ('Smart', 'smart', 'Thinks for longer'),
    ('Creative', 'creative', 'For drafts and ideas'),
  ];
  return Playground(
    controls: [
      descriptions,
      unavailable,
      empty,
      label,
      side,
      align,
      enabled,
      model,
    ],
    builder: (context, v) => CModelSelector<String>(
      label: v(label) ? 'Assistant' : 'Model',
      side: v(side),
      align: v(align),
      value: v(empty) ? null : v(model),
      onChanged: v(enabled)
          ? (value) {
              v
                ..set(empty, false)
                ..set(model, value);
            }
          : null,
      models: [
        for (final (name, value, description) in models)
          COption(
            name,
            value: value,
            description: v(descriptions) ? description : null,
            enabled: !v(unavailable) || value != 'creative',
          ),
      ],
    ),
    code: (v) => codeFile(
      [camberImport, aiImport, widgetsImport],
      v(enabled)
          ? 'Widget modelSelector(ValueChanged<String> choose)'
          : 'Widget modelSelector()',
      v.write('CModelSelector<String>', [
        if (v(empty)) 'value: null' else "value: '${v(model)}'",
        if (v(enabled)) 'onChanged: choose' else 'onChanged: null',
        writeItems(name: 'models', [
          for (final (name, value, description) in models)
            writeCall('const COption', [
              "'$name'",
              "value: '$value'",
              if (v(descriptions)) "description: '$description'",
              if (v(unavailable) && value == 'creative') 'enabled: false',
            ]),
        ]),
      ]),
    ),
  );
}

Widget _model(BuildContext context) => demos([
  Demo(
    title: 'In a prompt',
    note: 'The next prompt goes to the chosen model.',
    child: Stateful<(String, String?)>(
      initial: ('fast', null),
      builder: (value, change) => Column(
        crossAxisAlignment: .stretch,
        spacing: 8,
        children: [
          CPromptInput(
            trailing: [
              CModelSelector(
                value: value.$1,
                onChanged: (model) => change((model, value.$2)),
                models: [
                  COption(
                    'Fast',
                    value: 'fast',
                    description: 'For everyday questions',
                    leading: DemoIcon.bolt.widget,
                  ),
                  COption(
                    'Smart',
                    value: 'smart',
                    description: 'Thinks for longer',
                    leading: DemoIcon.star.widget,
                  ),
                ],
              ),
            ],
            onSubmitted: (_) => change((value.$1, value.$1)),
          ),
          _Status(switch (value.$2) {
            null => 'Nothing sent yet',
            final model => 'Sent to the $model model',
          }),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Choose something else',
    note: 'The values can be of any type.',
    child: Stateful<int>(
      initial: 1,
      builder: (effort, change) => Align(
        alignment: .centerStart,
        child: CModelSelector(
          label: 'Effort',
          side: .bottom,
          align: .start,
          value: effort,
          onChanged: change,
          models: const [
            COption('Low', value: 0, description: 'Answers right away'),
            COption('Medium', value: 1),
            COption('High', value: 2, description: 'Checks its work'),
          ],
        ),
      ),
    ),
  ),
]);

// Voice button

Playground _voicePlayground(BuildContext context) {
  const listening = PlaygroundToggle('Listening', true);
  const level = PlaygroundSlider(
    'Level',
    .6,
    max: 1,
    param: 'level',
    omit: 0.0,
  );
  final size = playgroundEnum('Size', CSize.values, CSize.sm, param: 'size');
  final label = PlaygroundToggle.on('Other label', "label: 'Dictate'");
  const enabled = interactiveControl;
  return Playground(
    controls: [listening, level, size, label, enabled],
    builder: (context, v) => CVoiceButton(
      listening: v(listening),
      level: v(level),
      size: v(size),
      label: v(label) ? 'Dictate' : 'Voice input',
      onChanged: v(enabled) ? (value) => v.set(listening, value) : null,
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      v(enabled)
          ? 'Widget voiceButton(ValueChanged<bool> listen)'
          : 'Widget voiceButton()',
      v.write('CVoiceButton', [
        'listening: ${v(listening)}',
        if (v(enabled)) 'onChanged: listen' else 'onChanged: null',
      ]),
    ),
  );
}

Widget _voice(BuildContext context) => demos(const [
  Demo(
    title: 'Dictate a prompt',
    note: 'The level and the words are made up. The microphone stays off.',
    child: _Dictation(),
  ),
]);

class _Dictation extends StatefulWidget {
  const new();

  @override
  State<_Dictation> createState() => _DictationState();
}

class _DictationState extends State<_Dictation> {
  static final List<String> _words = 'Draft a short note about the new release'
      .split(' ');

  final _text = TextEditingController();
  Timer? _timer;
  int _ticks = 0;
  double _level = 0;

  void _listen(bool on) {
    _timer?.cancel();
    setState(() {
      _timer = null;
      _level = 0;
      if (!on) return;
      _ticks = 0;
      _text.clear();
      _timer = Timer.periodic(const Duration(milliseconds: 160), _hear);
    });
  }

  void _hear(Timer timer) {
    _ticks++;
    final heard = _ticks ~/ 2;
    if (heard > _words.length) {
      _listen(false);
      return;
    }
    setState(() {
      _level = .5 + .5 * math.sin(_ticks * 1.9);
      _text.text = _words.take(heard).join(' ');
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listening = _timer != null;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        CPromptInput(
          controller: _text,
          placeholder: listening ? 'Listening' : 'Type or speak',
          trailing: [
            CVoiceButton(
              listening: listening,
              level: _level,
              onChanged: _listen,
            ),
          ],
          onSubmitted: (_) => _listen(false),
        ),
        _Status(listening ? 'Listening' : 'Microphone off'),
      ],
    );
  }
}
