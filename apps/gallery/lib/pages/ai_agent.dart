import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_ai/camber_ai.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playground.dart';
import 'package:camber_gallery/playgrounds/common.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> aiAgentPages = [
  GalleryPage(
    id: 'tool-call',
    title: 'Tool call',
    summary: 'Shows what a tool is doing, with its details one tap away.',
    keywords: 'ai agent function action status running failed retry',
    playground: _toolPlayground,
    builder: _tool,
  ),
  GalleryPage(
    id: 'reasoning',
    title: 'Reasoning',
    summary: 'Folds away a summary of how a reply came about.',
    keywords: 'ai agent thinking thought steps chain',
    playground: _reasoningPlayground,
    builder: _reasoning,
  ),
  GalleryPage(
    id: 'approval',
    title: 'Approval',
    summary: 'Asks before an agent does something, and shows the decision.',
    keywords: 'ai agent permission confirm allow deny approve',
    playground: _approvalPlayground,
    builder: _approval,
  ),
  GalleryPage(
    id: 'artifact',
    title: 'Artifact',
    summary: 'Shows a result next to its source.',
    keywords: 'ai agent preview code canvas result output',
    playground: _artifactPlayground,
    builder: _artifact,
  ),
  GalleryPage(
    id: 'sources',
    title: 'Sources',
    summary: 'Lists what a reply is based on.',
    keywords: 'ai references links citations grounding search',
    playground: _sourcesPlayground,
    builder: _sources,
  ),
  GalleryPage(
    id: 'citation',
    title: 'Citation',
    summary: 'Points from a sentence to its source.',
    keywords: 'ai reference footnote link inline number',
    playground: _citationPlayground,
    builder: _citation,
  ),
];

Widget _start(Widget child) => Align(alignment: .centerStart, child: child);

class _Muted extends StatelessWidget {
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

// Tool call

Playground _toolPlayground(BuildContext context) {
  final status = playgroundEnum(
    'Status',
    CToolStatus.values,
    CToolStatus.running,
  );
  const open = PlaygroundToggle('Starts open', false, param: 'initiallyOpen');
  final label = PlaygroundToggle.on(
    'Other status text',
    "statusLabel: 'Step 2 of 3'",
  );
  const code = PlaygroundToggle('Code as details', false);
  return Playground(
    controls: [status, open, label, code],
    builder: (context, v) => CToolCall(
      'Search files',
      // Only the first build looks at it.
      key: ValueKey(v(open)),
      status: v(status),
      statusLabel: v(label) ? 'Step 2 of 3' : null,
      initiallyOpen: v(open),
      child: v(code)
          ? const CCodeBlock('{"query": "release"}', language: 'json')
          : const Text('Looks for “release” in the docs folder.'),
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      'Widget toolCall()',
      writeCall('CToolCall', [
        "'Search files'",
        'status: .${v(status).name}',
        ...v.arguments(),
        if (v(code))
          "child: const CCodeBlock(\n  '{\"query\": \"release\"}',\n"
              "  language: 'json',\n)"
        else
          "child: const Text('Looks for “release” in the docs folder.')",
      ]),
    ),
  );
}

Widget _tool(BuildContext context) => demos(const [
  Demo(
    title: 'Run, fail and retry',
    note: 'Nothing really runs. The first try fails.',
    child: _ToolRun(),
  ),
  Demo(
    title: 'Several steps',
    note: 'Each step waits for the one before it.',
    child: _ToolSteps(),
  ),
  Demo(
    title: 'Ask before running',
    note: 'The tool waits for a decision inside its details.',
    child: _GuardedTool(),
  ),
]);

class _ToolRun extends StatefulWidget {
  const new();

  @override
  State<_ToolRun> createState() => _ToolRunState();
}

class _ToolRunState extends State<_ToolRun> {
  CToolStatus _status = .pending;
  bool _retried = false;
  Timer? _timer;

  bool get _busy => _timer?.isActive ?? false;

  void _run({bool retry = false}) {
    setState(() {
      _status = .pending;
      _retried = retry;
      _timer = Timer(const Duration(milliseconds: 700), () {
        setState(() {
          _status = .running;
          _timer = Timer(const Duration(milliseconds: 1800), () {
            setState(() => _status = _retried ? .completed : .failed);
          });
        });
      });
    });
  }

