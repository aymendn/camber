import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const progressPage = GalleryPage(
  id: 'progress',
  title: 'Progress',
  summary: 'Shows how much of a task is done.',
  builder: _progress,
);
const numberFieldPage = GalleryPage(
  id: 'number-field',
  title: 'Number field',
  summary: 'Type a number or adjust it in steps.',
  builder: _numbers,
);
const badgePage = GalleryPage(
  id: 'badge',
  title: 'Badge',
  summary: 'Adds a count or status dot to a corner.',
  builder: _badges,
);
const listPage = GalleryPage(
  id: 'list',
  title: 'List',
  summary: 'Groups related settings and destinations.',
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
          variant: CButtonVariant.secondary,
          size: CSize.sm,
          onPressed: () =>
              setState(() => _synced = _synced == 40 ? 0 : _synced + 8),
          child: Text(_synced == 40 ? 'Start over' : 'Sync 8 photos'),
        ),
      ),
    ],
  );
}

Widget _numbers(BuildContext context) => const _Numbers();

class _Numbers extends StatefulWidget {
  const new();
  @override
  State<_Numbers> createState() => _NumbersState();
}

class _NumbersState extends State<_Numbers> {
  int _guests = 4;
  double _price = 12.5;
  int _quantity = 2;

  @override
  Widget build(BuildContext context) => demos([
    Demo(
      title: 'Table reservation',
      note: 'Hold either button to speed up. Try the arrow keys while editing.',
      code: '''
CNumberField(
  label: 'Guests', min: 1, max: 12,
  value: guests, onChanged: setGuests,
)''',
      child: CNumberField(
        label: 'Guests',
        description: 'Up to 12 people per table.',
        value: _guests,
        min: 1,
        max: 12,
        onChanged: (n) => setState(() => _guests = n),
      ),
    ),
    Demo(
      title: 'Quarter steps',
      code: '''
CNumberField(
  step: .25, decimals: 2, min: 0,
  value: price, onChanged: setPrice,
)''',
      child: CNumberField(
        label: 'Price per person (USD)',
        value: _price,
        min: 0,
        step: .25,
        decimals: 2,
        onChanged: (n) => setState(() => _price = n),
      ),
    ),
    Demo(
      title: 'In a cart',
      code: '''
CNumberField(
  compact: true, semanticLabel: 'Quantity',
  min: 1, value: quantity, onChanged: setQuantity,
)''',
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        runSpacing: 8,
        children: [
          const Text('Gift boxes'),
          CNumberField(
            compact: true,
            semanticLabel: 'Quantity',
            min: 1,
            max: 99,
            value: _quantity,
            onChanged: (n) => setState(() => _quantity = n),
          ),
        ],
      ),
    ),
  ]);
}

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
          child: CAvatar(
            name: 'Mila Park',
            color: CColor.accent,
            size: CSize.lg,
          ),
        ),
        CBadge(
          color: CColor.warning,
          semanticLabel: 'Away',
          alignment: AlignmentDirectional.bottomEnd,
          child: CAvatar(name: 'Theo Kim', size: CSize.lg),
        ),
        CBadge(
          semanticLabel: 'Busy',
          alignment: AlignmentDirectional.bottomEnd,
          child: CAvatar(
            name: 'Sam Cole',
            color: CColor.warning,
            size: CSize.lg,
          ),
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
          onPressed: () => setState(() => _count = 0),
          icon: DemoIcon.mail.widget,
          semanticLabel: 'Inbox',
          variant: CButtonVariant.tertiary,
        ),
      ),
      CButton(
        onPressed: () => setState(() => _count++),
        variant: CButtonVariant.secondary,
        child: const Text('Add one'),
      ),
      CButton(
        onPressed: () => setState(() => _count += 100),
        variant: CButtonVariant.ghost,
        child: const Text('Add 100'),
      ),
    ],
  );
}

Widget _list(BuildContext context) => const _Settings();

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
    final result = await showCSheet<String>(
      context: context,
      builder: (context) => CSheet(
        title: const Text('Show previews'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final option in ['Always', 'When unlocked', 'Never'])
              CListItem(
                title: Text(option),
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
  Widget build(BuildContext context) => demos([
    Demo(
      title: 'Notification settings',
      code: '''
CList(
  header: 'On this device',
  children: [
    CListItem(
      title: const Text('Push alerts'),
      trailing: CSwitch(value: alerts, onChanged: setAlerts),
    ),
  ],
)''',
      child: Column(
        spacing: 24,
        children: [
          CList(
            header: 'On this device',
            children: [
              CListItem(
                leading: DemoIcon.bell.widget,
                title: const Text('Push alerts'),
                trailing: CSwitch(
                  value: _alerts,
                  onChanged: (value) => setState(() => _alerts = value),
                ),
              ),
              CListItem(
                leading: DemoIcon.shield.widget,
                title: const Text('Previews'),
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
                leading: DemoIcon.mail.widget,
                title: const Text('Weekly digest'),
                description: const Text('Highlights from your teams'),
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
                leading: DemoIcon.trash.widget,
                title: const Text('Clear notifications'),
                danger: true,
                onPressed: () => showCToast(
                  context: context,
                  toast: const CToast(title: Text('Notifications cleared')),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    Demo(
      title: 'Plain rows',
      note: 'Use each row directly in a scrolling list.',
      code: '''
ListView.builder(
  itemCount: teams.length,
  itemBuilder: (_, i) => CListItem(title: Text(teams[i])),
)''',
      child: ListView.builder(
        primary: false,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3,
        itemBuilder: (context, i) {
          final team = ['Design', 'Engineering', 'Support'][i];
          return CListItem(
            leading: ExcludeSemantics(
              child: CAvatar(name: team, size: CSize.sm),
            ),
            title: Text(team),
            selected: i == 0,
          );
        },
      ),
    ),
  ]);
}
