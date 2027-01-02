import 'dart:ui' show lerpDouble;

import 'package:camber/camber.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// The visible part of a [CArtifact].
enum CArtifactView {
  /// An app-built result.
  preview,

  /// Its source, as displayed by the app.
  source,
}

/// A result with an optional source tab. Only the selected widget is mounted,
/// apart from the moment when one makes way for the other.
///
/// Both views are supplied by the app. Camber never evaluates source text.
/// Use a stable key per artifact to keep its selected tab across rebuilds.
class CArtifact extends StatefulWidget {
  /// Creates an artifact, initially showing the preview.
  const new(
    this.title, {
    required this.preview,
    this.source,
    this.value,
    this.onChanged,
    this.previewLabel = 'Preview',
    this.sourceLabel = 'Source',
    this.style,
    super.key,
  });

  /// Name of the result.
  final String title;

  /// A trusted widget built by the app.
  final Widget preview;

  /// Source display. Omit it to hide the tabs and always show [preview].
  final Widget? source;

  /// Supply this to control the active view from the app.
  final CArtifactView? value;

  /// Reports a tab selection. When [value] is set, rebuild with the new value.
  final ValueChanged<CArtifactView>? onChanged;

  /// Label for the preview tab.
  final String previewLabel;

  /// Label for the source tab.
  final String sourceLabel;

  /// Overrides for the artifact card.
  final CCardStyle? style;

  @override
  State<CArtifact> createState() => _CArtifactState();
}

class _CArtifactState extends State<CArtifact> {
  CArtifactView _view = .preview;

  void _select(CArtifactView view) {
    if (widget.value == null) setState(() => _view = view);
    widget.onChanged?.call(view);
  }

  @override
  Widget build(BuildContext context) {
    final source = widget.source;
    final view = source == null ? CArtifactView.preview : widget.value ?? _view;
    return CCard(
      variant: .outlined,
      style: const CCardStyle(padding: .all(12))
          .merge(widget.style ?? const CCardStyle()),
      child: Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        spacing: 12,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            alignment: .spaceBetween,
            crossAxisAlignment: .center,
            children: [
              Semantics(
                header: true,
                child: Text(
                  widget.title,
                  style: CTheme.of(context).text.sm.medium,
                ),
              ),
              if (source != null)
                CTabs<CArtifactView>(
                  size: .sm,
                  value: view,
                  onChanged: _select,
                  tabs: [
                    CTab(widget.previewLabel, value: .preview),
                    CTab(widget.sourceLabel, value: .source),
                  ],
                ),
            ],
          ),
          const CSeparator(),
          _Views(view, preview: widget.preview, source: source),
        ],
      ),
    );
  }
}

/// Slides and fades between the views while the height follows.
class _Views extends StatelessWidget {
  const new(this.view, {required this.preview, required this.source});

  final CArtifactView view;
  final Widget preview;
  final Widget? source;

  Widget _layer(CArtifactView view, double shown, double shift, Widget child) {
    final current = view == this.view;
    return IgnorePointer(
      key: ValueKey(view),
      ignoring: !current,
      child: ExcludeFocus(
        excluding: !current,
        child: ExcludeSemantics(
          excluding: !current,
          child: Opacity(
            // One is almost gone before the other shows.
            opacity: ((shown - .4) / .6).clamp(0, 1),
            alwaysIncludeSemantics: true,
            child: Transform.translate(offset: Offset(shift, 0), child: child),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = view == CArtifactView.source ? 1.0 : 0.0;
    final side = Directionality.of(context) == TextDirection.rtl ? -12 : 12;
    return CSpringBuilder(
      target: target,
      spring: .move,
      builder: (context, value, _) {
        final at = value.clamp(0.0, 1.0);
        return ClipRect(
          clipBehavior: value == target ? .none : .hardEdge,
          child: _Blend(
            amount: at,
            children: [
              // Until it settles, as a bouncing spring passes the end twice.
              if (target == 0 || value != target)
                // Without a source, there is nothing to wait for.
                _layer(
                  .preview,
                  source == null ? 1 : 1 - at,
                  source == null ? 0 : -side * at,
                  preview,
                ),
              if (source case final source? when target == 1 || value != target)
                _layer(.source, at, side * (1 - at), source),
            ],
          ),
        );
      },
    );
  }
}

/// A stack that is as high as something between its first and last child.
class _Blend extends Stack {
  const new({required this.amount, super.children}) : super(fit: .passthrough);

  final double amount;

  @override
  _RenderBlend createRenderObject(BuildContext context) =>
      _RenderBlend(amount, Directionality.of(context));

  @override
  void updateRenderObject(BuildContext context, _RenderBlend renderObject) {
    super.updateRenderObject(context, renderObject);
    renderObject.blend(amount);
  }
}

class _RenderBlend extends RenderStack {
  new(this._amount, TextDirection direction)
    : super(textDirection: direction, fit: .passthrough);

  double _amount;

  void blend(double value) {
    if (_amount == value) return;
    _amount = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    super.performLayout();
    if (childCount < 2) return;
    size = constraints.constrain(
      Size(
        size.width,
        lerpDouble(firstChild!.size.height, lastChild!.size.height, _amount)!,
      ),
    );
  }
}
