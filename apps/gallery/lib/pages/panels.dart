import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:flutter/widgets.dart';

/// The examples of resizable panels.
Widget panelDemos(BuildContext context) => demos([
  const Demo(
    title: 'Drag the divider',
    note: 'Press it twice to put it back. The arrow keys work too.',
    code: '''
CResizablePanels(
  initialFraction: .36,
  minFirst: 80,
  maxFirst: 240,
  minSecond: 80,
  first: files,
  second: editor,
)''',
    child: _Playground(),
  ),
  const Demo(
    title: 'A panel that never changes',
    note: 'The rail stays 64 wide. Only the other two share the rest.',
    code: '''
CResizablePanels.multi(
  panels: [
    CResizablePanel(initialSize: 64, fixed: true, child: rail),
    CResizablePanel(minSize: 60, child: list),
    CResizablePanel(minSize: 60, flex: 2, child: page),
  ],
)''',
    child: SizedBox(
      height: 200,
      child: CResizablePanels.multi(
        panels: [
          CResizablePanel(initialSize: 64, fixed: true, child: _Pane('Rail')),
          CResizablePanel(minSize: 60, child: _Pane('List')),
          CResizablePanel(minSize: 60, flex: 2, child: _Pane('Page')),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Smallest and largest size',
    note: 'The first panel stays between 100 and 200.',
    code: '''
CResizablePanels(
  initialFraction: .4,
  minFirst: 100,
  maxFirst: 200,
  onChanged: (fraction) => setState(() => share = fraction),
  first: list,
  second: page,
)''',
    child: _Limits(),
  ),
  const Demo(
    title: 'Sizes in pixels',
    note:
        'The sides keep their size when the window changes, and the middle '
        'takes the rest.',
    code: '''
CResizablePanels.multi(
  panels: [
    CResizablePanel(initialSize: 90, minSize: 60, child: files),
    CResizablePanel(minSize: 80, child: editor),
    CResizablePanel(initialSize: 100, minSize: 60, child: details),
  ],
)''',
    child: SizedBox(
      height: 200,
      child: CResizablePanels.multi(
        panels: [
          CResizablePanel(initialSize: 90, minSize: 60, child: _Pane('Files')),
          CResizablePanel(minSize: 80, child: _Pane('Editor')),
          CResizablePanel(
            initialSize: 100,
            minSize: 60,
            child: _Pane('Details'),
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Above each other',
    note: 'With a line along the whole divider.',
    code: '''
CResizablePanels(
  axis: .vertical,
  initialFraction: .65,
  minFirst: 80,
  minSecond: 60,
  style: const .new(divider: .new(background: .separator)),
  first: editor,
  second: console,
)''',
    child: SizedBox(
      height: 300,
      child: CResizablePanels(
        axis: Axis.vertical,
        initialFraction: .65,
        minFirst: 80,
        minSecond: 60,
        style: .new(divider: .new(background: .separator)),
        first: _Pane('Editor'),
        second: _Pane('Console'),
      ),
    ),
  ),
  const Demo(
    title: 'A code editor',
    note: 'Drag Files shut, or use the buttons.',
    code: '''
CResizablePanels.multi(
  controller: panels,
  panels: [
    CResizablePanel(
      initialSize: 110,
      minSize: 90,
      maxSize: 220,
      collapsible: true,
      child: files,
    ),
    CResizablePanel(
      minSize: 120,
      child: CResizablePanels(
        axis: .vertical,
        initialFraction: .7,
        first: editor,
        second: terminal,
      ),
    ),
  ],
)

CButton('Files', onPressed: () => panels.toggle(0))''',
    child: _Ide(),
  ),
]);

class _Pane extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => CCard(
    variant: .filled,
    style: const CCardStyle(padding: EdgeInsets.all(8)),
    child: Center(
      child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}

class _Playground extends StatefulWidget {
  const new();

  @override
  State<_Playground> createState() => _PlaygroundState();
}

class _PlaygroundState extends State<_Playground> {
  final _panels = CResizablePanelsController();
  Axis _axis = Axis.horizontal;
  (double, double) _limits = (80, 240);
  bool _line = false;
  bool _enabled = true;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 16,
    children: [
      SizedBox(
        height: 260,
        child: CResizablePanels(
          // Another direction starts over.
          key: ValueKey(_axis),
          controller: _panels,
          axis: _axis,
          initialFraction: .36,
          minFirst: _limits.$1,
          maxFirst: _limits.$2,
          minSecond: 80,
          enabled: _enabled,
          style: _line
              ? const .new(divider: .new(background: .separator))
              : null,
          first: const _Pane('Files'),
          second: const _Pane('Editor'),
        ),
      ),
      CSlider.range(
        label: 'Size of the first panel',
        value: _limits,
        max: 300,
        divisions: 30,
        format: (value) => '${value.round()}',
        onChanged: (value) => setState(() => _limits = value),
      ),
      DemoRow(
        children: [
          CTabs<Axis>(
            value: _axis,
            onChanged: (value) => setState(() => _axis = value),
            tabs: const [
              CTab('Row', value: Axis.horizontal),
              CTab('Column', value: Axis.vertical),
            ],
          ),
          CSwitch(
            label: 'Line',
            value: _line,
            onChanged: (value) => setState(() => _line = value),
          ),
          CSwitch(
            label: 'Enabled',
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
          CButton('Reset', size: .sm, variant: .soft, onPressed: _panels.reset),
        ],
      ),
    ],
  );
}

class _Limits extends StatefulWidget {
  const new();

  @override
  State<_Limits> createState() => _LimitsState();
}

class _LimitsState extends State<_Limits> {
  final _panels = CResizablePanelsController();
  double? _share;

  @override
  Widget build(BuildContext context) {
    final share = _share;
    final pixels = _panels.sizes.firstOrNull;
    final limit = switch (pixels) {
      != null && < 100.5 => ' · smallest',
      != null && > 199.5 => ' · largest',
      _ => '',
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        SizedBox(
          height: 200,
          child: CResizablePanels(
            controller: _panels,
            initialFraction: .4,
            minFirst: 100,
            maxFirst: 200,
            onChanged: (value) => setState(() => _share = value),
            first: const _Pane('List'),
            second: const _Pane('Page'),
          ),
        ),
        Text(
          share == null || pixels == null
              ? 'Drag the divider to see the size.'
              : '${pixels.round()} px · ${(share * 100).round()}%$limit',
          style: CTheme.of(context).text.sm,
        ),
      ],
    );
  }
}

class _Ide extends StatefulWidget {
  const new();

  @override
  State<_Ide> createState() => _IdeState();
}

class _IdeState extends State<_Ide> {
  final _panels = CResizablePanelsController();
  final _editor = CResizablePanelsController();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 12,
    children: [
      DemoRow(
        children: [
          CButton(
            'Files',
            size: .sm,
            variant: .soft,
            onPressed: () => _panels.toggle(0),
          ),
          CButton(
            'Terminal',
            size: .sm,
            variant: .soft,
            onPressed: () => _editor.toggle(1),
          ),
          CButton(
            'Only the editor',
            size: .sm,
            variant: .soft,
            onPressed: () {
              _panels.collapse(0);
              _editor.collapse(1);
            },
          ),
          CButton(
            'Reset',
            size: .sm,
            variant: .ghost,
            onPressed: () {
              _panels.reset();
              _editor.reset();
            },
          ),
        ],
      ),
      SizedBox(
        height: 340,
        child: CResizablePanels.multi(
          controller: _panels,
          panels: [
            const CResizablePanel(
              initialSize: 110,
              minSize: 90,
              maxSize: 220,
              collapsible: true,
              child: _Pane('Files'),
            ),
            CResizablePanel(
              minSize: 120,
              child: CResizablePanels.multi(
                controller: _editor,
                axis: Axis.vertical,
                panels: const [
                  CResizablePanel(minSize: 100, child: _Pane('Editor')),
                  CResizablePanel(
                    initialSize: 100,
                    minSize: 70,
                    collapsible: true,
                    child: _Pane('Terminal'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
