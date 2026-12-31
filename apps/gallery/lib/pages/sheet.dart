import 'dart:async';
import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:camber_gallery/playgrounds/overlays.dart';
import 'package:flutter/widgets.dart';

const sheetPage = GalleryPage(
  id: 'sheet',
  title: 'Bottom sheet',
  summary: 'Brings content up from the bottom, within reach of the thumb.',
  keywords: 'bottom modal detents',
  playground: sheetPlayground,
  builder: _sheet,
);

Widget _sheet(BuildContext context) => const Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    _SheetDemo(
      title: 'Message',
      note: 'As high as its content. Drag or flick it away.',
      code: '''
final updated = await CSheet.show<bool>(
  context,
  builder: (context) => CSheet(
    centered: true,
    leading: const UpdateIcon(),
    title: 'Keep yourself safe',
    description: 'Update to the latest version...',
    actions: [
      CButton('Update now', onPressed: () => Navigator.pop(context, true)),
    ],
  ),
);''',
      open: _message,
    ),
    _SheetDemo(
      title: 'List with detents',
      note:
          'Rests at half and at full height. One drag grows the sheet, then '
          'scrolls the list. The button stays in place.',
      code: '''
CSheet.show<void>(
  context,
  detents: const [.fraction(.5), .fraction(1)],
  builder: (context) => CSheet(
    title: 'Choose a ride',
    childScrolls: true,
    child: ListView(children: rides),
  ),
);''',
      open: _rides,
    ),
    _SheetDemo(
      title: 'Actions',
      note: 'Floating above the page, for a short list of choices.',
      code: '''
CSheet.show<void>(
  context,
  variant: .floating,
  builder: (context) => const CSheet(child: FileActions()),
);''',
      open: _actions,
    ),
    _SheetDemo(
      title: 'Form',
      note: 'Rises together with the keyboard, and stays right above it.',
      open: _form,
    ),
    _SheetDemo(
      title: 'Steps',
      note: 'Springs to a new height whenever its content changes.',
      open: _steps,
    ),
    _SheetDemo(
      title: 'Stacked',
      note: 'Sheets open on top of each other. Close them one by one, or all.',
      open: _stacked,
    ),
    _SheetDemo(
      title: 'Beside the page',
      note:
          'No barrier, so the page stays usable. Peeks with its title and '
          'button, and opens to show the rest.',
      code: '''
CSheet.show<void>(
  context,
  barrier: .none,
  detents: const [.peek, .fit],
  builder: (context) => const Player(),
);''',
      open: _player,
    ),
    _SheetDemo(
      title: 'Blurred page',
      note: 'For a moment that needs full attention.',
      open: _blurred,
    ),
    _SheetDemo(
      title: 'A choice to make',
      note:
          "Can't be dismissed, only answered. Long content scrolls between the "
          'title and the buttons.',
      open: _terms,
    ),
    _SheetDemo(
      title: 'Moving along',
      note: 'Anything inside can follow the sheet, live.',
      code: '''
final sheet = CSheetController.of(context);

ListenableBuilder(
  listenable: sheet,
  builder: (context, child) =>
      Transform.scale(scale: sheet.progress, child: child),
  child: const Badge(),
);''',
      open: _live,
    ),
    _SheetDemo(
      title: 'Confirm',
      note: 'Runs async work before closing and locks dismissal until it ends.',
      code: '''
await CSheet.confirm(
  context,
  title: 'Delete this item?',
  confirm: 'Delete',
  color: .danger,
  onConfirm: deleteItem,
);''',
      open: _confirm,
    ),
    _SheetDemo(
      title: 'Status',
      note: 'A centered status sheet with a tinted icon badge.',
      code: '''
await CSheet.status(
  context,
  title: 'Booking confirmed',
  description: 'We sent a confirmation to your email.',
  color: .success,
);''',
      open: _status,
    ),
  ],
);

class _SheetDemo extends StatelessWidget {
  const new({
    required this.title,
    required this.note,
    required this.open,
    this.code,
  });

  final String title;
  final String note;
  final String? code;
  final void Function(BuildContext context) open;

  @override
  Widget build(BuildContext context) => Demo(
    title: title,
    note: note,
    code: code,
    child: Align(
      alignment: AlignmentDirectional.centerStart,
      child: CButton(
        'Open sheet',
        semanticLabel: 'Open $title',
        onPressed: () => open(context),
        variant: .soft,
      ),
    ),
  );
}