  void _cancel() {
    _timer?.cancel();
    setState(() => _status = .cancelled);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      CToolCall(
        'Run tests',
        status: _status,
        initiallyOpen: true,
        child: Text(switch (_status) {
          .running => 'Running 48 tests.',
          .completed => 'All 48 tests passed.',
          .failed => '1 of 48 tests took too long.',
          .cancelled => 'Stopped before it was done.',
          _ => 'Waiting for a free machine.',
        }),
      ),
      _start(
        _busy
            ? CButton('Cancel', size: .sm, variant: .soft, onPressed: _cancel)
            : CButton(
                switch (_status) {
                  .failed => 'Retry',
                  .pending => 'Run',
                  _ => 'Run again',
                },
                size: .sm,
                onPressed: () => _run(retry: _status == .failed),
              ),
      ),
    ],
  );
}

class _ToolSteps extends StatefulWidget {
  const new();

  @override
  State<_ToolSteps> createState() => _ToolStepsState();
}

class _ToolStepsState extends State<_ToolSteps> {
  static const _steps = [
    ('Read changelog', 'Found 3 entries in CHANGELOG.md.'),
    ('Group changes', '2 features and 1 fix.'),
    ('Write summary', 'Saved as a draft.'),
  ];

  Timer? _timer;

  /// How many steps are done, or null before the start.
  int? _done;

