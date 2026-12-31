import 'package:flutter/widgets.dart';

/// One thing to choose from, in a select, radio group, toggle group or
/// autocomplete.
///
/// ```dart
/// CSelect(
///   value: country,
///   onChanged: (value) => setState(() => country = value),
///   options: const [
///     COption('Japan', value: 'jp'),
///     COption('Morocco', value: 'ma', description: 'Until 1 June'),
///   ],
/// )
/// ```
@immutable
class COption<T extends Object> {
  /// Creates an option.
  const new(
    this.label, {
    required this.value,
    this.description,
    this.leading,
    this.enabled = true,
  });

  /// The text to show, search and read out.
  final String label;

  /// What this option stands for.
  final T value;

  /// Shown below the label, while choosing.
  final String? description;

  /// Shown before the label, such as an icon or flag.
  final Widget? leading;

  /// Whether this option can be chosen.
  final bool enabled;

  @override
  bool operator ==(Object other) =>
      other is COption<T> &&
      other.label == label &&
      other.value == value &&
      other.description == description &&
      other.leading == leading &&
      other.enabled == enabled;

  @override
  int get hashCode => Object.hash(label, value, description, leading, enabled);
}
