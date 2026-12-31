import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/display.dart';
import 'package:camber_gallery/playgrounds/feedback.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:flutter/widgets.dart';

const progressPage = GalleryPage(
  id: 'progress',
  title: 'Progress',
  summary: 'Shows how much of a task is done.',
  keywords: 'bar ring',
  playground: progressPlayground,
  builder: _progress,
);
const numberFieldPage = GalleryPage(
  id: 'number-field',
  title: 'Number field',
  summary: 'Type a number or adjust it in steps.',
  keywords: 'stepper quantity input',
  playground: numberFieldPlayground,
  builder: _numbers,
);
const badgePage = GalleryPage(
  id: 'badge',
  title: 'Badge',
  summary: 'Adds a count or status dot to a corner.',
  keywords: 'count dot',
  playground: badgePlayground,
  builder: _badges,
);
const separatorPage = GalleryPage(
  id: 'separator',
  title: 'Separator',
  summary: 'A line between parts of a page.',
  keywords: 'divider line',
  playground: separatorPlayground,
  builder: _separator,
);
const listPage = GalleryPage(
  id: 'list',
  title: 'List',
  summary: 'Groups related settings and destinations.',
  playground: listPlayground,
  builder: _list,
);

Widget _progress(BuildContext context) => demos([
  const Demo(
    title: 'Photo backup',
    code: r'''
CProgress(
  label: 'Camera roll',
  value: synced / 40,
  valueText: '$synced of 40',
)''',
    child: _Backup(),
  ),
  const Demo(
    title: 'Waiting for a total',
    note:
        'Use a spinner for a short wait. Use progress when you expect a total.',
    code: '''CProgress(label: 'Preparing files', value: null)''',
    child: CProgress(label: 'Preparing files', value: null, size: CSize.sm),
  ),
  Demo(
    title: 'Rings',
    code: '''CProgress.circle(value: .75, size: .lg, child: Text('75%'))''',
    child: DemoRow(
      children: [
        const CProgress.circle(
          value: null,
          size: CSize.sm,
          semanticLabel: 'Connecting',
        ),
        const CProgress.circle(
          value: .6,
          color: CColor.warning,
          semanticLabel: 'Storage used',
        ),
        const CProgress.circle(
          value: .75,
          size: CSize.lg,
          semanticLabel: 'Downloaded',
          child: Text('75%'),
        ),
        CProgress.circle(
          value: 1,
          color: CColor.success,
          semanticLabel: 'Saved',
          child: DemoIcon.check.widget,
        ),
      ],
    ),
  ),
  Demo(
    title: 'Move it yourself',
    code: '''
CProgress(value: value, size: .lg)
CProgress.circle(value: value, size: .lg)''',
    child: Stateful<double>(
      initial: .4,
      builder: (value, change) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            spacing: 16,
            children: [
              CProgress.circle(
                value: value,
                size: .lg,
                semanticLabel: 'Ring',
                child: Text('${(value * 100).round()}'),
              ),
              Expanded(
                child: Column(
                  spacing: 16,
                  children: [
                    for (final size in CSize.values)
                      CProgress(
                        value: value,
                        size: size,
                        semanticLabel: titleOf(size),
                      ),
                  ],
                ),
              ),
            ],
          ),
          CSlider(label: 'Value', value: value, onChanged: change),
        ],
      ),
    ),
  ),
]);

class _Backup extends StatefulWidget {
  const new();
  @override
  State<_Backup> createState() => _BackupState();
}

class _BackupState extends State<_Backup> {
  int _synced = 24;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 12,
    children: [
      CProgress(
        value: _synced / 40,
        label: 'Camera roll',
        valueText: '$_synced of 40',
      ),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: CButton(
          _synced == 40 ? 'Start over' : 'Sync 8 photos',
          size: CSize.sm,
          onPressed: () =>
              setState(() => _synced = _synced == 40 ? 0 : _synced + 8),
          variant: .soft,
        ),
      ),
    ],
  );
}

