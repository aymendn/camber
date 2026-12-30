import 'package:jaspr/dom.dart';
import 'package:jaspr/jaspr.dart';

/// A link that looks and feels like Camber's own `CButton`.
class Button extends StatelessComponent {
  const new({
    required this.label,
    required this.href,
    this.icon,
    this.primary = false,
    super.key,
  });

  final String label;
  final String href;

  /// An SVG file shown before the label.
  final String? icon;
  final bool primary;

  @override
  Component build(BuildContext context) => a(
    href: href,
    classes: primary ? 'button primary' : 'button',
    [if (icon case final icon?) img(src: icon, alt: ''), .text(label)],
  );
}
