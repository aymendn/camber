import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/pages/ai.dart';
import 'package:camber_gallery/pages/ai_agent.dart';
import 'package:camber_gallery/pages/ai_chat.dart';
import 'package:camber_gallery/pages/ai_composer.dart';
import 'package:camber_gallery/pages/ai_content.dart';
import 'package:camber_gallery/pages/basics.dart';
import 'package:camber_gallery/pages/charts.dart';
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
import 'package:camber_gallery/playgrounds/display.dart';
import 'package:camber_gallery/playgrounds/feedback.dart';
import 'package:camber_gallery/playgrounds/inputs.dart';
import 'package:camber_gallery/playgrounds/navigation.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:flutter/widgets.dart';

const List<GalleryPage> componentPages = [
  ...collectionPages,
  GalleryPage(
    id: 'button',
    title: 'Button',
    summary: 'Starts an action.',
    playground: buttonPlayground,
    builder: _button,
  ),
  GalleryPage(
    id: 'text-field',
    title: 'Text field',
    summary: 'Lets people type.',
    keywords: 'input password textarea search',
    playground: textFieldPlayground,
    builder: _textField,
  ),
  GalleryPage(
    id: 'input-formatting',
    title: 'Input formatting',
    summary: 'Formats phone numbers, cards and money while people type.',
    keywords: 'mask formatter currency money price phone credit card expiry',
    playground: inputFormattingPlayground,
    builder: _inputFormatting,
  ),
  numberFieldPage,
  GalleryPage(
    id: 'code-field',
    title: 'Code field',
    summary: 'Takes a short code, such as one sent by text message.',
    keywords: 'otp pin verification',
    playground: codeFieldPlayground,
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
    keywords: 'toggle',
    playground: switchPlayground,
    builder: _switch,
  ),
  GalleryPage(
    id: 'checkbox',
    title: 'Checkbox',
    summary: 'Selects any number of options.',
    keywords: 'group',
    playground: checkboxPlayground,
    builder: _checkbox,
  ),
  GalleryPage(
    id: 'radio',
    title: 'Radio',
    summary: 'Picks one of several options.',
    playground: radioPlayground,
    builder: _radio,
  ),
  GalleryPage(
    id: 'slider',
    title: 'Slider',
    summary: 'Picks a value from a range.',
    keywords: 'range',
    playground: sliderPlayground,
    builder: _slider,
  ),
  toggleGroupPage,
  chipGroupPage,
  formPage,
  GalleryPage(
    id: 'tabs',
    title: 'Tabs',
    summary: 'Switches between views.',
    keywords: 'segmented control',
    playground: tabsPlayground,
    builder: _tabs,
  ),
  tabViewPage,
  GalleryPage(
    id: 'dialog',
    title: 'Dialog',
    summary: 'Asks for attention, on top of the page.',
    keywords: 'modal confirm',
    playground: dialogPlayground,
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
  aiPage,
  ...aiChatPages,
  ...aiComposerPages,
  ...aiContentPages,
  ...aiAgentPages,
  chartsPage,
  treePage,
  carouselPage,
  emptyPage,
  asyncViewPage,
  GalleryPage(
    id: 'accordion',
    title: 'Accordion',
    summary: 'Titles that unfold their content.',
    keywords: 'collapse disclosure',
    playground: accordionPlayground,
    builder: _accordion,
  ),
  GalleryPage(
    id: 'card',
    title: 'Card',
    summary: 'Groups related content.',
    playground: cardPlayground,
    builder: _card,
  ),
  GalleryPage(
    id: 'alert',
    title: 'Alert',
    summary: 'A message that stays on the page.',
    playground: alertPlayground,
    builder: _alert,
  ),
  GalleryPage(
    id: 'chip',
    title: 'Chip',
    summary: 'Labels a status, category or count.',
    keywords: 'tag',
    playground: chipPlayground,
    builder: _chip,
  ),
  separatorPage,
  badgePage,
  iconBadgePage,
  GalleryPage(
    id: 'avatar',
    title: 'Avatar',
    summary: 'A person or thing, as a picture or initials.',
    keywords: 'picture initials',
    playground: avatarPlayground,
    builder: _avatar,
  ),
  imagePage,
  progressPage,
  GalleryPage(
    id: 'loading',
    title: 'Loading',
    summary: 'Spinner, skeleton and overlay.',
    keywords: 'spinner skeleton overlay shimmer busy',
    playground: loadingPlayground,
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
    code: "const CTextField.password(label: 'Password')",
    child: CTextField.password(placeholder: 'At least 8 characters'),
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

Widget _inputFormatting(BuildContext context) => demos([
  const Demo(
    title: 'Payment card',
    note: 'Groups the digits, also when you paste them or edit in the middle.',
    code: '''
CTextField(
  label: 'Card number',
  inputFormatters: const [CMaskFormatter.card()],
)
CTextField(
  label: 'Expires',
  inputFormatters: const [CMaskFormatter.expiry()],
)''',
    child: Row(
      spacing: 12,
      children: [
        Expanded(
          flex: 2,
          child: CTextField(
            label: 'Card number',
            placeholder: '1234 5678 9012 3456',
            textDirection: .ltr,
            inputFormatters: [CMaskFormatter.card()],
          ),
        ),
        Expanded(
          child: CTextField(
            label: 'Expires',
            placeholder: 'MM/YY',
            textDirection: .ltr,
            inputFormatters: [CMaskFormatter.expiry()],
          ),
        ),
      ],
    ),
  ),
  const Demo(
    title: 'Money',
    note: 'The value you get is a number.',
    code: r'''
const money = CCurrencyFormatter();

CTextField(
  label: 'Price',
  prefixText: r'$',
  inputFormatters: const [money],
  onChanged: (text) => setState(() => price = money.parse(text)),
);''',
    child: _Price(),
  ),
  const Demo(
    title: 'Your own pattern',
    note: '# is a digit, A a letter and * either one.',
    code: '''
CTextField(
  label: 'Booking reference',
  inputFormatters: const [CMaskFormatter('AAA-####')],
)''',
    child: CTextField(
      label: 'Booking reference',
      placeholder: 'ABC-1234',
      textCapitalization: .characters,
      inputFormatters: [CMaskFormatter('AAA-####')],
    ),
  ),
]);

class _Price extends StatefulWidget {
  const new();

  @override
  State<_Price> createState() => _PriceState();
}

class _PriceState extends State<_Price> {
  static const _money = CCurrencyFormatter();

  double? _price = 1250;

  @override
  Widget build(BuildContext context) => CTextField(
    label: 'Price',
    prefixText: r'$',
    placeholder: '0.00',
    initialValue: _money.format(1250),
    description: 'Value: $_price',
    inputFormatters: const [_money],
    onChanged: (text) => setState(() => _price = _money.parse(text)),
  );
}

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
        builder: (value, onChanged) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CCheckbox(value: value, onChanged: onChanged, label: 'Select all'),
            CButton('Reset', variant: .ghost, onPressed: () => onChanged(null)),
          ],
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
  Demo(
    title: 'Group',
    note: 'Any number of options, with one label and one error.',
    code: '''
CCheckboxGroup(
  label: 'Notify me about',
  value: topics,
  onChanged: (value) => setState(() => topics = value),
  options: const [
    COption('Comments', value: Topic.comments),
    COption('Mentions', value: Topic.mentions),
  ],
)''',
    child: Stateful<Set<String>>(
      initial: const {'comments'},
      builder: (value, onChanged) => CCheckboxGroup<String>(
        label: 'Notify me about',
        value: value,
        onChanged: onChanged,
        error: value.isEmpty ? 'Pick at least one' : null,
        options: const [
          COption('Comments', value: 'comments'),
          COption(
            'Mentions',
            value: 'mentions',
            description: 'When someone writes your name',
          ),
          COption('Releases', value: 'releases'),
        ],
      ),
    ),
  ),
  Demo(
    title: 'Custom label',
    code: '''
CCheckbox.custom(
  value: checked,
  onChanged: setChecked,
  color: .success,
  child: const Text('Publish now'),
)''',
    child: Stateful<bool>(
      initial: true,
      builder: (value, change) => CCheckbox.custom(
        value: value,
        onChanged: change,
        color: .success,
        child: Text(
          'Publish now',
          style: CTheme.of(context).text.base.semibold,
        ),
      ),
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
  Demo(
    title: 'Custom options',
    code: '''
CRadioGroup<int>.custom(
  value: days,
  onChanged: setDays,
  color: .success,
  child: const Column(children: [
    CRadio<int>.custom(value: 1, child: Text('Tomorrow')),
    CRadio<int>.custom(value: 3, child: Text('In three days')),
  ]),
)''',
    child: Stateful<int>(
      initial: 1,
      builder: (value, change) => CRadioGroup<int>.custom(
        value: value,
        onChanged: change,
        color: .success,
        child: const Column(
          children: [
            CRadio<int>.custom(value: 1, child: Text('Tomorrow')),
            CRadio<int>.custom(value: 3, child: Text('In three days')),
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
  Demo(
    title: 'Range with marks',
    code: '''
CSlider.range(
  value: hours,
  max: 24,
  divisions: 8,
  ticks: true,
  onChanged: (value) => setState(() => hours = value),
)''',
    child: Stateful<(double, double)>(
      initial: (9, 18),
      builder: (value, onChanged) => CSlider.range(
        label: 'Open',
        value: value,
        max: 24,
        divisions: 8,
        ticks: true,
        format: (value) => '${value.round()}:00',
        onChanged: onChanged,
      ),
    ),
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
    Demo(
      title: 'Colors and sizes',
      child: Stateful<int>(
        initial: 0,
        builder: (value, onChanged) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final size in CSize.values)
              CTabs<int>(
                value: value,
                onChanged: onChanged,
                size: size,
                color: .accent,
                tabs: const [
                  CTab('Open', value: 0, badge: 12),
                  CTab('Closed', value: 1),
                ],
              ),
          ],
        ),
      ),
    ),
    Demo(
      title: 'Custom tabs',
      code: '''
const CTab.custom(
  value: 0,
  label: 'Mail',
  child: Icon(mailIcon),
)''',
      child: Stateful<int>(
        initial: 0,
        builder: (value, change) => CTabs<int>(
          value: value,
          onChanged: change,
          tabs: [
            CTab.custom(value: 0, label: 'Mail', child: DemoIcon.mail.widget),
            CTab.custom(value: 1, label: 'Saved', child: DemoIcon.heart.widget),
          ],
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
    note: 'Pick a shape, or set it in the theme with CSpinnerStyle.',
    code: '''
CSpinner(variant: .ring, size: .lg, color: .accent)
CSpinner(variant: .dots, label: 'Loading orders')''',
    child: _Spinners(),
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
    note:
        'Blocks taps and focus while work finishes. Press Save, then turn '
        'Saving off.',
    code: '''
CLoadingOverlay(
  loading: saving,
  label: 'Saving changes…',
  radius: .lg,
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
            radius: .lg,
            child: CCard(
              title: 'Workspace',
              description: 'Update the name and billing email.',
              actions: [
                // Not a future: the overlay shows the progress already.
                CButton('Save', onPressed: () => setSaving(true)),
              ],
            ),
          ),
          CSwitch(value: saving, onChanged: setSaving, label: 'Saving'),
        ],
      ),
    ),
  ),
  const Demo(
    title: 'Skeleton shapes',
    note: 'Ready-made placeholders, and three ways to move.',
    code: '''
CSkeletonGroup(
  style: const .new(effect: .pulse),
  child: const Column(
    children: [
      CSkeleton.listTile(action: true),
      CSkeleton.text(lines: 3),
      CSkeleton.card(),
    ],
  ),
)''',
    child: _SkeletonShapes(),
  ),
  const Demo(
    title: 'An overlay with a way out',
    note: 'Your own indicator can have buttons. Fast work never shows it.',
    code: '''
CLoadingOverlay(
  loading: uploading,
  delay: const Duration(milliseconds: 200),
  radius: .lg,
  indicator: CButton('Cancel', onPressed: cancel),
  child: card,
)''',
    child: _Upload(),
  ),
]);

class _Spinners extends StatefulWidget {
  const new();

  @override
  State<_Spinners> createState() => _SpinnersState();
}

class _SpinnersState extends State<_Spinners> {
  CSize _size = CSize.lg;
  CColor _color = CColor.accent;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      Wrap(
        spacing: 24,
        runSpacing: 16,
        children: [
          for (final variant in CSpinnerVariant.values)
            Column(
              spacing: 8,
              children: [
                SizedBox.square(
                  dimension: 40,
                  child: Center(
                    child: CSpinner(
                      variant: variant,
                      size: _size,
                      color: _color,
                    ),
                  ),
                ),
                Text(titleOf(variant), style: CTheme.of(context).text.xs),
              ],
            ),
        ],
      ),
      DemoRow(
        children: [
          CTabs<CSize>(
            value: _size,
            onChanged: (value) => setState(() => _size = value),
            tabs: [
              for (final size in CSize.values) CTab(titleOf(size), value: size),
            ],
          ),
          CTabs<CColor>(
            value: _color,
            onChanged: (value) => setState(() => _color = value),
            tabs: const [
              CTab('Accent', value: CColor.accent),
              CTab('Text', value: CColor.foreground),
              CTab('Success', value: CColor.success),
            ],
          ),
        ],
      ),
      const CSpinner(variant: .dots, label: 'Loading orders'),
    ],
  );
}

class _SkeletonShapes extends StatefulWidget {
  const new();

  @override
  State<_SkeletonShapes> createState() => _SkeletonShapesState();
}

class _SkeletonShapesState extends State<_SkeletonShapes> {
  CSkeletonEffect _effect = CSkeletonEffect.shimmer;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 16,
    children: [
      CTabs<CSkeletonEffect>(
        value: _effect,
        onChanged: (value) => setState(() => _effect = value),
        tabs: [
          for (final effect in CSkeletonEffect.values)
            CTab(titleOf(effect), value: effect),
        ],
      ),
      CSkeletonGroup(
        style: CSkeletonStyle(effect: _effect),
        child: const Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            SizedBox(
              width: 260,
              child: Column(
                spacing: 16,
                children: [
                  CSkeleton.listTile(action: true),
                  CSkeleton.listTile(),
                  CSkeleton.text(),
                ],
              ),
            ),
            SizedBox(width: 260, child: CSkeleton.card()),
          ],
        ),
      ),
    ],
  );
}

class _Upload extends StatefulWidget {
  const new();

  @override
  State<_Upload> createState() => _UploadState();
}

class _UploadState extends State<_Upload> {
  Timer? _timer;

  void _set({required bool uploading}) => setState(() {
    _timer?.cancel();
    _timer = uploading
        ? Timer(const Duration(seconds: 4), () => _set(uploading: false))
        : null;
  });

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CLoadingOverlay(
    loading: _timer != null,
    delay: const Duration(milliseconds: 200),
    radius: .lg,
    indicator: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        const CSpinner(variant: .bars, color: .accent),
        CButton(
          'Cancel',
          size: .sm,
          variant: .soft,
          onPressed: () => _set(uploading: false),
        ),
      ],
    ),
    child: CCard(
      title: 'Holiday photos',
      description: '48 photos, 212 MB',
      actions: [CButton('Upload', onPressed: () => _set(uploading: true))],
    ),
  );
}
