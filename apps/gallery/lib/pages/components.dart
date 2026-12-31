import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/pages/basics.dart';
import 'package:camber_gallery/pages/collections.dart';
import 'package:camber_gallery/pages/data.dart';
import 'package:camber_gallery/pages/dates.dart';
import 'package:camber_gallery/pages/flows.dart';
import 'package:camber_gallery/pages/forms.dart';
import 'package:camber_gallery/pages/gestures.dart';
import 'package:camber_gallery/pages/motion.dart';
import 'package:camber_gallery/pages/navigation.dart';
import 'package:camber_gallery/pages/popups.dart';
import 'package:camber_gallery/pages/sheet.dart';
import 'package:camber_gallery/pages/structure.dart';
import 'package:camber_gallery/pages/toast.dart';
import 'package:camber_gallery/pages/transitions.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> componentPages = [
  ...collectionPages,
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
  autocompletePage,
  dateFieldPage,
  timeFieldPage,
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
  toggleGroupPage,
  chipGroupPage,
  formPage,
  GalleryPage(
    id: 'tabs',
    title: 'Tabs',
    summary: 'Switches between views.',
    builder: _tabs,
  ),
  tabViewPage,
  GalleryPage(
    id: 'dialog',
    title: 'Dialog',
    summary: 'Asks for attention, on top of the page.',
    builder: _dialog,
  ),
  sheetPage,
  drawerPage,
  menuPage,
  popoverPage,
  tooltipPage,
  toastPage,
  appBarPage,
  navigationBarPage,
  sidebarPage,
  breadcrumbPage,
  paginationPage,
  stepperPage,
  stepFlowPage,
  scaffoldPage,
  transitionsPage,
  motionPage,
  refreshPage,
  swipeActionsPage,
  listPage,
  tablePage,
  treePage,
  carouselPage,
  emptyPage,
  asyncViewPage,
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
  iconBadgePage,
  GalleryPage(
    id: 'avatar',
    title: 'Avatar',
    summary: 'A person or thing, as a picture or initials.',
    builder: _avatar,
  ),
  imagePage,
  progressPage,
  GalleryPage(
    id: 'loading',
    title: 'Loading',
    summary: 'Spinner, skeleton and overlay.',
    builder: _loading,
  ),
];

void _noop() {}

