import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/settings.dart';
import 'package:flutter/widgets.dart';

const theming = GalleryPage(
  id: 'theming',
  title: 'Theme scopes',
  summary:
      'Change one component, a part of the screen, or everything. Switch the '
      'mode while you look: each of these stays in step.',
  keywords: 'accent dark mode',
  builder: _theming,
);

const _checkout = CThemeData(accent: .pink);

/// A whole design in a few lines.
const _bakery = CThemeData(
  accent: .new(0xFFB4532A),
  background: .adaptive(light: .new(0xFFFBF5EC), dark: .new(0xFF1C1512)),
  surface: .adaptive(light: .new(0xFFFFFDF9), dark: .new(0xFF2A201B)),
  radius: 12,
  styles: [
    CButtonStyle(radius: .full),
    CCardStyle(border: .new(.border), shadow: .none),
  ],
);

Widget _theming(BuildContext context) => Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  children: [
    Demo(
      title: 'A whole design',
      note: 'Say only what is different. Everything else follows.',
      code: '''
const bakery = CThemeData(
  accent: .new(0xFFB4532A),
  background: .adaptive(light: .new(0xFFFBF5EC), dark: .new(0xFF1C1512)),
  surface: .adaptive(light: .new(0xFFFFFDF9), dark: .new(0xFF2A201B)),
  radius: 12,
  styles: [
    CButtonStyle(radius: .full),
    CCardStyle(border: .new(.border), shadow: .none),
  ],
);

runApp(const CApp(theme: bakery, home: HomePage()));''',
      child: CTheme(
        data: _bakery,
        child: Builder(
          builder: (context) => ColoredBox(
            color: context.colors.background,
            child: const Padding(
              padding: EdgeInsets.all(20),
              child: _Sample(title: 'Bakery'),
            ),
          ),
        ),
      ),
    ),
    const Demo(
      title: 'One color, one part of the screen',
      note: 'Hover, soft, focus and text colors all follow the new accent.',
      code: '''
CTheme(
  data: const .new(accent: .pink),
  child: const CheckoutCard(),
)''',
      child: Row(
        spacing: 12,
        children: [
          Expanded(child: _Sample(title: 'App theme')),
          Expanded(
            child: CTheme(
              data: _checkout,
              child: _Sample(title: 'Pink'),
            ),
          ),
        ],
      ),
    ),
    const Demo(
      title: 'Every button below',
      note: 'Change one variant or size with `variants` and `sizes`.',
      code: '''
CTheme(
  data: const .new(
    styles: [
      CButtonStyle(
        radius: .sm,
        height: 44,
        variants: {.filled: .new(background: .foreground)},
      ),
    ],
  ),
  child: checkout,
)''',
      child: CTheme(
        data: .new(
          styles: [
            CButtonStyle(
              radius: .sm,
              height: 44,
              variants: {.filled: .new(background: .foreground)},
            ),
          ],
        ),
        child: _Buttons(),
      ),
    ),
    Demo(
      title: 'One button',
      note: 'A color is one word. Or decide about every state.',
      code: '''
CButton('One word', onPressed: save, color: .green)

CButton(
  'Every state',
  onPressed: save,
  style: const .new(
    background: .pink,
    hovered: .new(background: .violet),
    pressed: .new(background: .black, scale: .92),
  ),
)''',
      child: DemoRow(
        children: [
          CButton('One word', onPressed: () {}, color: .green),
          CButton(
            'Every state',
            onPressed: () {},
            style: const .new(
              background: .pink,
              hovered: .new(background: .violet),
              pressed: .new(background: .black, scale: .92),
            ),
          ),
        ],
      ),
    ),
    const Demo(
      title: 'Always dark',
      note: 'A mode for one section.',
      code: 'CTheme(mode: .dark, child: hero)',
      child: CTheme(
        mode: .dark,
        child: CCard(
          style: .new(background: .background, padding: .all(20)),
          child: _Buttons(),
        ),
      ),
    ),
    Demo(
      title: 'Dialogs keep the theme they came from',
      note: 'Open it, then switch the mode inside. It follows both themes.',
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: CTheme(
          data: _checkout,
          child: Builder(
            builder: (context) =>
                CButton('Open dialog', onPressed: () => _openDialog(context)),
          ),
        ),
      ),
    ),
    Demo(
      title: 'Your own tokens',
      note: 'Any class can travel with the theme.',
      code: '''
CThemeData(extensions: [GalleryTokens(heroEnd: .pink)])

CTheme.extension<GalleryTokens>(context).heroEnd''',
      child: Builder(
        builder: (context) {
          final theme = CTheme.of(context);
          final tokens = CTheme.extension<GalleryTokens>(context);
          return Container(
            height: 96,
            alignment: Alignment.center,
            decoration: ShapeDecoration(
              gradient: LinearGradient(
                colors: [theme.colors.accent, tokens.heroEnd.of(context)],
              ),
              shape: CShape(theme.radius),
            ),
            child: Text(
              'GalleryTokens',
              style: theme.text.lg.semibold.copyWith(
                color: theme.colors.accentForeground,
              ),
            ),
          );
        },
      ),
    ),
  ],
);

