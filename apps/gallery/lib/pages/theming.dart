import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/settings.dart';
import 'package:flutter/widgets.dart';

const theming = GalleryPage(
  id: 'theming',
  title: 'Theming',
  summary:
      'Change one component, a part of the screen, or everything. Switch the '
      'mode while you look: each of these stays in step.',
  builder: _theming,
);

const _pink = Color(0xFFEC4899);

Widget _theming(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Demo(
      title: 'One token, one part of the screen',
      note: 'Hover, soft, focus and text colors all follow the new accent.',
      code: '''
CTheme.override(
  (theme) => theme.withAccent(pink),
  child: const CheckoutCard(),
)''',
      child: Row(
        spacing: 12,
        children: [
          const Expanded(child: _Sample(title: 'App theme')),
          Expanded(
            child: CTheme.override(
              (theme) => theme.withAccent(_pink),
              child: const _Sample(title: 'Override'),
            ),
          ),
        ],
      ),
    ),
    Demo(
      title: 'Every button below',
      note: 'Limit it to a variant or size with `when`.',
      code: '''
CTheme.override(
  (theme) => theme
      .withStyle(const CButtonStyle(radius: 8, height: 44))
      .withStyle(
        CButtonStyle(
          background: theme.colors.foreground,
          foreground: theme.colors.background,
        ),
        when: CButtonVariant.primary,
      ),
  child: ...,
)''',
      child: CTheme.override(
        (theme) => theme
            .withStyle(const CButtonStyle(radius: 8, height: 44))
            .withStyle(
              CButtonStyle(
                background: theme.colors.foreground,
                foreground: theme.colors.background,
              ),
              when: CButtonVariant.primary,
            ),
        child: const _Buttons(),
      ),
    ),
    Demo(
      title: 'One button',
      note: 'A plain color gets its pressed shade for free. Or set each state.',
      code: '''
CButton(
  style: const CButtonStyle(
    background: WidgetStateColor.fromMap({
      WidgetState.pressed: Color(0xFFBE185D),
      WidgetState.any: Color(0xFFEC4899),
    }),
  ),
  ...
)''',
      child: DemoRow(
        children: [
          CButton(
            onPressed: () {},
            style: const CButtonStyle(background: Color(0xFF16A34A)),
            child: const Text('Plain color'),
          ),
          CButton(
            onPressed: () {},
            style: const CButtonStyle(
              background: WidgetStateColor.fromMap({
                WidgetState.pressed: Color(0xFF831843),
                WidgetState.any: _pink,
              }),
            ),
            child: const Text('Per state'),
          ),
        ],
      ),
    ),
    Demo(
      title: 'Always dark',
      note: 'Replace the theme completely for a section.',
      code: 'CTheme(data: CThemeData.dark(), child: ...)',
      child: CTheme(
        data: CThemeData.dark(),
        child: Builder(
          builder: (context) => CCard(
            style: CCardStyle(
              background: CTheme.of(context).colors.background,
              padding: const EdgeInsets.all(20),
            ),
            child: const _Buttons(),
          ),
        ),
      ),
    ),
    Demo(
      title: 'Dialogs keep the theme they came from',
      note: 'Open it, then switch the mode inside. It follows both themes.',
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: CTheme.override(
          (theme) => theme.withAccent(_pink),
          child: Builder(
            builder: (context) => CButton(
              onPressed: () => _openDialog(context),
              child: const Text('Open dialog'),
            ),
          ),
        ),
      ),
    ),
    Demo(
      title: 'Your own tokens',
      note: 'Any class can travel with the theme.',
      code: '''
theme.withExtension(GalleryTokens(heroStart: ..., heroEnd: ...));

CTheme.of(context).extension<GalleryTokens>().heroStart;''',
      child: Builder(
        builder: (context) {
          final theme = CTheme.of(context);
          final tokens = theme.extension<GalleryTokens>();
          return Container(
            height: 96,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                colors: [tokens.heroStart, tokens.heroEnd],
              ),
              shape: CShape(theme.radii.xl),
            ),
            child: Text(
              'GalleryTokens',
              style: theme.typography.lg.semibold.copyWith(
                color: theme.colors.accentForeground,
              ),
            ),
          );
        },
      ),
    ),
  ],
);

