import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/icons.dart';
import 'package:flutter/widgets.dart';

const showcasePage = GalleryPage(
  id: 'showcase',
  title: 'Showcase',
  summary: 'Manage a team expense card.',
  builder: _showcase,
);

Widget _showcase(BuildContext context) => LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth < 660) {
      return const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [_Payment(), _Alerts(), _Receipts()],
      );
    }
    Widget stack(double top, Widget first, Widget second) => Expanded(
      child: Padding(
        padding: EdgeInsets.only(top: top),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [first, second],
        ),
      ),
    );
    return Row(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        stack(24, const _Alerts(), const _Code()),
        stack(0, const _Payment(), const _Receipts()),
        stack(24, const _Team(), const _Stay()),
      ],
    );
  },
);

class _Panel extends StatelessWidget {
  const new(this.children);
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => CCard(
    style: const CCardStyle(padding: EdgeInsets.all(20)),
    child: Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    ),
  );
}

class _Alerts extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => _Panel([
    Text('Notifications', style: CTheme.of(context).typography.lg.semibold),
    for (final (label, description, initial) in [
      ('Payments', 'Every transaction', true),
      ('Card activity', 'Limits and freezes', true),
      ('Weekly digest', 'Monday mornings', false),
    ]) ...[
      const CSeparator(),
      Stateful<bool>(
        initial: initial,
        builder: (value, change) => CSwitch(
          label: Text(label),
          description: Text(description),
          value: value,
          onChanged: change,
        ),
      ),
    ],
  ]);
}

class _Payment extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(CColor.accent);
    return _Panel([
      ClipRSuperellipse(
        borderRadius: BorderRadius.circular(theme.radii.field),
        child: ColoredBox(
          color: tone.solid,
          child: CustomPaint(
            painter: _Arcs(tone.foreground),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 68,
                children: [
                  Text(
                    'Travel',
                    style: theme.typography.lg.semibold.copyWith(
                      color: tone.foreground,
                    ),
                  ),
                  Text(
                    '••••  4826',
                    style: theme.typography.base.medium.copyWith(
                      color: tone.foreground,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
      Stateful<double>(
        initial: 600,
        builder: (limit, change) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                const Text('Daily limit'),
                Text(
                  '\$${limit.round()}',
                  style: theme.typography.base.semibold,
                ),
              ],
            ),
            CSlider(
              semanticLabel: 'Daily limit',
              value: limit,
              max: 1000,
              divisions: 20,
              format: (v) => '\$${v.round()}',
              onChanged: change,
            ),
            const SizedBox(height: 6),
            CButton(
              expand: true,
              onPressed: () => showCToast(
                context: context,
                toast: CToast(
                  title: Text('Daily limit set to \$${limit.round()}'),
                ),
              ),
              child: const Text('Save limit'),
            ),
          ],
        ),
      ),
    ]);
  }
}

/// The three curves of the mark, cropped by the card.
class _Arcs extends CustomPainter {
  const new(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    for (var i = 0; i < 3; i++) {
      canvas.drawCircle(
        Offset(size.width * 1.08, size.height * 1.25),
        size.height * (.76 + i * .19),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = size.height * .19
          ..color = color.withValues(alpha: .12 + i * .12),
      );
    }
  }

  @override
  bool shouldRepaint(_Arcs oldDelegate) => color != oldDelegate.color;
}

class _Team extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return _Panel([
      Text('Card access', style: theme.typography.lg.semibold),
      for (final (name, role) in [
        ('Lina Haddad', 'Admin'),
        ('Sam Rivera', 'Editor'),
        ('Mei Chen', 'Viewer'),
      ]) ...[
        const CSeparator(),
        Stateful<String>(
          initial: role,
          builder: (value, change) => ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48),
            child: Row(
              spacing: 10,
              children: [
                CAvatar(
                  name: name,
                  color: role == 'Admin' ? CColor.accent : CColor.neutral,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name),
                      Text(
                        value,
                        style: theme.typography.sm.copyWith(
                          color: theme.colors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                CMenu(
                  items: [
                    for (final option in ['Admin', 'Editor', 'Viewer'])
                      CMenuItem(
                        onPressed: () => change(option),
                        child: Text(option),
                      ),
                  ],
                  builder: (context, menu) => CButton.icon(
                    size: CSize.sm,
                    variant: CButtonVariant.ghost,
                    semanticLabel: 'Change access for $name',
                    icon: DemoIcon.more.widget,
                    onPressed: menu.toggle,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ]);
  }
}

class _Stay extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    return CCard(
      style: const CCardStyle(padding: EdgeInsets.all(10)),
      child: Stateful<CDateRange>(
        initial: (
          start: DateTime(now.year, now.month + 1, 10),
          end: DateTime(now.year, now.month + 1, 14),
        ),
        builder: (value, change) =>
            CCalendar.range(value: value, firstDate: now, onChanged: change),
      ),
    );
  }
}

class _Code extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return _Panel([
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: IconTheme(
          data: IconThemeData(color: theme.colors.accent, size: 32),
          child: DemoIcon.shield.widget,
        ),
      ),
      Text('Confirm payment', style: theme.typography.lg.semibold),
      const Text('Enter any four digits to try the code field.'),
      COtpField(
        length: 4,
        variant: CTextFieldVariant.secondary,
        onCompleted: (_) => showCToast(
          context: context,
          toast: const CToast(title: Text('Payment confirmed')),
        ),
      ),
    ]);
  }
}

class _Receipts extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Stateful<int>(
    initial: 3,
    builder: (count, change) => _Panel([
      Text('Trip receipts', style: CTheme.of(context).typography.lg.semibold),
      for (final (i, name) in ['Flight', 'Hotel', 'Taxi'].indexed)
        CCheckbox(
          value: count & (1 << i) != 0,
          onChanged: (_) => change(count ^ (1 << i)),
          label: Text(name),
        ),
      CProgress(
        label: 'Collected',
        value: _total(count) / 3,
        valueText: '${_total(count)} of 3',
      ),
    ]),
  );

  int _total(int count) => [1, 2, 4].where((bit) => count & bit != 0).length;
}