Widget _button(BuildContext context) => demos([
  Demo(
    title: 'Variants',
    code: '''
CButton('Save', onPressed: save)
CButton('Cancel', onPressed: cancel, variant: .soft)
CButton('Delete', onPressed: delete, color: .danger)''',
    child: DemoRow(
      children: [
        for (final variant in CVariant.values)
          CButton(titleOf(variant), variant: variant, onPressed: _noop),
      ],
    ),
  ),
  Demo(
    title: 'Colors',
    note: 'Every color works in every variant. Hover and text follow.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        for (final variant in CVariant.values)
          DemoRow(
            children: [
              for (final (name, color) in const [
                ('Danger', CColor.danger),
                ('Success', CColor.success),
                ('Violet', CColor.violet),
                ('Yellow', CColor.yellow),
              ])
                CButton(name, variant: variant, color: color, onPressed: _noop),
            ],
          ),
      ],
    ),
  ),
  Demo(
    title: 'Async',
    note: 'Return a future. The button shows progress and ignores more taps.',
    code: "CButton('Pay', onPressed: () => api.pay(order))",
    child: DemoRow(
      children: [
        CButton(
          'Pay',
          onPressed: () => Future<void>.delayed(const Duration(seconds: 2)),
        ),
      ],
    ),
  ),
  Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        for (final size in CSize.values)
          CButton(titleOf(size), size: size, onPressed: _noop),
      ],
    ),
  ),
  Demo(
    title: 'With icons',
    child: DemoRow(
      children: [
        CButton('New project', onPressed: _noop, leading: DemoIcon.plus.widget),
        CButton(
          'Continue',
          onPressed: _noop,
          trailing: DemoIcon.arrow.widget,
          variant: .soft,
        ),
        CButton(
          'Delete',
          onPressed: _noop,
          leading: DemoIcon.trash.widget,
          variant: .soft,
          color: .danger,
        ),
      ],
    ),
  ),
  Demo(
    title: 'Icon only',
    child: DemoRow(
      children: [
        for (final (icon, variant) in [
          (DemoIcon.plus, CVariant.filled),
          (DemoIcon.heart, CVariant.soft),
          (DemoIcon.search, CVariant.outline),
          (DemoIcon.trash, CVariant.ghost),
        ])
          CButton.icon(
            icon.widget,
            variant: variant,
            onPressed: _noop,
            label: titleOf(icon),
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
            'Save changes',
            loading: loading,
            onPressed: () async {
              setLoading(true);
              await Future<void>.delayed(const Duration(seconds: 2));
              if (context.mounted) setLoading(false);
            },
          ),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: DemoRow(
      children: [
        CButton('Filled', onPressed: null),
        CButton('Outline', onPressed: null, variant: .outline),
      ],
    ),
  ),
  const Demo(
    title: 'Full width',
    child: CButton('Continue', expand: true, onPressed: _noop),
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
    title: 'Inset',
    note: 'For fields inside a card or dialog.',
    child: CCard(
      child: CTextField(variant: .inset, placeholder: 'Search'),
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
COtpField(label: 'Enter the code', groupLength: 3, onCompleted: verify)''',
    child: _Verify(),
  ),
  const Demo(
    title: 'PIN',
    child: COtpField(label: 'Your PIN', length: 4, obscureText: true),
  ),
  const Demo(
    title: 'Letters and numbers, in a card',
    child: CCard(
      child: COtpField(length: 5, digitsOnly: false, variant: .inset),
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
    CToast.show(context, 'Number confirmed', color: .success);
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
    'When will my order arrive?',
    child: Text('Within two working days. You get a link to follow it.'),
  ),
  CAccordionItem(
    'Can I return it?',
    child: Text(
      'Yes, for free within 30 days. Print the label from your account, '
      'and drop the parcel off at any post office.',
    ),
  ),
  CAccordionItem(
    'Do you ship abroad?',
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
    CAccordionItem('Can I return it?', child: Text('Yes.')),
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
          'Notifications',
          leading: DemoIcon.bell.widget,
          child: Stateful<bool>(
            initial: true,
            builder: (value, onChanged) =>
                CSwitch(value: value, onChanged: onChanged, label: 'Messages'),
          ),
        ),
        CAccordionItem(
          'Privacy',
          leading: DemoIcon.shield.widget,
          child: Stateful<bool>(
            initial: false,
            builder: (value, onChanged) => CSwitch(
              value: value,
              onChanged: onChanged,
              label: 'Share usage data',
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
          label: 'Notifications',
          description: 'Messages and mentions',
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
            label: 'Send me product updates',
          ),
        ),
        Stateful<bool>(
          initial: false,
          builder: (value, onChanged) => CCheckbox(
            value: value,
            onChanged: onChanged,
            label: 'Share usage data',
            description: 'Helps us find problems faster',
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
        builder: (value, onChanged) =>
            CCheckbox(value: value, onChanged: onChanged, label: 'Select all'),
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
          error: value ? null : 'Needed to go on',
          value: value,
          onChanged: onChanged,
          label: 'I accept the terms',
        ),
      ),
    ),
  ),
  const Demo(
    title: 'Disabled',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CCheckbox(value: true, onChanged: null, label: 'Always on'),
    ),
  ),
]);

Widget _radio(BuildContext context) => demos([
  Demo(
    title: 'Group',
    note: 'Arrow keys move between options.',
    code: '''
CRadioGroup(
  value: plan,
  onChanged: (value) => setState(() => plan = value),
  options: const [
    COption('Starter', value: Plan.starter),
    COption('Pro', value: Plan.pro),
  ],
)''',
    child: Stateful<String>(
      initial: 'pro',
      builder: (value, onChanged) => CRadioGroup<String>(
        value: value,
        onChanged: onChanged,
        options: const [
          COption('Starter', value: 'starter'),
          COption('Pro', value: 'pro', description: 'For people who ship'),
          COption('Team', value: 'team', enabled: false),
        ],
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
    CTab('General', value: 0),
    CTab('Notifications', value: 1),
    CTab('Billing', value: 2),
  ];
  return demos([
    Demo(
      title: 'Segmented',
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
            CTab('Day', value: 0),
            CTab('Week', value: 1),
            CTab('Month', value: 2),
          ],
        ),
      ),
    ),
    Demo(
      title: 'Underline',
      child: Stateful<int>(
        initial: 0,
        builder: (value, onChanged) => CTabs<int>(
          variant: .underline,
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
final delete = await CDialog.confirm(
  context,
  title: 'Delete this project?',
  confirm: 'Delete',
  color: .danger,
);''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        'Delete project',
        onPressed: () => CDialog.show<void>(
          context,
          builder: (context) => CDialog(
            title: 'Delete this project?',
            description: 'Its files and history are removed for everyone.',
            actions: [
              CButton(
                'Cancel',
                onPressed: () => Navigator.pop(context),
                variant: .soft,
              ),
              CButton(
                'Delete',
                onPressed: () => Navigator.pop(context),
                color: .danger,
              ),
            ],
          ),
        ),
        variant: .soft,
        color: .danger,
      ),
    ),
  ),
  Demo(
    title: 'Async confirmation',
    note: 'Locks dismissal and spins the button while work finishes.',
    code: '''
await CDialog.confirm(
  context,
  title: 'Delete this project?',
  confirm: 'Delete',
  color: .danger,
  onConfirm: deleteProject,
);''',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        'Delete with delay',
        variant: .soft,
        color: .danger,
        onPressed: () => CDialog.confirm(
          context,
          leading: CIconBadge(DemoIcon.trash.widget, color: .danger, size: .lg),
          centered: true,
          title: 'Delete this project?',
          description: 'Its files and history are removed for everyone.',
          confirm: 'Delete',
          color: .danger,
          onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
        ),
      ),
    ),
  ),
  Demo(
    title: 'Status',
    code: '''
await CDialog.status(
  context,
  title: 'Payment sent',
  description: 'A receipt is on its way.',
  color: .success,
);''',
    child: DemoRow(
      children: [
        CButton(
          'Success',
          variant: .soft,
          color: .success,
          onPressed: () => CDialog.status(
            context,
            title: 'Payment sent',
            description: 'A receipt is on its way to your inbox.',
            color: .success,
            confirm: 'Done',
          ),
        ),
        CButton(
          'Error',
          variant: .soft,
          color: .danger,
          onPressed: () => CDialog.status(
            context,
            title: 'Transfer failed',
            description: 'Check your card details and try again.',
            color: .danger,
          ),
        ),
      ],
    ),
  ),
  Demo(
    title: 'With a form',
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        'Rename',
        onPressed: () => CDialog.show<void>(
          context,
          builder: (context) => CDialog(
            title: 'Rename project',
            actions: [CButton('Save', onPressed: () => Navigator.pop(context))],
            child: const CTextField(
              autofocus: true,
              variant: .inset,
              label: 'Name',
              placeholder: 'My project',
            ),
          ),
        ),
        variant: .soft,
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
        CCard(child: Text('Elevated, raised above the page')),
        CCard(variant: .filled, child: Text('Filled, for nested content')),
        CCard(variant: .outlined, child: Text('Outlined, quieter still')),
      ],
    ),
  ),
  const Demo(
    title: 'Pressable',
    child: CCard(onPressed: _noop, child: Text('Press me')),
  ),
]);

Widget _alert(BuildContext context) => demos([
  const Demo(
    title: 'Variants',
    note: 'Use soft or outline when an alert sits inside a card.',
    code: '''
const CAlert('Storage almost full', color: .warning)
const CAlert('Storage almost full', variant: .soft, color: .warning)
const CAlert('Storage almost full', variant: .outline, color: .warning)''',
    child: CCard(
      child: Column(
        spacing: 12,
        children: [
          CAlert(
            'Surface',
            color: CColor.warning,
            description: 'Raised on the page background.',
          ),
          CAlert(
            'Soft',
            variant: .soft,
            color: CColor.warning,
            description: 'Tinted fill that stands out on cards.',
          ),
          CAlert(
            'Outline',
            variant: .outline,
            color: CColor.danger,
            description: 'A hairline border without fill.',
          ),
        ],
      ),
    ),
  ),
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
            title,
            color: color,
            description: 'A short line with what to do next.',
          ),
      ],
    ),
  ),
  const Demo(
    title: 'With an action',
    child: CAlert(
      "You're offline",
      color: CColor.danger,
      description: 'Check your connection.',
      trailing: CButton(
        'Retry',
        size: CSize.sm,
        onPressed: _noop,
        color: .danger,
      ),
    ),
  ),
]);

Widget _chip(BuildContext context) => demos([
  for (final variant in CVariant.values)
    Demo(
      title: titleOf(variant),
      child: DemoRow(
        children: [
          for (final MapEntry(:key, :value) in meanings.entries)
            CChip(key, variant: variant, color: value),
        ],
      ),
    ),
  Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        for (final size in CSize.values)
          CChip(titleOf(size), size: size, color: CColor.accent),
      ],
    ),
  ),
]);

Widget _avatar(BuildContext context) => demos([
  const Demo(
    title: 'Sizes',
    child: DemoRow(
      children: [
        CAvatar('Lina Haddad', size: CSize.sm),
        CAvatar('Lina Haddad'),
        CAvatar('Lina Haddad', size: CSize.lg),
      ],
    ),
  ),
  Demo(
    title: 'Colors',
    child: DemoRow(
      children: [
        for (final MapEntry(:key, :value) in meanings.entries)
          CAvatar(key, color: value),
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
    note: 'A group keeps every placeholder in phase and toggles them together.',
    code: '''
CSkeletonGroup(
  loading: fetching,
  child: Row(
    spacing: 12,
    children: [
      const CSkeleton(radius: .full, child: CAvatar('Lina Haddad')),
      CSkeleton(child: Text(user.name)),
    ],
  ),
)''',
    child: Stateful<bool>(
      initial: true,
      builder: (loading, setLoading) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          CSkeletonGroup(
            loading: loading,
            child: const CCard(
              child: Row(
                spacing: 12,
                children: [
                  CSkeleton(radius: .full, child: CAvatar('Lina Haddad')),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 6,
                      children: [
                        CSkeleton(child: Text('Lina Haddad')),
                        CSkeleton(child: Text('Designer in Beirut')),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          CSwitch(value: loading, onChanged: setLoading, label: 'Loading'),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Overlay',
    note: 'Blocks taps and focus while work finishes.',
    code: '''
CLoadingOverlay(
  loading: saving,
  label: 'Saving changes…',
  child: card,
)''',
    child: Stateful<bool>(
      initial: false,
      builder: (saving, setSaving) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          CLoadingOverlay(
            loading: saving,
            label: 'Saving changes…',
            child: CCard(
              title: 'Workspace',
              description: 'Update the name and billing email.',
              actions: [
                CButton(
                  'Save',
                  onPressed: () async {
                    setSaving(true);
                    await Future<void>.delayed(const Duration(seconds: 2));
                    if (context.mounted) setSaving(false);
                  },
                ),
              ],
            ),
          ),
          CSwitch(value: saving, onChanged: setSaving, label: 'Overlay active'),
        ],
      ),
    ),
  ),
]);
