import 'package:camber/camber.dart';
import 'package:camber_gallery/demo.dart';
import 'package:camber_gallery/settings.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// Changes the theme of the whole gallery.
class ThemePanel extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = GallerySettings.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      spacing: 20,
      children: [
        _Setting(
          label: 'Mode',
          child: CTabs<CThemeMode>(
            expand: true,
            value: context.themeMode,
            onChanged: (mode) => context.themeMode = mode,
            style: _small(context),
            tabs: const [
              CTab('System', value: .system),
              CTab('Light', value: .light),
              CTab('Dark', value: .dark),
            ],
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
                CTab(design.label, value: design),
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
                Swatch(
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
            max: 36,
            divisions: 36,
            format: (value) => '${value.round()}',
            onChanged: (radius) => settings.radius = radius,
          ),
        ),
        _Setting(
          label: 'Density',
          child: CTabs<CDensity>(
            expand: true,
            value: settings.density,
            onChanged: (density) => settings.density = density,
            style: _small(context),
            tabs: [
              for (final density in CDensity.values)
                CTab(titleOf(density), value: density),
            ],
          ),
        ),
        _Setting(
          label: 'Motion',
          child: CTabs<GalleryMotion>(
            expand: true,
            value: settings.motion,
            onChanged: (motion) => settings.motion = motion,
            style: _small(context),
            tabs: [
              for (final motion in GalleryMotion.values)
                CTab(titleOf(motion), value: motion),
            ],
          ),
        ),
        CButton(
          'Copy this theme',
          variant: .soft,
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: settings.code));
            if (context.mounted) {
              CToast.show(
                context,
                'Copied',
                description: 'Give it to the theme of your CApp.',
                color: .success,
              );
            }
          },
        ),
        const CSeparator(),
        _Setting(
          label: 'Transition',
          child: CTabs<CThemeTransition>(
            expand: true,
            value: settings.transition,
            onChanged: (value) => settings.transition = value,
            style: _small(context),
            tabs: const [
              CTab('Reveal', value: CThemeTransition.reveal),
              CTab('Fade', value: CThemeTransition.fade),
              CTab('None', value: CThemeTransition.none),
            ],
          ),
        ),
        Column(
          children: [
            CSwitch(
              value: settings.rtl,
              onChanged: (value) => settings.rtl = value,
              label: 'Right to left',
            ),
            CSwitch(
              value: settings.largeText,
              onChanged: (value) => settings.largeText = value,
              label: 'Large text',
            ),
          ],
        ),
      ],
    );
  }

  CTabsStyle _small(BuildContext context) => CTabsStyle(
    tab: .new(text: context.text.sm.medium, padding: const EdgeInsets.all(6)),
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
          style: theme.text.sm.medium.copyWith(color: theme.colors.muted),
        ),
        child,
      ],
    );
  }
}
