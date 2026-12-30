import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/pages/basics.dart';
import 'package:camber_gallery/pages/dates.dart';
import 'package:camber_gallery/pages/gestures.dart';
import 'package:camber_gallery/pages/popups.dart';
import 'package:camber_gallery/pages/sheet.dart';
import 'package:camber_gallery/pages/structure.dart';
import 'package:camber_gallery/pages/toast.dart';
import 'package:camber_gallery/pages/transitions.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> componentPages = [
  GalleryPage(
    id: 'button',
    title: 'Button',
    summary: 'Starts an action.',
    builder: _button,
  ),
  GalleryPage(
    id: 'text-field',
    title: 'Text field',
    summary: 'Lets people type.',
    builder: _textField,
  ),
  numberFieldPage,
  GalleryPage(
    id: 'code-field',
    title: 'Code field',
    summary: 'Takes a short code, such as one sent by text message.',
    builder: _codeField,
  ),
  selectPage,
  dateFieldPage,
  calendarPage,
  GalleryPage(
    id: 'switch',
    title: 'Switch',
    summary: 'Turns one setting on or off, effective immediately.',
    builder: _switch,
  ),
  GalleryPage(
    id: 'checkbox',
    title: 'Checkbox',
    summary: 'Selects any number of options.',
    builder: _checkbox,
  ),
  GalleryPage(
    id: 'radio',
    title: 'Radio',
    summary: 'Picks one of several options.',
    builder: _radio,
  ),
  GalleryPage(
    id: 'slider',
    title: 'Slider',
    summary: 'Picks a value from a range.',
    builder: _slider,
  ),
  GalleryPage(
    id: 'tabs',
    title: 'Tabs',
    summary: 'Switches between views.',
    builder: _tabs,
  ),
  GalleryPage(
    id: 'dialog',
    title: 'Dialog',
    summary: 'Asks for attention, on top of the page.',
    builder: _dialog,
  ),
  sheetPage,
  menuPage,
  popoverPage,
  tooltipPage,
  toastPage,
  appBarPage,
  navigationBarPage,
  scaffoldPage,
  transitionsPage,
  refreshPage,
  swipeActionsPage,
  listPage,
  GalleryPage(
    id: 'accordion',
    title: 'Accordion',
    summary: 'Titles that unfold their content.',
    builder: _accordion,
  ),
  GalleryPage(
    id: 'card',
    title: 'Card',
    summary: 'Groups related content.',
    builder: _card,
  ),
  GalleryPage(
    id: 'alert',
    title: 'Alert',
    summary: 'A message that stays on the page.',
    builder: _alert,
  ),
  GalleryPage(
    id: 'chip',
    title: 'Chip',
    summary: 'Labels a status, category or count.',
    builder: _chip,
  ),
  badgePage,
  GalleryPage(
    id: 'avatar',
    title: 'Avatar',
    summary: 'A person or thing, as a picture or initials.',
    builder: _avatar,
  ),
  progressPage,
  GalleryPage(
    id: 'loading',
    title: 'Loading',
    summary: 'Spinner and skeleton.',
    builder: _loading,
  ),
];

void _noop() {}

