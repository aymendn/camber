import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The elevation of raised elements.
///
/// Each one starts with a hairline ring, so edges stay crisp on any background.
@immutable
class CShadows {
  /// Creates a custom set.
  const new({
    this.surface = const [],
    this.field = const [],
    this.overlay = const [],
  });

  /// The default for light themes.
  static const CShadows light = CShadows(
    surface: _lightSurface,
    field: _lightSurface,
    overlay: [
      BoxShadow(color: Color(0x0A000000), spreadRadius: 1),
      BoxShadow(color: Color(0x0F000000), blurRadius: 8, offset: Offset(0, 2)),
      BoxShadow(
        color: Color(0x1A000000),
        blurRadius: 28,
        offset: Offset(0, 14),
      ),
    ],
  );

  /// The default for dark themes.
  static const CShadows dark = CShadows(
    surface: _darkSurface,
    field: _darkSurface,
    overlay: [
      BoxShadow(color: Color(0x24FFFFFF), spreadRadius: 1),
      BoxShadow(
        color: Color(0x66000000),
        blurRadius: 28,
        offset: Offset(0, 14),
      ),
    ],
  );

  static const _lightSurface = [
    BoxShadow(color: Color(0x0A000000), spreadRadius: 1),
    BoxShadow(color: Color(0x0A000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  static const _darkSurface = [
    BoxShadow(color: Color(0x1AFFFFFF), spreadRadius: 1),
    BoxShadow(color: Color(0x66000000), blurRadius: 2, offset: Offset(0, 1)),
  ];

  /// Cards.
  final List<BoxShadow> surface;

  /// Text fields and the thumbs of switches and sliders.
  final List<BoxShadow> field;

  /// Dialogs, sheets and menus.
  final List<BoxShadow> overlay;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CShadows &&
          listEquals(other.surface, surface) &&
          listEquals(other.field, field) &&
          listEquals(other.overlay, overlay);

  @override
  int get hashCode => Object.hash(
    Object.hashAll(surface),
    Object.hashAll(field),
    Object.hashAll(overlay),
  );
}
