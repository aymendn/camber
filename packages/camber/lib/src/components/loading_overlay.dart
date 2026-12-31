import 'dart:async';
import 'dart:ui' show ImageFilter;

import 'package:camber/src/components/spinner.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/labels.dart';
import 'package:camber/src/foundation/metrics.dart';
import 'package:camber/src/foundation/typography.dart';
import 'package:camber/src/primitives/shape.dart';
import 'package:camber/src/primitives/spring_builder.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CLoadingOverlay].
@immutable
class CLoadingOverlayStyle extends CStyle<CLoadingOverlayStyle> {
  /// Creates a partial style.
  const new({this.barrier, this.panel, this.blur, this.radius});

  /// The tint drawn over the blocked content.
  final CColor? barrier;

  /// The box around the spinner and optional label.
  final CPartStyle? panel;

  /// Blur applied to the blocked content, in logical pixels. Zero turns blur
  /// off.
  final double? blur;

  /// The corners of the tint and the blur. Match the content behind.
  final CRadius? radius;

  @override
  CLoadingOverlayStyle merge(CLoadingOverlayStyle closer) =>
      CLoadingOverlayStyle(
        barrier: closer.barrier ?? barrier,
        panel: CPartStyle.merge(panel, closer.panel),
        blur: closer.blur ?? blur,
        radius: closer.radius ?? radius,
      );

  @override
  List<Object?> get props => [barrier, panel, blur, radius];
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
class CLoadingOverlay extends StatefulWidget {
  /// Creates a loading overlay.
  const new({
    required this.loading,
    required this.child,
    this.label,
    this.indicator,
    this.radius,
    this.delay = Duration.zero,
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

  /// Replaces the default spinner and label. It can be used, so it is the place
  /// for a button that cancels.
  final Widget? indicator;

  /// The corners of the overlay. Match the corners of [child], such as
  /// [CRadius.lg] for a card.
  final CRadius? radius;

  /// How long to wait before showing the overlay, so that quick work doesn't
  /// flash. [child] is blocked right away.
  final Duration delay;

  /// Read by screen readers while [loading]. Defaults to [label] or
  /// `CLabels.loading`.
  final String? semanticLabel;

  /// Changes the look of this overlay only.
  final CLoadingOverlayStyle? style;

  @override
  State<CLoadingOverlay> createState() => _CLoadingOverlayState();
}

class _CLoadingOverlayState extends State<CLoadingOverlay> {
  Timer? _timer;
  late bool _shown = widget.loading && widget.delay <= Duration.zero;

  @override
  void initState() {
    super.initState();
    if (widget.loading && !_shown) _wait();
  }

  @override
  void didUpdateWidget(CLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.loading == oldWidget.loading) return;
    _timer?.cancel();
    if (widget.loading && widget.delay > Duration.zero) {
      _wait();
    } else {
      _shown = widget.loading;
    }
  }

  void _wait() =>
      _timer = Timer(widget.delay, () => setState(() => _shown = true));

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loading = widget.loading;
    final label = widget.label ?? '';
    final theme = CTheme.of(context);
    final style = theme.style(
      CLoadingOverlayStyle(
        barrier: .from(theme.colors.background.withValues(alpha: .64)),
        panel: .new(
          background: .surface,
          foreground: .foreground,
          shadow: CShadow.overlay,
          radius: CRadius.lg,
          padding: label.isNotEmpty
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 12)
              : const EdgeInsets.all(14),
          text: theme.text.sm.medium,
        ),
        blur: 1.5,
        radius: CRadius.none,
      ),
      widget.style,
      const [],
      CLoadingOverlayStyle(radius: widget.radius),
    );
    final barrier = style.barrier!.of(context);
    final clipper = ShapeBorderClipper(
      shape: CShape.only(style.radius!.of(context)),
    );
    final indicator = widget.indicator;
    final spoken =
        widget.semanticLabel ??
        (label.isNotEmpty ? label : CLabels.of(context).loading);

    return Stack(
      fit: StackFit.passthrough,
      children: [
        IgnorePointer(
          ignoring: loading,
          child: ExcludeFocus(
            excluding: loading,
            child: ExcludeSemantics(excluding: loading, child: widget.child),
          ),
        ),
        Positioned.fill(
          child: CSpringBuilder(
            target: _shown ? 1 : 0,
            builder: (context, value, _) {
              final progress = value.clamp(0.0, 1.0);
              // Swallows taps from the start, also before the delay is over.
              if (progress == 0) {
                return loading
                    ? const AbsorbPointer()
                    : const SizedBox.shrink();
              }
              final sigma = style.blur! * progress;
              final tint = ColoredBox(
                color: barrier.withValues(alpha: barrier.a * progress),
                child: const SizedBox.expand(),
              );
              final panel =
                  indicator ??
                  CSurface(
                    style: style.panel!,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 10,
                      children: [
                        const CSpinner(size: CSize.sm),
                        if (label.isNotEmpty)
                          Flexible(
                            child: Text(
                              label,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                      ],
                    ),
                  );
              return IgnorePointer(
                ignoring: !loading,
                child: ExcludeFocus(
                  excluding: !loading,
                  child: ExcludeSemantics(
                    excluding: !loading,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        AbsorbPointer(
                          child: ClipPath(
                            clipper: clipper,
                            child: sigma > .01
                                ? BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: sigma,
                                      sigmaY: sigma,
                                    ),
                                    child: tint,
                                  )
                                : tint,
                          ),
                        ),
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Opacity(
                              opacity: progress,
                              alwaysIncludeSemantics: true,
                              child: Transform.scale(
                                scale: .94 + .06 * progress,
                                child: Semantics(
                                  container: true,
                                  liveRegion: true,
                                  // A button in a custom indicator stays
                                  // reachable.
                                  explicitChildNodes: indicator != null,
                                  excludeSemantics: indicator == null,
                                  label: spoken,
                                  child: panel,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
