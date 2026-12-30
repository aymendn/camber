import 'package:flutter/widgets.dart';

/// The semantic colors used by Camber components.
@immutable
class CamberColors {
  /// Creates a custom color set.
  const new({
    required this.background,
    required this.surface,
    required this.foreground,
    required this.mutedForeground,
    required this.border,
    required this.primary,
    required this.onPrimary,
  });

  /// The default light colors.
  const new light()
    : background = const Color(0xFFFFFBEC),
      surface = const Color(0xFFFFFFFF),
      foreground = const Color(0xFF17160F),
      mutedForeground = const Color(0xFF66635A),
      border = const Color(0x1F17160F),
      primary = const Color(0xFFFFCF1A),
      onPrimary = const Color(0xFF17160F);

  /// The default dark colors.
  const new dark()
    : background = const Color(0xFF17160F),
      surface = const Color(0xFF242219),
      foreground = const Color(0xFFFFFBEC),
      mutedForeground = const Color(0xFFABA796),
      border = const Color(0x24FFFBEC),
      primary = const Color(0xFFFFCF1A),
      onPrimary = const Color(0xFF17160F);

  /// The page background.
  final Color background;

  /// The background of raised elements, such as cards and sheets.
  final Color surface;

  /// Text and icons on [background] and [surface].
  final Color foreground;

  /// Secondary text on [background] and [surface].
  final Color mutedForeground;

  /// Hairline borders and dividers.
  final Color border;

  /// The brand color, used for the main action.
  final Color primary;

  /// Text and icons on [primary].
  final Color onPrimary;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CamberColors &&
          other.background == background &&
          other.surface == surface &&
          other.foreground == foreground &&
          other.mutedForeground == mutedForeground &&
          other.border == border &&
          other.primary == primary &&
          other.onPrimary == onPrimary;

  @override
  int get hashCode => Object.hash(
    background,
    surface,
    foreground,
    mutedForeground,
    border,
    primary,
    onPrimary,
  );
}