Widget _button(BuildContext context) => demos([
  Demo(
    title: 'Variants',
    code: '''
CButton(
  variant: .secondary,
  onPressed: save,
  child: const Text('Save'),
)''',
    child: DemoRow(
      children: [
        for (final variant in CButtonVariant.values)
          CButton(
            variant: variant,
            onPressed: _noop,
            child: Text(titleOf(variant)),
          ),
      ],
    ),
  ),
  Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        for (final size in CSize.values)
          CButton(size: size, onPressed: _noop, child: Text(titleOf(size))),
      ],
    ),
  ),
  Demo(
    title: 'With icons',
    child: DemoRow(
      children: [
        CButton(
          onPressed: _noop,
          leading: DemoIcon.plus.widget,
          child: const Text('New project'),
        ),
        CButton(
          variant: CButtonVariant.tertiary,
          onPressed: _noop,
          trailing: DemoIcon.arrow.widget,
          child: const Text('Continue'),
        ),
        CButton(
          variant: CButtonVariant.dangerSoft,
          onPressed: _noop,
          leading: DemoIcon.trash.widget,
          child: const Text('Delete'),
        ),
      ],
    ),
  ),
  Demo(
    title: 'Icon only',
    child: DemoRow(
      children: [
        for (final (icon, variant) in [
          (DemoIcon.plus, CButtonVariant.primary),
          (DemoIcon.heart, CButtonVariant.secondary),
          (DemoIcon.search, CButtonVariant.outline),
          (DemoIcon.trash, CButtonVariant.ghost),
        ])
          CButton.icon(
            variant: variant,
            onPressed: _noop,
            semanticLabel: titleOf(icon),
            icon: icon.widget,
          ),
      ],
    ),
  ),
  Demo(
    title: 'Loading',
    note: 'Press it. The width stays the same.',
    child: DemoRow(
      children: [
        Stateful<bool>(
          initial: false,
          builder: (loading, setLoading) => CButton(
            loading: loading,
            onPressed: () async {
              setLoading(true);
              await Future<void>.delayed(const Duration(seconds: 2));
              if (context.mounted) setLoading(false);
            },
            child: const Text('Save changes'),
          ),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: DemoRow(
      children: [
        CButton(onPressed: null, child: Text('Primary')),
        CButton(
          variant: CButtonVariant.outline,
          onPressed: null,
          child: Text('Outline'),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Full width',
    child: CButton(expand: true, onPressed: _noop, child: Text('Continue')),
  ),
]);

Widget _textField(BuildContext context) => demos([
  Demo(
    title: 'With label and description',
    child: CTextField(
      label: 'Email',
      placeholder: 'you@example.com',
      description: "We'll never share it.",
      keyboardType: TextInputType.emailAddress,
      leading: DemoIcon.mail.widget,
    ),
  ),
  const Demo(
    title: 'Password',
    child: CTextField(
      label: 'Password',
      placeholder: 'At least 8 characters',
      obscureText: true,
    ),
  ),
  const Demo(
    title: 'Error',
    child: CTextField(
      label: 'Username',
      placeholder: 'yourname',
      error: 'This name is already taken.',
    ),
  ),
  const Demo(
    title: 'Secondary',
    note: 'For fields inside a card or dialog.',
    child: CCard(
      child: CTextField(
        variant: CTextFieldVariant.secondary,
        placeholder: 'Search',
      ),
    ),
  ),
  const Demo(
    title: 'Text area',
    note: 'Grows with the text, from three lines to eight.',
    code: "CTextField(label: 'Feedback', maxLines: 8, maxLength: 500)",
    child: CTextField(
      label: 'Feedback',
      placeholder: 'Tell us more',
      description: 'Markdown works here.',
      maxLines: 8,
      maxLength: 500,
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: CTextField(placeholder: 'Not available', enabled: false),
  ),
]);

Widget _codeField(BuildContext context) => demos([
  const Demo(
    title: 'Six digits',
    note: 'Paste the whole code, or let the system fill it in. Try 123456.',
    code: '''
COtpField(
  label: 'Enter the code',
  groupLength: 3,
  onCompleted: verify,
)''',
    child: _Verify(),
  ),
  const Demo(
    title: 'PIN',
    child: COtpField(label: 'Your PIN', length: 4, obscureText: true),
  ),
  const Demo(
    title: 'Letters and numbers, in a card',
    child: CCard(
      child: COtpField(
        length: 5,
        digitsOnly: false,
        variant: CTextFieldVariant.secondary,
      ),
    ),
  ),
  const Demo(title: 'Disabled', child: COtpField(length: 4, enabled: false)),
]);

/// Accepts one code, and shows an error for any other.
class _Verify extends StatefulWidget {
  const new();

  @override
  State<_Verify> createState() => _VerifyState();
}

class _VerifyState extends State<_Verify> {
  String? _error;

  void _check(String code) {
    if (code != '123456') {
      return setState(() => _error = 'That code is not right. Try again.');
    }
    showCToast(
      context: context,
      toast: const CToast(
        color: CColor.success,
        title: Text('Number confirmed'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => COtpField(
    label: 'Enter the code',
    description: 'We sent it to •• 42.',
    error: _error,
    groupLength: 3,
    onChanged: (code) {
      if (_error != null && code.length < 6) setState(() => _error = null);
    },
    onCompleted: _check,
  );
}

const _questions = [
  CAccordionItem(
    title: Text('When will my order arrive?'),
    child: Text('Within two working days. You get a link to follow it.'),
  ),
  CAccordionItem(
    title: Text('Can I return it?'),
    child: Text(
      'Yes, for free within 30 days. Print the label from your account, '
      'and drop the parcel off at any post office.',
    ),
  ),
  CAccordionItem(
    title: Text('Do you ship abroad?'),
    child: Text('To most countries. The price is shown before you pay.'),
  ),
];

Widget _accordion(BuildContext context) => demos([
  const Demo(
    title: 'Surface',
    code: '''
CAccordion(
  variant: .surface,
  items: const [
    CAccordionItem(title: Text('Can I return it?'), child: Text('Yes.')),
  ],
)''',
    child: CAccordion(
      variant: CAccordionVariant.surface,
      initiallyOpen: {0},
      items: _questions,
    ),
  ),
  const Demo(
    title: 'Plain',
    child: CAccordion(items: _questions),
  ),
  Demo(
    title: 'Several at once, with icons',
    child: CAccordion(
      variant: CAccordionVariant.surface,
      multiple: true,
      items: [
        CAccordionItem(
          leading: DemoIcon.bell.widget,
          title: const Text('Notifications'),
          child: Stateful<bool>(
            initial: true,
            builder: (value, onChanged) => CSwitch(
              value: value,
              onChanged: onChanged,
              label: const Text('Messages'),
            ),
          ),
        ),
        CAccordionItem(
          leading: DemoIcon.shield.widget,
          title: const Text('Privacy'),
          child: Stateful<bool>(
            initial: false,
            builder: (value, onChanged) => CSwitch(
              value: value,
              onChanged: onChanged,
              label: const Text('Share usage data'),
            ),
          ),
        ),
      ],
    ),
  ),
]);

Widget _switch(BuildContext context) => demos([
  Demo(
    title: 'Basic',
    child: DemoRow(
      children: [
        for (final initial in [true, false])
          Stateful<bool>(
            initial: initial,
            builder: (value, onChanged) => CSwitch(
              semanticLabel: 'Example',
              value: value,
              onChanged: onChanged,
            ),
          ),
      ],
    ),
  ),
  Demo(
    title: 'With label',
    note: 'The whole row can be pressed.',
    child: CCard(
      child: Stateful<bool>(
        initial: true,
        builder: (value, onChanged) => CSwitch(
          value: value,
          onChanged: onChanged,
          label: const Text('Notifications'),
          description: const Text('Messages and mentions'),
        ),
      ),
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: DemoRow(
      children: [
        CSwitch(semanticLabel: 'On', value: true, onChanged: null),
        CSwitch(semanticLabel: 'Off', value: false, onChanged: null),
      ],
    ),
  ),
]);

Widget _checkbox(BuildContext context) => demos([
  Demo(
    title: 'With label',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stateful<bool>(
          initial: true,
          builder: (value, onChanged) => CCheckbox(
            value: value,
            onChanged: onChanged,
            label: const Text('Send me product updates'),
          ),
        ),
        Stateful<bool>(
          initial: false,
          builder: (value, onChanged) => CCheckbox(
            value: value,
            onChanged: onChanged,
            label: const Text('Share usage data'),
            description: const Text('Helps us find problems faster'),
          ),
        ),
      ],
    ),
  ),
  Demo(
    title: 'Partly checked',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stateful<bool?>(
        initial: null,
        builder: (value, onChanged) => CCheckbox(
          value: value,
          onChanged: onChanged,
          label: const Text('Select all'),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Error',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: Stateful<bool>(
        initial: false,
        builder: (value, onChanged) => CCheckbox(
          invalid: !value,
          value: value,
          onChanged: onChanged,
          label: const Text('I accept the terms'),
        ),
      ),
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CCheckbox(value: true, onChanged: null, label: Text('Always on')),
    ),
  ),
]);

Widget _radio(BuildContext context) => demos([
  Demo(
    title: 'Group',
    note: 'Arrow keys move between options.',
    code: '''
CRadioGroup<Plan>(
  value: plan,
  onChanged: (plan) => setState(() => this.plan = plan),
  child: const Column(children: [
    CRadio(value: Plan.starter, label: Text('Starter')),
    CRadio(value: Plan.pro, label: Text('Pro')),
  ]),
)''',
    child: Stateful<String>(
      initial: 'pro',
      builder: (value, onChanged) => CRadioGroup<String>(
        value: value,
        onChanged: onChanged,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CRadio(value: 'starter', label: Text('Starter')),
            CRadio(
              value: 'pro',
              label: Text('Pro'),
              description: Text('For people who ship'),
            ),
            CRadio(value: 'team', label: Text('Team'), enabled: false),
          ],
        ),
      ),
    ),
  ),
]);

Widget _slider(BuildContext context) => demos([
  Demo(
    title: 'Continuous',
    child: Stateful<double>(
      initial: .4,
      builder: (value, onChanged) =>
          CSlider(semanticLabel: 'Volume', value: value, onChanged: onChanged),
    ),
  ),
  Demo(
    title: 'Steps',
    child: Stateful<double>(
      initial: 3,
      builder: (value, onChanged) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${value.round()} of 5'),
          CSlider(
            semanticLabel: 'Rating',
            value: value,
            max: 5,
            divisions: 5,
            format: (value) => '${value.round()} of 5',
            onChanged: onChanged,
          ),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: CSlider(semanticLabel: 'Locked', value: .6, onChanged: null),
  ),
]);

Widget _tabs(BuildContext context) {
  const tabs = [
    CTab(value: 0, child: Text('General')),
    CTab(value: 1, child: Text('Notifications')),
    CTab(value: 2, child: Text('Billing')),
  ];
  return demos([
    Demo(
      title: 'Primary',
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: Stateful<int>(
          initial: 0,
          builder: (value, onChanged) =>
              CTabs<int>(value: value, onChanged: onChanged, tabs: tabs),
        ),
      ),
    ),
    Demo(
      title: 'Full width',
      child: Stateful<int>(
        initial: 0,
        builder: (value, onChanged) => CTabs<int>(
          expand: true,
          value: value,
          onChanged: onChanged,
          tabs: const [
            CTab(value: 0, child: Text('Day')),
            CTab(value: 1, child: Text('Week')),
            CTab(value: 2, child: Text('Month')),
          ],
        ),
      ),
    ),
    Demo(
      title: 'Secondary',
      child: Stateful<int>(
        initial: 0,
        builder: (value, onChanged) => CTabs<int>(
          variant: CTabsVariant.secondary,
          value: value,
          onChanged: onChanged,
          tabs: tabs,
        ),
      ),
    ),
  ]);
}

Widget _dialog(BuildContext context) => demos([
  Demo(
    title: 'Confirmation',
    code: '''
final confirmed = await showCDialog<bool>(
  context: context,
  builder: (context) => CDialog(title: ..., actions: [...]),
);''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        variant: CButtonVariant.dangerSoft,
        onPressed: () => showCDialog<void>(
          context: context,
          builder: (context) => CDialog(
            title: const Text('Delete this project?'),
            description: const Text(
              'Its files and history are removed for everyone.',
            ),
            actions: [
              CButton(
                variant: CButtonVariant.tertiary,
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancel'),
              ),
              CButton(
                variant: CButtonVariant.danger,
                onPressed: () => Navigator.pop(context),
                child: const Text('Delete'),
              ),
            ],
          ),
        ),
        child: const Text('Delete project'),
      ),
    ),
  ),
  Demo(
    title: 'With a form',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        variant: CButtonVariant.secondary,
        onPressed: () => showCDialog<void>(
          context: context,
          builder: (context) => CDialog(
            title: const Text('Rename project'),
            actions: [
              CButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Save'),
              ),
            ],
            child: const CTextField(
              autofocus: true,
              variant: CTextFieldVariant.secondary,
              label: 'Name',
              placeholder: 'My project',
            ),
          ),
        ),
        child: const Text('Rename'),
      ),
    ),
  ),
]);

Widget _card(BuildContext context) => demos([
  const Demo(
    title: 'Variants',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        CCard(child: Text('Primary, raised above the page')),
        CCard(
          variant: CCardVariant.secondary,
          child: Text('Secondary, for nested content'),
        ),
        CCard(
          variant: CCardVariant.tertiary,
          child: Text('Tertiary, quieter still'),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Pressable',
    child: CCard(onPressed: _noop, child: Text('Press me')),
  ),
]);

Widget _alert(BuildContext context) => demos([
  Demo(
    title: 'Colors',
    child: Column(
      spacing: 12,
      children: [
        for (final (color, title) in [
          (CColor.neutral, 'New version available'),
          (CColor.accent, 'Maintenance tonight at 22:00'),
          (CColor.success, 'Payment received'),
          (CColor.warning, 'Storage almost full'),
          (CColor.danger, "Couldn't save your changes"),
        ])
          CAlert(
            color: color,
            title: Text(title),
            description: const Text('A short line with what to do next.'),
          ),
      ],
    ),
  ),
  const Demo(
    title: 'With an action',
    child: CAlert(
      color: CColor.danger,
      title: Text("You're offline"),
      description: Text('Check your connection.'),
      action: CButton(
        size: CSize.sm,
        variant: CButtonVariant.danger,
        onPressed: _noop,
        child: Text('Retry'),
      ),
    ),
  ),
]);

Widget _chip(BuildContext context) => demos([
  for (final variant in CChipVariant.values)
    Demo(
      title: titleOf(variant),
      child: DemoRow(
        children: [
          for (final color in CColor.values)
            CChip(variant: variant, color: color, child: Text(titleOf(color))),
        ],
      ),
    ),
  Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        for (final size in CSize.values)
          CChip(size: size, color: CColor.accent, child: Text(titleOf(size))),
      ],
    ),
  ),
]);

Widget _avatar(BuildContext context) => demos([
  const Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        CAvatar(name: 'Lina Haddad', size: CSize.sm),
        CAvatar(name: 'Lina Haddad'),
        CAvatar(name: 'Lina Haddad', size: CSize.lg),
      ],
    ),
  ),
  Demo(
    title: 'Colors',
    child: DemoRow(
      children: [
        for (final color in CColor.values)
          CAvatar(name: titleOf(color), color: color),
      ],
    ),
  ),
]);

Widget _loading(BuildContext context) => demos([
  const Demo(
    title: 'Spinner',
    child: DemoRow(
      children: [
        CSpinner(size: CSize.sm),
        CSpinner(),
        CSpinner(size: CSize.lg),
      ],
    ),
  ),
  Demo(
    title: 'Skeleton',
    child: Stateful<bool>(
      initial: true,
      builder: (loading, setLoading) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          CCard(
            child: Row(
              spacing: 12,
              children: [
                CSkeleton(
                  loading: loading,
                  radius: 24,
                  child: const CAvatar(name: 'Lina Haddad'),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 6,
                    children: [
                      CSkeleton(
                        loading: loading,
                        child: const Text('Lina Haddad'),
                      ),
                      CSkeleton(
                        loading: loading,
                        child: const Text('Designer in Beirut'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          CSwitch(
            value: loading,
            onChanged: setLoading,
            label: const Text('Loading'),
          ),
        ],
      ),
    ),
  ),
]);