void _openDialog(BuildContext context) => showCDialog<void>(
  context: context,
  builder: (context) => CDialog(
    title: const Text('Opened from a pink section'),
    description: const Text(
      'The accent comes from that section, the rest from the app.',
    ),
    actions: [
      CButton(
        variant: CButtonVariant.tertiary,
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
      CButton(
        onPressed: () {
          final dark = CTheme.of(context).brightness == Brightness.dark;
          CThemeController.of(context).mode = dark
              ? CThemeMode.light
              : CThemeMode.dark;
        },
        child: const Text('Switch mode'),
      ),
    ],
  ),
).ignore();

class _Sample extends StatelessWidget {
  const new({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) => CCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        CChip(color: CColor.accent, child: Text(title)),
        Stateful<bool>(
          initial: true,
          builder: (value, onChanged) => CSwitch(
            value: value,
            onChanged: onChanged,
            label: const Text('Enabled'),
          ),
        ),
        CButton(expand: true, onPressed: () {}, child: const Text('Continue')),
        CButton(
          expand: true,
          variant: CButtonVariant.secondary,
          onPressed: () {},
          child: const Text('Details'),
        ),
      ],
    ),
  );
}

class _Buttons extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DemoRow(
    children: [
      for (final variant in [
        CButtonVariant.primary,
        CButtonVariant.secondary,
        CButtonVariant.outline,
      ])
        CButton(variant: variant, onPressed: () {}, child: Text(variant.name)),
    ],
  );
}

const tokensPage = GalleryPage(
  id: 'tokens',
  title: 'Tokens',
  summary: 'What a theme is made of. Shades are derived from one color each.',
  builder: _tokens,
);

Widget _tokens(BuildContext context) {
  final theme = CTheme.of(context);
  final colors = theme.colors;
  return Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Demo(
        title: 'Color roles',
        note: 'colors.tone(CColor.accent)',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            for (final color in CColor.values)
              _ToneRow(name: color.name, tone: colors.tone(color)),
          ],
        ),
      ),
      Demo(
        title: 'Surfaces',
        child: DemoRow(
          children: [
            _SwatchBox('background', colors.background),
            _SwatchBox('surface', colors.surface),
            _SwatchBox('secondary', colors.surfaceSecondary),
            _SwatchBox('tertiary', colors.surfaceTertiary),
            _SwatchBox('overlay', colors.overlay),
            _SwatchBox('fill', colors.fill),
            _SwatchBox('segment', colors.segment),
          ],
        ),
      ),
      Demo(
        title: 'Type',
        child: CCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              for (final (name, style) in [
                ('xxl', theme.typography.xxl.semibold),
                ('xl', theme.typography.xl.semibold),
                ('lg', theme.typography.lg.medium),
                ('base', theme.typography.base),
                ('sm', theme.typography.sm),
                ('xs', theme.typography.xs),
              ])
                Text(
                  'Polished $name',
                  style: style.copyWith(color: colors.foreground),
                ),
            ],
          ),
        ),
      ),
    ],
  );
}

class _ToneRow extends StatelessWidget {
  const new({required this.name, required this.tone});

  final String name;
  final CTone tone;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      _Pill(name, tone.solid, tone.foreground),
      _Pill('hover', tone.hover, tone.foreground),
      _Pill('soft', tone.soft, tone.softForeground),
      _Pill('softHover', tone.softHover, tone.softForeground),
    ],
  );
}

class _Pill extends StatelessWidget {
  const new(this.name, this.background, this.foreground);

  final String name;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => CChip(
    size: CSize.lg,
    style: CChipStyle(background: background, foreground: foreground),
    child: Text(name),
  );
}

class _SwatchBox extends StatelessWidget {
  const new(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Column(
      spacing: 6,
      children: [
        Container(
          width: 84,
          height: 56,
          decoration: ShapeDecoration(
            color: color,
            shape: CShape(
              theme.radii.field,
              side: BorderSide(color: theme.colors.border),
            ),
          ),
        ),
        Text(
          name,
          style: theme.typography.xs.copyWith(color: theme.colors.muted),
        ),
      ],
    );
  }
}
