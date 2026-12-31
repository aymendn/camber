import 'package:camber/src/components/skeleton.dart';
import 'package:camber/src/foundation/color.dart';
import 'package:camber/src/foundation/decoration.dart';
import 'package:camber/src/foundation/haptics.dart';
import 'package:camber/src/primitives/glyph.dart';
import 'package:camber/src/primitives/pressable.dart';
import 'package:camber/src/primitives/surface.dart';
import 'package:camber/src/theme/style.dart';
import 'package:camber/src/theme/theme.dart';
import 'package:flutter/widgets.dart';

/// The look of a [CImage].
@immutable
class CImageStyle extends CStyle<CImageStyle> {
  /// Creates a partial style.
  const new({
    this.background,
    this.foreground,
    this.border,
    this.shadow,
    this.radius,
  });

  /// The fill behind the image, and of the fallback.
  final CColor? background;

  /// The color of the fallback icon.
  final CColor? foreground;

  /// The outline.
  final CBorder? border;

  /// The elevation.
  final CShadow? shadow;

  /// The corners. [CRadius.md] by default.
  final CRadius? radius;

  @override
  CImageStyle merge(CImageStyle closer) => CImageStyle(
    background: closer.background ?? background,
    foreground: closer.foreground ?? foreground,
    border: closer.border ?? border,
    shadow: closer.shadow ?? shadow,
    radius: closer.radius ?? radius,
  );

  @override
  List<Object?> get props => [background, foreground, border, shadow, radius];
}

/// Shows an image with rounded corners, a loading skeleton, a smooth fade-in
/// and a fallback when it is missing or fails to load.
///
/// ```dart
/// CImage(
///   NetworkImage(url),
///   aspectRatio: 16 / 9,
///   radius: .lg,
///   onPressed: () => CImageViewer.show(context, images: [NetworkImage(url)]),
/// )
/// ```
///
/// Pass any Flutter [ImageProvider], such as [NetworkImage], [AssetImage] or a
/// cached provider from another package.
class CImage extends StatelessWidget {
  /// Creates an image. If [image] is null, [fallback] is shown.
  const new(
    this.image, {
    this.width,
    this.height,
    this.aspectRatio,
    this.fit = BoxFit.cover,
    this.radius,
    this.heroTag,
    this.onPressed,
    this.skeleton,
    this.fallback,
    this.semanticLabel,
    this.style,
    super.key,
  });

  /// The picture to display, or null to show [fallback].
  final ImageProvider? image;

  /// Fixed width, in logical pixels.
  final double? width;

  /// Fixed height, in logical pixels.
  final double? height;

  /// Width divided by height.
  final double? aspectRatio;

  /// How the picture fills its box.
  final BoxFit fit;

  /// Overrides the corners in [style].
  final CRadius? radius;

  /// Connects this image to a `CImageViewer` with the same tag.
  final Object? heroTag;

  /// Called when the image is tapped.
  final VoidCallback? onPressed;

  /// Shown while the image is loading. A shimmering [CSkeleton] by default.
  final Widget? skeleton;

  /// Shown when [image] is null or fails to load.
  final Widget? fallback;

  /// Read by screen readers.
  final String? semanticLabel;

  /// Changes the look of this image only.
  final CImageStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      const CImageStyle(
        background: CColor.neutral,
        foreground: CColor.muted,
        radius: CRadius.md,
      ),
      this.style,
      const [],
      radius == null ? null : CImageStyle(radius: radius),
    );
    final box = CPartStyle(
      background: style.background,
      foreground: style.foreground,
      border: style.border,
      shadow: style.shadow,
      radius: style.radius,
    );
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;

    Widget content(CPressState state) {
      Widget surface = CSurface(
        style: box,
        state: state,
        clip: true,
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth == 0 || constraints.maxHeight == 0) {
              return const SizedBox.shrink();
            }
            final boxWidth = constraints.hasBoundedWidth
                ? constraints.maxWidth
                : (width ?? 120.0);
            final boxHeight = constraints.hasBoundedHeight
                ? constraints.maxHeight
                : (height ?? 120.0);
            final fallbackWidget = SizedBox(
              width: boxWidth,
              height: boxHeight,
              child:
                  fallback ??
                  const Center(child: GlyphIcon(Glyph.image, size: 28)),
            );
            final provider = image;
            if (provider == null) return fallbackWidget;
            final placeholder = SizedBox(
              width: boxWidth,
              height: boxHeight,
              child:
                  skeleton ??
                  const CSkeleton(
                    radius: CRadius.none,
                    child: SizedBox.expand(),
                  ),
            );
            return Image(
              image: provider,
              width: boxWidth,
              height: boxHeight,
              fit: fit,
              excludeFromSemantics: true,
              errorBuilder: (_, _, _) => fallbackWidget,
              frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                if (wasSynchronouslyLoaded || still) {
                  return frame == null ? placeholder : child;
                }
                return AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  layoutBuilder: (current, previous) => Stack(
                    fit: StackFit.passthrough,
                    children: [...previous, ?current],
                  ),
                  child: frame == null
                      ? KeyedSubtree(
                          key: const ValueKey('loading'),
                          child: placeholder,
                        )
                      : KeyedSubtree(
                          key: const ValueKey('loaded'),
                          child: child,
                        ),
                );
              },
            );
          },
        ),
      );
      if (heroTag case final tag?) {
        surface = Hero(tag: tag, child: surface);
      }
      return surface;
    }

    Widget result;
    if (onPressed case final onPressed?) {
      result = CPressable(
        onPressed: onPressed,
        haptic: CHaptic.light,
        feedback: CPressFeedback.highlight,
        radius: box.radius,
        semanticLabel: semanticLabel,
        builder: (context, state) => content(state),
      );
    } else {
      result = Semantics(
        image: true,
        label: semanticLabel,
        excludeSemantics: semanticLabel != null,
        child: content(CPressState.idle),
      );
    }
    if (width != null || height != null) {
      result = SizedBox(width: width, height: height, child: result);
    }
    if (aspectRatio case final ratio?) {
      result = AspectRatio(aspectRatio: ratio, child: result);
    }
    return result;
  }
}
