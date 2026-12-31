import 'package:camber/src/foundation/decoration.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The shadows of a theme, ready to draw. Read them with
/// `CTheme.of(context).shadows`.
///
/// Each one starts with a hairline ring, so edges stay crisp on any background.
@immutable
class CShadowValues {
  /// Creates a custom set.
  const new({
    this.surface = const [],
    this.field = const [],
    this.overlay = const [],
  });

  /// The default for light themes.
  static const CShadowValues light = CShadowValues(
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
  static const CShadowValues dark = CShadowValues(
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
      other is CShadowValues &&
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

/// Changes the shadows of a theme. Everything you leave out stays the same.
@immutable
class CShadows {
  /// Creates a partial set.
  const new({this.surface, this.field, this.overlay});

  /// No shadows anywhere.
  static const none = CShadows(
    surface: CShadow.none,
    field: CShadow.none,
    overlay: CShadow.none,
  );

  /// Cards.
  final CShadow? surface;

  /// Text fields and the thumbs of switches and sliders.
  final CShadow? field;

  /// Dialogs, sheets and menus.
  final CShadow? overlay;

  /// [values] with these changes.
  CShadowValues apply(CShadowValues values) => CShadowValues(
    surface: surface?.resolve(values) ?? values.surface,
    field: field?.resolve(values) ?? values.field,
    overlay: overlay?.resolve(values) ?? values.overlay,
  );

  @override
  bool operator ==(Object other) =>
      other is CShadows &&
      other.surface == surface &&
      other.field == field &&
      other.overlay == overlay;

  @override
  int get hashCode => Object.hash(surface, field, overlay);
}
