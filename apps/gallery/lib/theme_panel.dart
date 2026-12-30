import 'package:camber/camber.dart';
import 'package:camber_gallery/settings.dart';
import 'package:flutter/widgets.dart';

/// Changes the theme of the whole gallery.
class ThemePanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = GallerySettings.of(context);
    final themes = settings.themes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        _Setting(
          label: 'Mode',
          child: ListenableBuilder(
            listenable: themes,
            builder: (context, _) => CTabs<CThemeMode>(
              expand: true,
              value: themes.mode,
              onChanged: (mode) => themes.mode = mode,
              style: _small(context),
              tabs: const [
                CTab(value: CThemeMode.system, child: Text('System')),
                CTab(value: CThemeMode.light, child: Text('Light')),
                CTab(value: CThemeMode.dark, child: Text('Dark')),
              ],
            ),
          ),
        ),
        _Setting(
          label: 'Design',
          child: CTabs<GalleryTheme>(
            expand: true,
            value: settings.design,
            onChanged: (design) => settings.design = design,
            style: _small(context),
            tabs: [
              for (final design in GalleryTheme.values)
                CTab(value: design, child: Text(design.label)),
            ],
          ),
        ),
        _Setting(
          label: 'Accent',
          child: Wrap(
            spacing: 4,
            runSpacing: 4,
            children: [
              for (final accent in GalleryAccent.values)
                _Swatch(
                  name: accent.label,
                  color: accent.on(CTheme.of(context).brightness),
                  selected: accent == settings.accent,
                  onPressed: () => settings.accent = accent,
                ),
            ],
          ),
        ),
        _Setting(
          label: 'Radius  ${settings.radius.round()}',
          child: CSlider(
            semanticLabel: 'Radius',
            value: settings.radius,
            max: 12,
            divisions: 12,
            format: (value) => '${value.round()}',
            onChanged: (radius) => settings.radius = radius,
          ),
        ),
        _Setting(
          label: 'Transition',
          child: CTabs<CThemeTransition>(
            expand: true,
            value: settings.transition,
            onChanged: (value) => settings.transition = value,
            style: _small(context),
            tabs: const [
              CTab(value: CThemeTransition.reveal, child: Text('Reveal')),
              CTab(value: CThemeTransition.fade, child: Text('Fade')),
              CTab(value: CThemeTransition.none, child: Text('None')),
            ],
          ),
        ),
        const CSeparator(),
        Column(
          children: [
            CSwitch(
              value: settings.rtl,
              onChanged: (value) => settings.rtl = value,
              label: const Text('Right to left'),
            ),
            CSwitch(
              value: settings.largeText,
              onChanged: (value) => settings.largeText = value,
              label: const Text('Large text'),
            ),
          ],
        ),
      ],
    );
  }

  CTabsStyle _small(BuildContext context) => CTabsStyle(
    textStyle: CTheme.of(context).typography.sm.medium,
    tabPadding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
  );
}

class _Setting extends StatelessWidget {
  const new({required this.label, required this.child});

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        Text(
          label,
          style: theme.typography.sm.medium.copyWith(color: theme.colors.muted),
        ),
        child,
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const new({
    required this.name,
    required this.color,
    required this.selected,
    required this.onPressed,
  });

  final String name;
  final Color color;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => CPressable(
    onPressed: onPressed,
    semanticLabel: name,
    selected: selected,
    builder: (context, state) => SizedBox.square(
      dimension: 44,
      child: Center(
        child: Container(
          width: 32,
          height: 32,
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              width: 2,
              color: selected || state.focus > .5
                  ? color
                  : const Color(0x00000000),
            ),
          ),
          child: DecoratedBox(
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          ),
        ),
      ),
    ),
  );
}