/// An icon on a soft circle.
class _Badge extends StatelessWidget {
  const new(this.icon, {this.color = CColor.accent, this.size = 80});

  final DemoIcon icon;
  final CColor color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final tone = CTheme.of(context).colors.tone(color);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: ShapeDecoration(color: tone.soft, shape: CShape(size / 2)),
      child: IconTheme.merge(
        data: IconThemeData(color: tone.softForeground, size: size * .45),
        child: icon.widget,
      ),
    );
  }
}

/// A pressable row, edge to edge in the sheet.
class _Row extends StatelessWidget {
  const new({
    required this.title,
    required this.onPressed,
    this.leading,
    this.subtitle,
    this.trailing,
    this.selected = false,
    this.danger = false,
  });

  final Widget? leading;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final bool selected;
  final bool danger;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final subtitle = this.subtitle;
    final foreground = danger
        ? colors.tone(CColor.danger).softForeground
        : colors.foreground;
    return CPressable(
      onPressed: onPressed,
      selected: selected,
      builder: (context, state) => DecoratedBox(
        decoration: ShapeDecoration(
          color: colors.fill.withValues(
            alpha:
                colors.fill.a *
                (selected
                    ? 1
                    : math
                          .max(state.hover, math.max(state.press, state.focus))
                          .clamp(0, 1)),
          ),
          shape: CShape(theme.radius),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: IconTheme.merge(
            data: IconThemeData(color: foreground),
            child: Row(
              spacing: 12,
              children: [
                ?leading,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.text.base.medium.copyWith(
                          color: foreground,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle,
                          style: theme.text.sm.copyWith(color: colors.muted),
                        ),
                    ],
                  ),
                ),
                ?trailing,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that closes the sheet.
class _Close extends StatelessWidget {
  const new(this.label, {this.variant = CVariant.filled, this.color});

  final String label;
  final CVariant variant;
  final CColor? color;

  @override
  Widget build(BuildContext context) => CButton(
    label,
    variant: variant,
    color: color,
    onPressed: () => Navigator.pop(context),
  );
}

void _message(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    builder: (context) => const CSheet(
      centered: true,
      leading: _Badge(DemoIcon.shield, color: CColor.success),
      title: 'Keep yourself safe',
      description:
          'Update to the latest version for better security and performance.',
      actions: [
        _Close('Update now'),
        _Close('Later', variant: .soft),
      ],
    ),
  ),
);

const List<(String, DemoIcon, String, String)> _options = [
  ('Priority', DemoIcon.bolt, 'In 1 min · 4 seats', '€19'),
  ('Comfort', DemoIcon.star, 'In 4 min · 4 seats', '€18'),
  ('Electric', DemoIcon.leaf, 'In 6 min · 4 seats', '€15'),
  ('Economy', DemoIcon.car, 'In 3 min · 4 seats', '€12'),
  ('Van', DemoIcon.car, 'In 8 min · 7 seats', '€26'),
  ('Shared', DemoIcon.heart, 'In 9 min · 1 seat', '€7'),
  ('Night', DemoIcon.moon, 'In 5 min · 4 seats', '€21'),
  ('Open top', DemoIcon.sun, 'In 12 min · 2 seats', '€34'),
  ('Courier', DemoIcon.mail, 'In 2 min · parcels only', '€9'),
];

void _rides(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    detents: const [.fraction(.5), .fraction(1)],
    builder: (context) => Stateful<int>(
      initial: 0,
      builder: (value, onChanged) => CSheet(
        title: 'Choose a ride',
        closeButton: true,
        actions: [_Close('Order ${_options[value].$1}')],
        childScrolls: true,
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          children: [
            for (final (index, (name, icon, detail, price)) in _options.indexed)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: _Row(
                  leading: _Badge(
                    icon,
                    size: 44,
                    color: index == value ? CColor.accent : CColor.neutral,
                  ),
                  title: name,
                  subtitle: detail,
                  selected: index == value,
                  trailing: Text(price),
                  onPressed: () => onChanged(index),
                ),
              ),
          ],
        ),
      ),
    ),
  ),
);

