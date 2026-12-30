import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

class GalleryOption {
  const new({required this.label, required this.value, required this.onTap});

  final String label;
  final bool value;
  final VoidCallback onTap;
}

class GalleryPage extends StatelessWidget {
  const new({required this.options, super.key});

  final List<GalleryOption> options;

  @override
  Widget build(BuildContext context) {
    final colors = CamberTheme.of(context).colors;
    final swatches = {
      'Background': colors.background,
      'Surface': colors.surface,
      'Foreground': colors.foreground,
      'Muted': colors.mutedForeground,
      'Primary': colors.primary,
    };

    return ColoredBox(
      color: colors.background,
      child: DefaultTextStyle(
        style: TextStyle(color: colors.foreground, fontSize: 16),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(CamberSpacing.lg),
            children: [
              const Text(
                'Camber',
                style: TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
              ),
              Text(
                'Theme foundation. Components come next.',
                style: TextStyle(color: colors.mutedForeground),
              ),
              const SizedBox(height: CamberSpacing.lg),
              Wrap(
                spacing: CamberSpacing.sm,
                runSpacing: CamberSpacing.sm,
                children: [
                  for (final option in options) _OptionChip(option: option),
                ],
              ),
              const SizedBox(height: CamberSpacing.xl),
              for (final MapEntry(key: name, value: color) in swatches.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: CamberSpacing.md),
                  child: Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(CamberRadii.md),
                          border: Border.all(color: colors.border),
                        ),
                      ),
                      const SizedBox(width: CamberSpacing.md),
                      Expanded(child: Text(name)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionChip extends StatelessWidget {
  const new({required this.option});

  final GalleryOption option;

  @override
  Widget build(BuildContext context) {
    final colors = CamberTheme.of(context).colors;
    return Semantics(
      button: true,
      toggled: option.value,
      child: GestureDetector(
        onTap: option.onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: CamberSpacing.md,
            vertical: CamberSpacing.sm,
          ),
          decoration: BoxDecoration(
            color: option.value ? colors.primary : colors.surface,
            borderRadius: BorderRadius.circular(CamberRadii.md),
            border: Border.all(color: colors.border),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(
              option.label,
              style: TextStyle(
                color: option.value ? colors.onPrimary : colors.foreground,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
