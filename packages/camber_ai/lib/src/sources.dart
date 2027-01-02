import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:flutter/widgets.dart';

/// A compact reference for a [WidgetSpan] or a [CSources] group.
///
/// The app decides how to open or inspect a citation.
class CCitation extends StatelessWidget {
  /// Creates a citation with a short visible label.
  const new(
    this.label, {
    this.leading,
    this.semanticLabel,
    this.onPressed,
    this.style,
    super.key,
  });

  /// A source name or reference number.
  final String label;

  /// Optional small icon or avatar.
  final Widget? leading;

  /// Accessible name, useful for numbered references.
  final String? semanticLabel;

  /// Called when activated. Omit for a read-only reference.
  final VoidCallback? onPressed;

  /// Overrides for the citation chip.
  final CChipStyle? style;

  @override
  Widget build(BuildContext context) => CChip(
    label,
    size: .sm,
    leading: leading,
    semanticLabel: semanticLabel,
    onPressed: onPressed,
    style: style,
  );
}

/// A collapsible group of references. Empty groups take no space.
class CSources extends StatefulWidget {
  /// Creates a group from citations or custom source widgets.
  const new({
    required this.children,
    this.label,
    this.initiallyOpen = false,
    this.open,
    this.onChanged,
    this.style,
    super.key,
  });

  /// References, in reading order. Map app data to [CCitation] or custom rows.
  final List<Widget> children;

  /// Localized header. Defaults to "Sources" with a count.
  final String? label;

  /// Whether the references start expanded.
  final bool initiallyOpen;

  /// Whether the references are shown. With it, store what [onChanged] reports.
  final bool? open;

  /// Called when the header is pressed to open or close it.
  final ValueChanged<bool>? onChanged;

  /// Overrides for the disclosure.
  final CAccordionStyle? style;

  @override
  State<CSources> createState() => _CSourcesState();
}

class _CSourcesState extends State<CSources> {
  late bool _own = widget.initiallyOpen;

  bool get _open => widget.open ?? _own;

  @override
  void didUpdateWidget(CSources oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.isEmpty) {
      _own = widget.initiallyOpen;
    } else {
      // Start from here if it decides itself again.
      _own = oldWidget.open ?? _own;
    }
  }

  @override
  Widget build(BuildContext context) {
    final children = widget.children;
    if (children.isEmpty) return const SizedBox.shrink();
    return CAccordion(
      open: {if (_open) 0},
      onChanged: (open) {
        if (widget.open == null) setState(() => _own = open.isNotEmpty);
        widget.onChanged?.call(open.isNotEmpty);
      },
      style: CAccordionStyle(
        header: .new(
          padding: const .symmetric(vertical: 10, horizontal: 8),
          text: CTheme.of(context).text.sm.medium,
        ),
      ).merge(widget.style ?? const CAccordionStyle()),
      items: [
        CAccordionItem(
          widget.label ?? 'Sources (${children.length})',
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final (index, child) in children.indexed)
                CReveal(
                  key: child.key == null ? null : ValueKey(child.key),
                  visible: _open,
                  keepSpace: true,
                  delay: Duration(milliseconds: 30 * math.min(index, 8)),
                  transition: const .new(opacity: 0, scale: .8, spring: .pop),
                  child: child,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
