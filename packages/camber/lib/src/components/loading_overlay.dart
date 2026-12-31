import 'dart:ui' show ImageFilter;

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CLoadingOverlay].
@immutable
class CLoadingOverlayStyle extends CStyle<CLoadingOverlayStyle> {
  /// Creates a partial style.
  const new({this.barrier, this.panel, this.blur});

  /// The tint drawn over the blocked content.
  final CColor? barrier;

  /// The box around the spinner and optional label.
  final CPartStyle? panel;

  /// Blur applied to the blocked content, in logical pixels. Zero turns blur
  /// off.
  final double? blur;

  @override
  CLoadingOverlayStyle merge(CLoadingOverlayStyle closer) =>
      CLoadingOverlayStyle(
        barrier: closer.barrier ?? barrier,
        panel: CPartStyle.merge(panel, closer.panel),
        blur: closer.blur ?? blur,
      );

  @override
  List<Object?> get props => [barrier, panel, blur];
}

/// Blocks interaction with [child] while an operation runs.
///
/// ```dart
/// CLoadingOverlay(
///   loading: saving,
///   label: 'Saving changes…',
///   child: form,
/// )
/// ```
///
/// While [loading] is true, taps and keyboard focus stay out of [child] and
/// screen readers hear [semanticLabel] or [label] instead of the blocked tree.
class CLoadingOverlay extends StatelessWidget {
  /// Creates a loading overlay.
  const new({
    required this.loading,
    required this.child,
    this.label,
    this.indicator,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// Whether the overlay is shown and blocking interaction.
  final bool loading;

  /// The content behind the overlay.
  final Widget child;

  /// A short message shown next to the spinner.
  final String? label;

  /// Replaces the default spinner and label.
  final Widget? indicator;

  /// Read by screen readers while [loading]. Defaults to [label] or
  /// `CLabels.loading`.
  final String? semanticLabel;

  /// Changes the look of this overlay only.
  final CLoadingOverlayStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final colors = theme.colors;
    final hasLabel = label != null && label!.isNotEmpty;
    final resolved = theme.style(
      CLoadingOverlayStyle(
        barrier: .from(colors.background.withValues(alpha: .64)),
        panel: .new(
          background: .surface,
          foreground: .foreground,
          shadow: CShadow.overlay,
          radius: CRadius.lg,
          padding: hasLabel
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
              : const EdgeInsets.all(14),
          text: theme.text.sm.medium,
        ),
        blur: 1.5,
      ),
      style,
    );
    final barrier = resolved.barrier!.of(context);
    final blur = resolved.blur!;
    final spoken =
        semanticLabel ?? (hasLabel ? label! : CLabels.of(context).loading);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        IgnorePointer(
          ignoring: loading,
          child: ExcludeFocus(
            excluding: loading,
            child: ExcludeSemantics(excluding: loading, child: child),
          ),
        ),
        Positioned.fill(
          child: CSpringBuilder(
            target: loading ? 1 : 0,
            builder: (context, value, _) {
              final progress = value.clamp(0.0, 1.0);
              if (!loading && progress == 0) return const SizedBox.shrink();
              final sigma = blur * progress;
              final badge =
                  indicator ??
                  CSurface(
                    style: resolved.panel!,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        const CSpinner(size: CSize.sm),
                        if (hasLabel)
                          Flexible(
                            child: Text(
                              label!,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  );
              Widget overlay = ColoredBox(
                color: barrier.withValues(alpha: barrier.a * progress),
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Opacity(
                      opacity: progress,
                      alwaysIncludeSemantics: loading,
                      child: Transform.scale(
                        scale: .94 + .06 * progress,
                        child: loading
                            ? Semantics(
                                container: true,
                                liveRegion: true,
                                excludeSemantics: true,
                                label: spoken,
                                child: badge,
                              )
                            : ExcludeSemantics(child: badge),
                      ),
                    ),
                  ),
                ),
              );
              if (sigma > .01) {
                overlay = ClipRect(
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
                    child: overlay,
                  ),
                );
              }
              return IgnorePointer(
                ignoring: !loading,
                child: AbsorbPointer(absorbing: loading, child: overlay),
              );
            },
          ),
        ),
      ],
    );
  }
}