void _openDialog(BuildContext context) => CDialog.show<void>(
  context,
  builder: (context) => CDialog(
    title: 'Opened from a pink section',
    description: 'The accent comes from that section, the rest from the app.',
    actions: [
      CButton('Close', onPressed: () => Navigator.pop(context), variant: .soft),
      CButton(
        'Switch mode',
        onPressed: () {
          final dark = CTheme.of(context).brightness == Brightness.dark;
          context.themeMode = dark ? .light : .dark;
        },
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
        CChip(title, color: CColor.accent),
        Stateful<bool>(
          initial: true,
          builder: (value, onChanged) =>
              CSwitch(value: value, onChanged: onChanged, label: 'Enabled'),
        ),
        CButton('Continue', expand: true, onPressed: () {}),
        CButton('Details', expand: true, onPressed: () {}, variant: .soft),
      ],
    ),
  );
}

class _Buttons extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => DemoRow(
    children: [
      for (final variant in [CVariant.filled, CVariant.soft, CVariant.outline])
        CButton(variant.name, variant: variant, onPressed: () {}),
    ],
  );
}

const tokensPage = GalleryPage(
  id: 'tokens',
  title: 'Tokens',
  summary: 'What a theme is made of. Shades are derived from one color each.',
  keywords: 'colors type radius shadows density',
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
            for (final MapEntry(:key, :value) in meanings.entries)
              _ToneRow(name: key, tone: colors.tone(value)),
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
                ('xxl', theme.text.xxl.semibold),
                ('xl', theme.text.xl.semibold),
                ('lg', theme.text.lg.medium),
                ('base', theme.text.base),
                ('sm', theme.text.sm),
                ('xs', theme.text.xs),
              ])
                Text(
                  'Polished $name',
                  style: style.copyWith(color: colors.foreground),
                ),
            ],
          ),
        ),
      ),

      Demo(
        title: 'Corner radius',
        child: DemoRow(
          children: [
            for (final (name, radius) in [
              ('none', CRadius.none),
              ('xs', CRadius.xs),
              ('sm', CRadius.sm),
              ('md', CRadius.md),
              ('lg', CRadius.lg),
              ('full', CRadius.full),
            ])
              CCard(
                style: CCardStyle(radius: radius),
                child: Text(name),
              ),
          ],
        ),
      ),
      Demo(
        title: 'Shadows',
        child: DemoRow(
          children: [
            for (final (name, shadow) in [
              ('none', CShadow.none),
              ('field', CShadow.field),
              ('surface', CShadow.surface),
              ('overlay', CShadow.overlay),
            ])
              CCard(
                style: CCardStyle(shadow: shadow),
                child: Text(name),
              ),
          ],
        ),
      ),
      Demo(
        title: 'Density',
        child: DemoRow(
          children: [
            for (final density in CDensity.values)
              CTheme(
                data: CThemeData(density: density),
                child: CButton(density.name, onPressed: () {}),
              ),
          ],
        ),
      ),
      Demo(
        title: 'Palette',
        child: DemoRow(
          children: [
            _SwatchBox('black', CColor.black.of(context)),
            _SwatchBox('white', CColor.white.of(context)),
            _SwatchBox('gray', CColor.gray.of(context)),
            _SwatchBox('red', CColor.red.of(context)),
            _SwatchBox('orange', CColor.orange.of(context)),
            _SwatchBox('amber', CColor.amber.of(context)),
            _SwatchBox('yellow', CColor.yellow.of(context)),
            _SwatchBox('green', CColor.green.of(context)),
            _SwatchBox('teal', CColor.teal.of(context)),
            _SwatchBox('blue', CColor.blue.of(context)),
            _SwatchBox('indigo', CColor.indigo.of(context)),
            _SwatchBox('violet', CColor.violet.of(context)),
            _SwatchBox('pink', CColor.pink.of(context)),
          ],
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
    name,
    size: CSize.lg,
    style: CChipStyle(
      background: .from(background),
      foreground: .from(foreground),
    ),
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
              theme.corner(.md),
              side: BorderSide(color: theme.colors.border),
            ),
          ),
        ),
        Text(name, style: theme.text.xs.copyWith(color: theme.colors.muted)),
      ],
    );
  }
}