Widget _numbers(BuildContext context) => demos([
  Demo(
    title: 'Table reservation',
    note: 'Hold either button to speed up. Try the arrow keys while editing.',
    code: '''
CNumberField(
  label: 'Guests',
  min: 1,
  max: 12,
  value: guests,
  onChanged: setGuests,
)''',
    child: Stateful<int>(
      initial: 4,
      builder: (value, onChanged) => CNumberField(
        label: 'Guests',
        description: 'Up to 12 people per table.',
        value: value,
        min: 1,
        max: 12,
        onChanged: onChanged,
      ),
    ),
  ),
  Demo(
    title: 'Quarter steps',
    code: '''
CNumberField(
  step: .25,
  decimals: 2,
  min: 0,
  value: price,
  onChanged: setPrice,
)''',
    child: Stateful<double>(
      initial: 12.5,
      builder: (value, onChanged) => CNumberField(
        label: 'Price per person (USD)',
        value: value,
        min: 0,
        step: .25,
        decimals: 2,
        onChanged: onChanged,
      ),
    ),
  ),
  Demo(
    title: 'In a cart',
    code: '''
CNumberField(
  compact: true,
  semanticLabel: 'Quantity',
  min: 1,
  value: quantity,
  onChanged: setQuantity,
)''',
    child: Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 12,
      runSpacing: 8,
      children: [
        const Text('Gift boxes'),
        Stateful<int>(
          initial: 2,
          builder: (value, onChanged) => CNumberField(
            compact: true,
            semanticLabel: 'Quantity',
            min: 1,
            max: 99,
            value: value,
            onChanged: onChanged,
          ),
        ),
      ],
    ),
  ),
  Demo(
    title: 'Empty, with a unit',
    code: '''
CNumberField<int>(
  label: 'Weight',
  value: weight,
  placeholder: '0',
  suffixText: 'kg',
  onChanged: (value) => setState(() => weight = value),
)''',
    child: Stateful<int?>(
      initial: null,
      builder: (value, change) => CNumberField<int>(
        label: 'Weight',
        value: value,
        min: 0,
        placeholder: '0',
        suffixText: 'kg',
        onChanged: change,
      ),
    ),
  ),
]);

Widget _badges(BuildContext context) => demos([
  const Demo(
    title: 'Inbox',
    note: 'Open the inbox to clear the count.',
    code: '''CBadge(count: unread, child: inboxButton)''',
    child: _Inbox(),
  ),
  const Demo(
    title: 'Availability',
    code: '''
CBadge(
  color: .success, semanticLabel: 'Online',
  alignment: .bottomEnd, child: avatar,
)''',
    child: Wrap(
      spacing: 24,
      runSpacing: 12,
      children: [
        CBadge(
          color: CColor.success,
          semanticLabel: 'Online',
          alignment: AlignmentDirectional.bottomEnd,
          child: CAvatar('Mila Park', color: CColor.accent, size: CSize.lg),
        ),
        CBadge(
          color: CColor.warning,
          semanticLabel: 'Away',
          alignment: AlignmentDirectional.bottomEnd,
          child: CAvatar('Theo Kim', size: CSize.lg),
        ),
        CBadge(
          semanticLabel: 'Busy',
          alignment: AlignmentDirectional.bottomEnd,
          child: CAvatar('Sam Cole', color: CColor.warning, size: CSize.lg),
        ),
      ],
    ),
  ),
]);

class _Inbox extends StatefulWidget {
  const new();
  @override
  State<_Inbox> createState() => _InboxState();
}

class _InboxState extends State<_Inbox> {
  int _count = 7;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 24,
    runSpacing: 16,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      CBadge(
        count: _count,
        semanticLabel: '$_count unread',
        child: CButton.icon(
          DemoIcon.mail.widget,
          onPressed: () => setState(() => _count = 0),
          label: 'Inbox',
          variant: .soft,
        ),
      ),
      CButton(
        'Add one',
        onPressed: () => setState(() => _count++),
        variant: .soft,
      ),
      CButton(
        'Add 100',
        onPressed: () => setState(() => _count += 100),
        variant: .ghost,
      ),
    ],
  );
}