void _actions(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    variant: CSheetVariant.floating,
    builder: (context) {
      Widget action(String title, DemoIcon icon, {bool danger = false}) => _Row(
        leading: icon.widget,
        title: title,
        danger: danger,
        onPressed: () => Navigator.pop(context),
      );
      return CSheet(
        childPadding: const EdgeInsets.symmetric(horizontal: 8),
        child: Column(
          children: [
            action('Share', DemoIcon.share),
            action('Copy link', DemoIcon.copy),
            action('Rename', DemoIcon.edit),
            action('Add to favorites', DemoIcon.star),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: CSeparator(),
            ),
            action('Delete', DemoIcon.trash, danger: true),
          ],
        ),
      );
    },
  ),
);

void _form(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    builder: (context) => const CSheet(
      title: 'Your email',
      description: "We'll send a code to this address.",
      closeButton: true,
      actions: [_Close('Send code')],
      child: CTextField(
        autofocus: true,
        variant: .inset,
        placeholder: 'name@example.com',
        keyboardType: TextInputType.emailAddress,
        autofillHints: [AutofillHints.email],
      ),
    ),
  ),
);

void _steps(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    builder: (context) => Stateful<int>(
      initial: 0,
      builder: (step, onChanged) => CSheet.pages(
        step: step,
        pages: [
          for (var index = 0; index < 3; index++)
            CSheet(
              title: const [
                'Pick a plan',
                'How do you want to pay?',
                'All set',
              ][index],
              description: 'Step ${index + 1} of 3',
              actions: [
                if (index < 2)
                  CButton('Continue', onPressed: () => onChanged(index + 1))
                else
                  const _Close('Done'),
                if (index == 1)
                  CButton(
                    'Back',
                    onPressed: () => onChanged(0),
                    variant: .soft,
                  ),
              ],
              child: switch (index) {
                0 => Stateful<int>(
                  key: const ValueKey(0),
                  initial: 1,
                  builder: (plan, onPlan) => Column(
                    spacing: 4,
                    children: [
                      for (final (index, (name, price)) in const [
                        ('Free', 'For trying things out'),
                        ('Pro', '€8 a month'),
                        ('Team', '€20 a month'),
                        ('Company', "Let's talk"),
                      ].indexed)
                        _Row(
                          title: name,
                          subtitle: price,
                          selected: plan == index,
                          trailing: plan == index
                              ? DemoIcon.check.widget
                              : null,
                          onPressed: () => onPlan(index),
                        ),
                    ],
                  ),
                ),
                1 => Stateful<int>(
                  key: const ValueKey(1),
                  initial: 0,
                  builder: (way, onWay) => Column(
                    spacing: 4,
                    children: [
                      for (final (index, name) in const [
                        'Card',
                        'Bank',
                      ].indexed)
                        _Row(
                          title: name,
                          selected: way == index,
                          trailing: way == index ? DemoIcon.check.widget : null,
                          onPressed: () => onWay(index),
                        ),
                    ],
                  ),
                ),
                _ => null,
              },
            ),
        ],
      ),
    ),
  ),
);

void _stacked(BuildContext context) => _openStacked(context, 1);

void _openStacked(BuildContext context, int level) => unawaited(
  CSheet.show<void>(
    context,
    builder: (context) => CSheet(
      title: 'Sheet $level',
      description: level == 1
          ? 'It stays open while another one covers it.'
          : 'Close it to bring back the one below.',
      actions: [
        if (level < 4)
          CButton(
            'Open another',
            onPressed: () => _openStacked(context, level + 1),
          ),
        if (level > 1)
          CButton(
            'Close all',
            onPressed: () =>
                Navigator.popUntil(context, (route) => route is! CSheetRoute),
            variant: .soft,
          ),
      ],
    ),
  ),
);