  void _run() {
    _timer?.cancel();
    setState(() => _done = 0);
    _timer = Timer.periodic(const Duration(milliseconds: 1300), (timer) {
      setState(() => _done = _done! + 1);
      if (_done == _steps.length) timer.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final done = _done;
    return Column(
      crossAxisAlignment: .stretch,
      spacing: 8,
      children: [
        for (final (i, (title, result)) in _steps.indexed)
          CToolCall(
            title,
            status: done == null || i > done
                ? .pending
                : i == done
                ? .running
                : .completed,
            child: Text(
              done != null && i < done ? result : 'The result appears here.',
            ),
          ),
        _start(
          CButton(
            done == null ? 'Start' : 'Start over',
            size: .sm,
            onPressed: done != null && done < _steps.length ? null : _run,
          ),
        ),
      ],
    );
  }
}

class _GuardedTool extends StatefulWidget {
  const new();

  @override
  State<_GuardedTool> createState() => _GuardedToolState();
}

class _GuardedToolState extends State<_GuardedTool> {
  CToolStatus _status = .approvalRequired;
  CApprovalDecision? _decision;
  Timer? _timer;

  void _decide(CApprovalDecision decision) {
    setState(() {
      _decision = decision;
      _status = decision == .approved ? .running : .cancelled;
    });
    if (decision == .denied) return;
    _timer = Timer(const Duration(seconds: 2), () {
      setState(() => _status = .completed);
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
    spacing: 12,
    children: [
      CToolCall(
        'Delete old drafts',
        status: _status,
        initiallyOpen: true,
        child: CApproval(
          'Delete 4 drafts?',
          description: 'They can be restored for 30 days.',
          value: _decision,
          onChanged: _decide,
        ),
      ),
      _start(
        CButton(
          'Reset',
          size: .sm,
          variant: .soft,
          onPressed: _status == .completed || _status == .cancelled
              ? () => setState(() {
                  _status = .approvalRequired;
                  _decision = null;
                })
              : null,
        ),
      ),
    ],
  );
}

// Reasoning

Playground _reasoningPlayground(BuildContext context) {
  final label = PlaygroundToggle.on(
    'Other label',
    "label: 'Thought for 6 seconds'",
    initial: true,
  );
  final leading = PlaygroundToggle.on('Icon', 'leading: icon');
  const open = PlaygroundToggle('Starts open', false, param: 'initiallyOpen');
  return Playground(
    controls: [label, leading, open],
    builder: (context, v) => CReasoning(
      key: ValueKey(v(open)),
      label: v(label) ? 'Thought for 6 seconds' : 'Reasoning',
      leading: v(leading) ? DemoIcon.bolt.widget : null,
      initiallyOpen: v(open),
      child: const Text('Compared both plans and checked the dates.'),
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      v(leading) ? 'Widget reasoning(Widget icon)' : 'Widget reasoning()',
      writeCall('CReasoning', [
        ...v.arguments(),
        "child: const Text('Compared both plans and checked the dates.')",
      ]),
    ),
  );
}

Widget _reasoning(BuildContext context) => demos(const [
  Demo(
    title: 'Think, then answer',
    note: 'It opens while thinking, and closes when the answer is there.',
    child: _Thinking(),
  ),
  Demo(
    title: 'In a reply',
    child: CMessage.assistant(
      child: Column(
        crossAxisAlignment: .stretch,
        mainAxisSize: .min,
        children: [
          CReasoning(
            label: 'Thought for 2 seconds',
            child: Text('Looked up the opening hours for a public holiday.'),
          ),
          Text('The museum closes at 4 pm on Monday.'),
        ],
      ),
    ),
  ),
]);

class _Thinking extends StatefulWidget {
  const new();

  @override
  State<_Thinking> createState() => _ThinkingState();
}

class _ThinkingState extends State<_Thinking> {
  static const _steps = [
    'Read the question twice.',
    'Compared the train with the bus.',
    'Checked the last departure.',
  ];

  Timer? _timer;
  int _seconds = 0;
  bool _open = false;

  void _think() {
    setState(() {
      _seconds = 0;
      _open = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (++_seconds <= _steps.length) return;
        timer.cancel();
        _open = false;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final started = _timer != null;
    final thinking = _timer?.isActive ?? false;
    return Column(
      crossAxisAlignment: .stretch,
      children: [
        CReasoning(
          label: thinking
              ? 'Thinking'
              : started
              ? 'Thought for $_seconds seconds'
              : 'Not started',
          open: _open,
          onChanged: (open) => setState(() => _open = open),
          leading: SizedBox.square(
            dimension: 16,
            child: thinking
                ? const CSpinner(size: .sm)
                : IconTheme.merge(
                    data: const IconThemeData(size: 16),
                    child: DemoIcon.bolt.widget,
                  ),
          ),
          child: Column(
            crossAxisAlignment: .start,
            children: [
              for (final (i, step) in _steps.indexed)
                CReveal(
                  visible: started && i < _seconds,
                  transition: .rise,
                  child: Padding(
                    padding: const .only(bottom: 4),
                    child: Text(step),
                  ),
                ),
            ],
          ),
        ),
        CReveal(
          visible: started && !thinking,
          transition: .rise,
          child: const Padding(
            padding: .fromLTRB(8, 0, 8, 12),
            child: Text('Take the train. The last one leaves at 11:40 pm.'),
          ),
        ),
        _start(
          CButton(
            started ? 'Ask again' : 'Ask',
            size: .sm,
            onPressed: thinking ? null : _think,
          ),
        ),
      ],
    );
  }
}

// Approval

Playground _approvalPlayground(BuildContext context) {
  const state = PlaygroundChoice('State', 'Asking', {
    'Asking': 'Asking',
    'Saving': 'Saving',
    'Approved': 'Approved',
    'Denied': 'Denied',
  });
  final description = PlaygroundToggle.on(
    'Description',
    "description: 'Everyone can see it.'",
    initial: true,
  );
  final details = PlaygroundToggle.on(
    'Details',
    "child: const Text('Release notes, version 2.4')",
  );
  final labels = PlaygroundToggle.on(
    'Other buttons',
    "approveLabel: 'Publish'",
  );
  return Playground(
    controls: [state, description, details, labels],
    builder: (context, v) => CApproval(
      'Publish this page?',
      description: v(description) ? 'Everyone can see it.' : null,
      approveLabel: v(labels) ? 'Publish' : 'Approve',
      denyLabel: v(labels) ? 'Not now' : 'Deny',
      value: switch (v(state)) {
        'Approved' => .approved,
        'Denied' => .denied,
        _ => null,
      },
      onChanged: v(state) == 'Saving'
          ? null
          : (decision) => v.set(state, titleOf(decision)),
      child: v(details) ? const Text('Release notes, version 2.4') : null,
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      v(state) == 'Saving'
          ? 'Widget approval()'
          : 'Widget approval(ValueChanged<CApprovalDecision> decide)',
      v.write('CApproval', [
        "'Publish this page?'",
        if (v(state) == 'Approved' || v(state) == 'Denied')
          'value: .${v(state).toLowerCase()}',
        if (v(state) == 'Saving') 'onChanged: null' else 'onChanged: decide',
        if (v(labels)) "denyLabel: 'Not now'",
      ]),
    ),
  );
}

Widget _approval(BuildContext context) => demos([
  const Demo(
    title: 'Save, then confirm',
    note: 'Saving is simulated. Nothing is shared.',
    child: _SavedApproval(),
  ),
  const Demo(
    title: 'Try again when saving fails',
    note: 'The first try fails, and the buttons can be used again.',
    child: _SavedApproval(fails: true),
  ),
  Demo(
    title: 'Show what will change',
    child: Stateful<CApprovalDecision?>(
      initial: null,
      builder: (value, change) => CApproval(
        'Change the meeting?',
        approveLabel: 'Move it',
        denyLabel: 'Keep it',
        approvedLabel: 'Moved',
        deniedLabel: 'Kept',
        value: value,
        onChanged: change,
        child: const Text('Design review, from 2 pm to 4 pm'),
      ),
    ),
  ),
]);

class _SavedApproval extends StatefulWidget {
  const new({this.fails = false});

  final bool fails;

  @override
  State<_SavedApproval> createState() => _SavedApprovalState();
}

class _SavedApprovalState extends State<_SavedApproval> {
  late bool _fails = widget.fails;
  CApprovalDecision? _decision;
  Timer? _timer;
  String _status = 'Waiting for you';

  void _save(CApprovalDecision decision) => setState(() {
    _status = 'Saving';
    _timer = Timer(const Duration(milliseconds: 1100), () {
      setState(() {
        _timer = null;
        _status = _fails ? 'Could not save. Try again.' : 'Saved';
        if (!_fails) _decision = decision;
        _fails = false;
      });
    });
  });

  void _reset() => setState(() {
    _decision = null;
    _fails = widget.fails;
    _status = 'Waiting for you';
  });

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 12,
    children: [
      CApproval(
        'Share the report?',
        description: 'Anyone with the link can read it.',
        value: _decision,
        onChanged: _timer == null ? _save : null,
      ),
      Wrap(
        spacing: 12,
        runSpacing: 8,
        alignment: .spaceBetween,
        crossAxisAlignment: .center,
        children: [
          _Muted(_status),
          CButton(
            'Reset',
            size: .sm,
            variant: .soft,
            onPressed: _decision == null ? null : _reset,
          ),
        ],
      ),
    ],
  );
}

// Artifact

const _notes = '**Version 2.4**\n\n- Preview a draft\n- Restore a page';

Playground _artifactPlayground(BuildContext context) {
  final view = playgroundEnum(
    'View',
    CArtifactView.values,
    CArtifactView.preview,
  );
  const source = PlaygroundToggle('Source', true);
  final labels = PlaygroundToggle.on(
    'Other tab names',
    "previewLabel: 'Result'",
  );
  return Playground(
    controls: [view, source, labels],
    builder: (context, v) => CArtifact(
      'Release notes',
      value: v(view),
      onChanged: (value) => v.set(view, value),
      previewLabel: v(labels) ? 'Result' : 'Preview',
      sourceLabel: v(labels) ? 'Markdown' : 'Source',
      preview: const CMarkdown(_notes),
      source: v(source) ? const CCodeBlock(_notes, language: 'md') : null,
    ),
    code: (v) {
      final call = codeFile(
        [aiImport, widgetsImport],
        'Widget artifact(ValueChanged<CArtifactView> show)',
        v.write('CArtifact', [
          "'Release notes'",
          'value: .${v(view).name}',
          'onChanged: show',
          'preview: const CMarkdown(notes)',
          if (v(source)) "source: const CCodeBlock(notes, language: 'md')",
          if (v(labels)) "sourceLabel: 'Markdown'",
        ]),
      );
      return "$call\n\nconst notes = '''\n$_notes''';";
    },
  );
}

Widget _artifact(BuildContext context) => demos([
  const Demo(
    title: 'A result to try, and its source',
    note: 'The tip is worked out here. The source is only shown.',
    child: CArtifact(
      'Tip calculator',
      preview: _TipCalculator(),
      source: CCodeBlock(
        'double tip(double bill, int percent) {\n'
        '  return bill * percent / 100;\n'
        '}',
        language: 'dart',
      ),
    ),
  ),
  Demo(
    title: 'Switch from outside',
    note: 'The app decides which view is open.',
    child: Stateful<CArtifactView>(
      initial: .preview,
      builder: (view, change) => Column(
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          CArtifact(
            'Release notes',
            value: view,
            onChanged: change,
            preview: const CMarkdown(_notes),
            source: const CCodeBlock(_notes, language: 'md'),
          ),
          _start(
            CButton(
              view == .preview ? 'Show the source' : 'Show the result',
              size: .sm,
              variant: .soft,
              onPressed: () => change(view == .preview ? .source : .preview),
            ),
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Only a result',
    note: 'Without a source, there are no tabs.',
    child: CArtifact(
      'Storage',
      preview: CProgress(value: .6, label: '12 of 20 GB used'),
    ),
  ),
]);

class _TipCalculator extends StatefulWidget {
  const new();

  @override
  State<_TipCalculator> createState() => _TipCalculatorState();
}

class _TipCalculatorState extends State<_TipCalculator> {
  double _bill = 40;
  int _percent = 15;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: .stretch,
    spacing: 16,
    children: [
      CSlider(
        label: 'Bill',
        value: _bill,
        min: 10,
        max: 200,
        divisions: 19,
        format: (value) => '\$${value.round()}',
        onChanged: (value) => setState(() => _bill = value),
      ),
      CTabs<int>(
        expand: true,
        size: .sm,
        value: _percent,
        onChanged: (value) => setState(() => _percent = value),
        tabs: const [
          CTab('10%', value: 10),
          CTab('15%', value: 15),
          CTab('20%', value: 20),
        ],
      ),
      Text(
        'Tip: \$${(_bill * _percent / 100).toStringAsFixed(2)}',
        style: CTheme.of(context).text.lg.medium,
      ),
    ],
  );
}

// Sources

const _references = [
  ('Travel guide', 'Trains run until midnight on weekends.'),
  ('Timetable', 'The last train leaves at 11:40 pm.'),
  ('City map', 'The station is a short walk from the harbor.'),
  ('Ticket prices', 'A day ticket costs less than two single ones.'),
  ('Station notice', 'The north entrance is closed until May.'),
  ('Weather report', 'Light rain is likely in the evening.'),
];

Playground _sourcesPlayground(BuildContext context) {
  const count = PlaygroundSlider('Sources', 4, max: 6);
  const open = PlaygroundToggle('Starts open', true, param: 'initiallyOpen');
  final label = PlaygroundToggle.on('Other label', "label: 'Read more'");
  const numbers = PlaygroundToggle('Numbers', false);
  const pressable = PlaygroundToggle('Can be opened', true);
  return Playground(
    controls: [count, open, numbers, pressable, label],
    builder: (context, v) => CSources(
      key: ValueKey(v(open)),
      initiallyOpen: v(open),
      label: v(label) ? 'Read more' : null,
      children: [
        for (final (i, (name, text))
            in _references.take(v(count).round()).indexed)
          CCitation(
            v(numbers) ? '${i + 1}' : name,
            semanticLabel: v(numbers) ? name : null,
            onPressed: v(pressable) ? () => CToast.show(context, text) : null,
          ),
      ],
    ),
    code: (v) => codeFile(
      [aiImport, widgetsImport],
      v(pressable)
          ? 'Widget sources(ValueChanged<String> open)'
          : 'Widget sources()',
      v.write(
        'CSources',
        [
          if (v(open)) 'initiallyOpen: true',
          if (v(count) < 1)
            'children: const []'
          else
            writeItems(name: 'children', [
              for (final (i, (name, _))
                  in _references.take(v(count).round()).indexed)
                writeCall(v(pressable) ? 'CCitation' : 'const CCitation', [
                  if (v(numbers)) "'${i + 1}'" else "'$name'",
                  if (v(numbers)) "semanticLabel: '$name'",
                  if (v(pressable)) "onPressed: () => open('$name')",
                ]),
            ]),
        ],
        of: [label],
      ),
    ),
  );
}

Widget _sources(BuildContext context) => demos([
  const Demo(
    title: 'Look inside a source',
    note: 'Choose one to read what it says.',
    child: _SourceReader(),
  ),
  Demo(
    title: 'Your own rows',
    note: 'Anything can be a source, not only a citation.',
    child: CSources(
      label: 'Files used',
      children: [
        for (final (name, size) in const [
          ('budget.xlsx', '64 KB'),
          ('plan.md', '3 KB'),
        ])
          CAttachment(name, description: size),
      ],
    ),
  ),
]);

class _SourceReader extends StatefulWidget {
  const new();

  @override
  State<_SourceReader> createState() => _SourceReaderState();
}

class _SourceReaderState extends State<_SourceReader> {
  int? _shown;

  @override
  Widget build(BuildContext context) => CMessage.assistant(
    child: Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        const Text('You can still take the train home after the concert.'),
        CSources(
          children: [
            for (final (i, (name, _)) in _references.indexed)
              CCitation(
                name,
                onPressed: () =>
                    setState(() => _shown = _shown == i ? null : i),
              ),
          ],
        ),
        _Excerpt(_shown),
      ],
    ),
  );
}

/// What one of the [_references] says, if any.
class _Excerpt extends StatelessWidget {
  const new(this.index);

  final int? index;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return CReveal(
      visible: index != null,
      transition: .reveal,
      child: switch (index) {
        null => null,
        final index => Padding(
          padding: const .only(top: 8),
          child: CCard(
            variant: .outlined,
            style: CCardStyle(
              padding: const .all(12),
              title: theme.text.sm.medium,
            ),
            title: _references[index].$1,
            description: _references[index].$2,
          ),
        ),
      },
    );
  }
}

// Citation

Playground _citationPlayground(BuildContext context) {
  const number = PlaygroundToggle('Number', true);
  const pressable = PlaygroundToggle('Can be opened', true);
  final icon = PlaygroundToggle.on('Icon', 'leading: icon');
  const sentence = PlaygroundToggle('In a sentence', true);
  return Playground(
    controls: [number, pressable, icon, sentence],
    builder: (context, v) {
      final citation = CCitation(
        v(number) ? '1' : 'Timetable',
        semanticLabel: v(number) ? 'Timetable' : null,
        leading: v(icon) ? DemoIcon.star.widget : null,
        onPressed: v(pressable)
            ? () => CToast.show(context, _references[1].$2)
            : null,
      );
      if (!v(sentence)) return Center(child: citation);
      return Text.rich(
        TextSpan(
          text: 'The last train leaves at 11:40 pm ',
          children: [WidgetSpan(alignment: .middle, child: citation)],
        ),
      );
    },
    code: (v) {
      final parameters = [
        if (v(pressable)) 'VoidCallback open',
        if (v(icon)) 'Widget icon',
      ];
      final citation = v.write('CCitation', [
        if (v(number)) "'1'" else "'Timetable'",
        if (v(number)) "semanticLabel: 'Timetable'",
        if (v(pressable)) 'onPressed: open',
      ]);
      return codeFile(
        [aiImport, widgetsImport],
        'Widget citation(${parameters.join(', ')})',
        !v(sentence)
            ? citation
            : writeCall('Text.rich', [
                writeCall('TextSpan', [
                  "text: 'The last train leaves at 11:40 pm '",
                  writeItems(name: 'children', [
                    writeCall('WidgetSpan', [
                      'alignment: .middle',
                      'child: $citation',
                    ]),
                  ]),
                ]),
              ]),
      );
    },
  );
}

Widget _citation(BuildContext context) => demos([
  const Demo(
    title: 'Cite inside a reply',
    note: 'Press a number to see where the sentence comes from.',
    child: _CitedReply(),
  ),
  Demo(
    title: 'Names and icons',
    note: 'Without an action, they are only labels.',
    child: DemoRow(
      children: [
        CCitation('Timetable', leading: DemoIcon.bell.widget),
        CCitation('City map', leading: DemoIcon.share.widget),
        const CCitation('A very long title that is cut off when it is narrow'),
      ],
    ),
  ),
]);

class _CitedReply extends StatefulWidget {
  const new();

  @override
  State<_CitedReply> createState() => _CitedReplyState();
}

class _CitedReplyState extends State<_CitedReply> {
  int? _shown;

  InlineSpan _cite(int i) => WidgetSpan(
    alignment: .middle,
    child: CCitation(
      '${i + 1}',
      semanticLabel: _references[i].$1,
      style: _shown == i ? const CChipStyle(color: .accent) : null,
      onPressed: () => setState(() => _shown = _shown == i ? null : i),
    ),
  );

  @override
  Widget build(BuildContext context) => CMessage.assistant(
    child: Column(
      crossAxisAlignment: .stretch,
      mainAxisSize: .min,
      children: [
        Text.rich(
          TextSpan(
            children: [
              const TextSpan(text: 'Trains run late on weekends '),
              _cite(0),
              const TextSpan(text: ', and the last one leaves at 11:40 pm '),
              _cite(1),
              const TextSpan(text: '. The station is close to the harbor '),
              _cite(2),
              const TextSpan(text: '.'),
            ],
          ),
        ),
        _Excerpt(_shown),
      ],
    ),
  );
}