Widget _list(BuildContext context) => demos([
  const Demo(
    title: 'Notification settings',
    code: '''
CList(
  header: 'On this device',
  children: [
    CListItem(
      'Push alerts',
      trailing: CSwitch(value: alerts, onChanged: setAlerts),
    ),
  ],
)''',
    child: _Settings(),
  ),
  Demo(
    title: 'Plain rows',
    note: 'Use each row directly in a scrolling list.',
    code: '''
ListView.builder(
  itemCount: teams.length,
  itemBuilder: (_, i) => CListItem(teams[i]),
)''',
    child: ListView.builder(
      primary: false,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: 3,
      itemBuilder: (context, i) {
        final team = ['Design', 'Engineering', 'Support'][i];
        return CListItem(
          team,
          leading: ExcludeSemantics(child: CAvatar(team, size: CSize.sm)),
          selected: i == 0,
        );
      },
    ),
  ),
  Demo(
    title: 'Select a workspace',
    code: '''
CListItem.custom(
  selected: selected == name,
  onPressed: () => select(name),
  child: Text(name),
)''',
    child: Stateful<String>(
      initial: 'Personal',
      builder: (value, change) => CList(
        children: [
          for (final name in ['Personal', 'Studio'])
            CListItem.custom(
              selected: value == name,
              onPressed: () => change(name),
              child: Text(name),
            ),
        ],
      ),
    ),
  ),
]);

class _Settings extends StatefulWidget {
  const new();
  @override
  State<_Settings> createState() => _SettingsState();
}

class _SettingsState extends State<_Settings> {
  bool _alerts = true;
  bool _digest = false;
  String _preview = 'When unlocked';

  Future<void> _choose() async {
    final result = await CSheet.show<String>(
      context,
      builder: (context) => CSheet(
        title: 'Show previews',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ['Always', 'When unlocked', 'Never'])
              CListItem(
                option,
                selected: _preview == option,
                chevron: false,
                onPressed: () => Navigator.pop(context, option),
                trailing: option == _preview ? DemoIcon.check.widget : null,
              ),
          ],
        ),
      ),
    );
    if (mounted && result != null) setState(() => _preview = result);
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: 24,
    children: [
      CList(
        header: 'On this device',
        children: [
          CListItem(
            'Push alerts',
            leading: DemoIcon.bell.widget,
            trailing: CSwitch(
              value: _alerts,
              onChanged: (value) => setState(() => _alerts = value),
            ),
          ),
          CListItem(
            'Previews',
            leading: DemoIcon.shield.widget,
            trailing: Text(_preview),
            enabled: _alerts,
            onPressed: _choose,
          ),
        ],
      ),
      CList(
        header: 'Email',
        footer: 'Sent on Mondays at 9 AM in your time zone.',
        children: [
          CListItem(
            'Weekly digest',
            leading: DemoIcon.mail.widget,
            description: 'Highlights from your teams',
            trailing: CCheckbox(
              value: _digest,
              onChanged: (value) => setState(() => _digest = value),
            ),
          ),
        ],
      ),
      CList(
        children: [
          CListItem(
            'Clear notifications',
            leading: DemoIcon.trash.widget,
            color: .danger,
            onPressed: () => CToast.show(context, 'Notifications cleared'),
          ),
        ],
      ),
    ],
  );
}

Widget _separator(BuildContext context) => demos([
  const Demo(
    title: 'Between sections',
    code: 'const CSeparator()',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [Text('Account'), CSeparator(), Text('Notifications')],
    ),
  ),
  const Demo(
    title: 'With a word',
    code: "const CSeparator(label: 'or')",
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CButton('Continue with email', onPressed: _noop),
        CSeparator(label: 'or'),
        CButton('Use a passkey', variant: .soft, onPressed: _noop),
      ],
    ),
  ),
  const Demo(
    title: 'Vertical',
    note: 'Between things in a row, as high as its parent.',
    code: '''
const SizedBox(
  height: 20,
  child: Row(
    spacing: 12,
    children: [Text('Edit'), CSeparator(axis: .vertical), Text('Share')],
  ),
)''',
    child: SizedBox(
      height: 24,
      child: Row(
        spacing: 12,
        children: [
          Text('Edit'),
          CSeparator(axis: Axis.vertical),
          Text('Share'),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Indented',
    note: 'Lines up with the text of rows that have an icon.',
    code: 'const CSeparator(style: .new(indent: 52))',
    child: CCard(
      style: .new(padding: EdgeInsets.symmetric(vertical: 8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CListItem('Lina Haddad', leading: CAvatar('Lina Haddad', size: .sm)),
          CSeparator(style: .new(indent: 52)),
          CListItem('Omar Ali', leading: CAvatar('Omar Ali', size: .sm)),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Thicker, in a color',
    code: 'const CSeparator(style: .new(thickness: 3, color: .accent))',
    child: CSeparator(style: .new(thickness: 3, color: .accent)),
  ),
]);

void _noop() {}