void _player(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    barrier: CSheetBarrier.none,
    detents: const [.peek, .fit],
    builder: (context) => Stateful<bool>(
      initial: true,
      builder: (playing, onChanged) => CSheet(
        title: 'Slow mornings',
        description: '6 songs · 24 min',
        closeButton: true,
        childPadding: const EdgeInsets.symmetric(horizontal: 8),
        actions: [
          CButton(
            playing ? 'Pause' : 'Play',
            leading: (playing ? DemoIcon.pause : DemoIcon.play).widget,
            onPressed: () => onChanged(!playing),
          ),
        ],
        child: Stateful<int>(
          initial: 0,
          builder: (song, onSong) => Column(
            children: [
              for (final (index, (name, length)) in const [
                ('First light', '3:42'),
                ('Kettle', '2:58'),
                ('Window seat', '4:31'),
                ('Soft rain', '5:07'),
                ('Nowhere to be', '3:55'),
                ('Second coffee', '3:47'),
              ].indexed)
                _Row(
                  title: name,
                  selected: song == index,
                  trailing: Text(
                    length,
                    style: TextStyle(color: CTheme.of(context).colors.muted),
                  ),
                  onPressed: () => onSong(index),
                ),
            ],
          ),
        ),
      ),
    ),
  ),
);

void _blurred(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    barrier: CSheetBarrier.blur,
    builder: (context) => const CSheet(
      title: 'Delete your account?',
      description:
          'Your projects and files are removed for good. We keep nothing, so '
          'nobody can bring them back.',
      actions: [
        _Close('Delete forever', color: .danger),
        _Close('Keep my account', variant: .soft),
      ],
    ),
  ),
);

const List<(String, String)> _sections = [
  (
    'Using the service',
    'Use it in line with these terms and the law. You are responsible for '
        'what happens under your account.',
  ),
  (
    'Your content',
    'What you upload stays yours. You let us store and show it, so that the '
        'service can work.',
  ),
  (
    'Privacy',
    'We collect what we need to run the service and make it better, and '
        'nothing beyond that.',
  ),
  (
    'Payments',
    'Paid plans renew on their own until you cancel. You are charged at the '
        'start of each period.',
  ),
  (
    'Leaving',
    'You can stop at any time. We may end access if these terms are broken or '
        'to protect others.',
  ),
  (
    'Changes',
    'These terms can change. If they do, you will hear about it in the app '
        'before it happens.',
  ),
];

void _terms(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    dismissible: false,
    detents: const [.fraction(.7), .fraction(1)],
    builder: (context) => CSheet(
      title: 'Terms of service',
      description: 'Please read them before you go on.',
      actions: const [
        _Close('Accept'),
        _Close('Decline', variant: .soft),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (title, text) in _sections) ...[
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500)),
            const SizedBox(height: 4),
            Text(
              text,
              style: TextStyle(color: CTheme.of(context).colors.muted),
            ),
            const SizedBox(height: 20),
          ],
        ],
      ),
    ),
  ),
);

void _live(BuildContext context) => unawaited(
  CSheet.show<void>(
    context,
    detents: const [.fraction(.5), .fraction(.75), .fraction(1)],
    builder: (context) {
      final sheet = CSheetController.of(context);
      return CSheet(
        title: 'Drag the sheet',
        description: 'It rests at three heights.',
        child: ListenableBuilder(
          listenable: sheet,
          builder: (context, _) => Column(
            spacing: 20,
            children: [
              const SizedBox(),
              Transform.rotate(
                angle: math.max(0, sheet.position) * math.pi / 2,
                child: Transform.scale(
                  scale: .4 + .6 * sheet.progress,
                  child: const _Badge(DemoIcon.arrow, size: 96),
                ),
              ),
              Text(
                '${sheet.height.round()} px high',
                style: const TextStyle(
                  fontFeatures: [FontFeature.tabularFigures()],
                ),
              ),
              CTabs<int>(
                value: sheet.detent,
                onChanged: sheet.animateTo,
                tabs: const [
                  CTab('Low', value: 0),
                  CTab('Middle', value: 1),
                  CTab('High', value: 2),
                ],
              ),
            ],
          ),
        ),
      );
    },
  ),
);

void _confirm(BuildContext context) => CSheet.confirm(
  context,
  leading: CIconBadge(DemoIcon.trash.widget, color: .danger, size: .lg),
  centered: true,
  title: 'Delete this item?',
  description: 'You can not undo this once it is removed.',
  confirm: 'Delete',
  color: .danger,
  onConfirm: () => Future<void>.delayed(const Duration(seconds: 1)),
);

void _status(BuildContext context) => CSheet.status(
  context,
  title: 'Booking confirmed',
  description: 'We sent a confirmation to your email.',
  color: .success,
  confirm: 'Done',
);
