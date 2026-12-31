import 'package:flutter/widgets.dart';

/// Your own icons in place of the few that Camber draws itself.
///
/// ```dart
/// CThemeData(icons: .new(check: LucideIcons.check, close: LucideIcons.x))
/// ```
@immutable
class CIcons {
  /// Creates a partial set. Icons you leave out stay the same.
  const new({
    this.check,
    this.minus,
    this.plus,
    this.close,
    this.info,
    this.alert,
    this.chevron,
    this.search,
    this.eye,
    this.eyeOff,
    this.calendar,
    this.clock,
    this.more,
    this.image,
  });

  /// Checkboxes, chosen options and success.
  final IconData? check;

  /// Less of a number, and a partly checked checkbox.
  final IconData? minus;

  /// More of a number.
  final IconData? plus;

  /// Closes something.
  final IconData? close;

  /// Information.
  final IconData? info;

  /// Warnings and errors.
  final IconData? alert;

  /// Points down. Camber turns it in other directions.
  final IconData? chevron;

  /// Search fields.
  final IconData? search;

  /// Shows a password.
  final IconData? eye;

  /// Hides a password.
  final IconData? eyeOff;

  /// Date fields.
  final IconData? calendar;

  /// Time fields.
  final IconData? clock;

  /// More actions.
  final IconData? more;

  /// Missing or broken images.
  final IconData? image;

  /// These icons with [closer] on top.
  CIcons merge(CIcons? closer) => closer == null
      ? this
      : CIcons(
          check: closer.check ?? check,
          minus: closer.minus ?? minus,
          plus: closer.plus ?? plus,
          close: closer.close ?? close,
          info: closer.info ?? info,
          alert: closer.alert ?? alert,
          chevron: closer.chevron ?? chevron,
          search: closer.search ?? search,
          eye: closer.eye ?? eye,
          eyeOff: closer.eyeOff ?? eyeOff,
          calendar: closer.calendar ?? calendar,
          clock: closer.clock ?? clock,
          more: closer.more ?? more,
          image: closer.image ?? image,
        );

  List<IconData?> get _all => [
    check,
    minus,
    plus,
    close,
    info,
    alert,
    chevron,
    search,
    eye,
    eyeOff,
    calendar,
    clock,
    more,
    image,
  ];

  @override
  bool operator ==(Object other) {
    if (other is! CIcons) return false;
    final (a, b) = (_all, other._all);
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAll(_all);
}
