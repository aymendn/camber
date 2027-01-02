import 'package:camber/camber.dart';
import 'package:camber_ai/src/status_switcher.dart';
import 'package:flutter/widgets.dart';

/// The state reported by the app for a [CToolCall].
enum CToolStatus {
  /// Waiting to start.
  pending('Pending', CColor.muted),

  /// Waiting for the user to decide.
  approvalRequired('Approval required', CColor.warning),

  /// Work is in progress.
  running('Running', CColor.accent),

  /// The tool returned a result.
  completed('Completed', CColor.success),

  /// The tool returned an error.
  failed('Failed', CColor.danger),

  /// The call stopped before completion.
  cancelled('Cancelled', CColor.muted);

  new(this._label, this._color);
  final String _label;
  final CColor _color;
}

/// A tool's current status and expandable, app-supplied details.
///
/// The app runs the tool and decides which inputs and results to display.
/// Give each call a stable key when reordering a conversation.
class CToolCall extends StatelessWidget {
  /// Creates a tool disclosure.
  const new(
    this.title, {
    required this.status,
    required this.child,
    this.statusLabel,
    this.initiallyOpen = false,
    this.open,
    this.onChanged,
    this.style,
    super.key,
  });

  /// A short name for the operation.
  final String title;

  /// Current state, supplied by the app.
  final CToolStatus status;

  /// Localized status text. Defaults to the English name of [status].
  final String? statusLabel;

  /// Details such as arguments, a result, an error or a [CApproval].
  final Widget child;

  /// Whether to show details on first build.
  final bool initiallyOpen;

  /// Whether the details are shown. With it, store what [onChanged] reports.
  final bool? open;

  /// Called when the header is pressed to open or close it.
  final ValueChanged<bool>? onChanged;

  /// Overrides for the disclosure.
  final CAccordionStyle? style;

  @override
  Widget build(BuildContext context) => CAccordion(
    initiallyOpen: {if (initiallyOpen) 0},
    open: open == null ? null : {if (open!) 0},
    onChanged: (open) => onChanged?.call(open.isNotEmpty),
    style: CAccordionStyle(
      group: const .new(border: .new(.border), radius: .md),
      header: .new(
        padding: const .all(12),
        text: CTheme.of(context).text.sm.medium,
      ),
    ).merge(style ?? const CAccordionStyle()),
    items: [
      CAccordionItem(
        title,
        trailing: StatusText(
          statusLabel ?? status._label,
          style: TextStyle(
            color: CTheme.of(context).colors.tone(status._color).softForeground,
          ),
        ),
        // The accordion merges this status into its interactive header.
        leading: Semantics(
          liveRegion: true,
          excludeSemantics: true,
          child: SizedBox.square(
            dimension: 16,
            child: StatusSwitcher(
              child: KeyedSubtree(
                key: ValueKey(status),
                child: _StatusIcon(status),
              ),
            ),
          ),
        ),
        child: child,
      ),
    ],
  );
}

class _StatusIcon extends StatelessWidget {
  const new(this.status);

  final CToolStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == CToolStatus.running) {
      return const CSpinner(size: .sm, color: .accent);
    }
    final theme = CTheme.of(context);
    final tone = theme.colors.tone(status._color);
    final color = status._color.of(context);
    final glyph = switch (status) {
      .completed => theme.icons.check,
      .failed => theme.icons.close,
      _ => null,
    };
    if (glyph != null) {
      return DecoratedBox(
        decoration: BoxDecoration(shape: .circle, color: tone.solid),
        child: Center(child: Icon(glyph, size: 10, color: tone.foreground)),
      );
    }
    return CustomPaint(
      size: const .square(16),
      painter: _StatusPainter(status, color, tone.foreground),
    );
  }
}

class _StatusPainter extends CustomPainter {
  const new(this.status, this.color, this.foreground);

  final CToolStatus status;
  final Color color;
  final Color foreground;

  @override
  void paint(Canvas canvas, Size size) {
    final path = switch (status) {
      .completed =>
        Path()
          ..moveTo(5, 8.3)
          ..lineTo(7.1, 10.4)
          ..lineTo(11, 5.9),
      .failed =>
        Path()
          ..moveTo(5.7, 5.7)
          ..lineTo(10.3, 10.3)
          ..moveTo(10.3, 5.7)
          ..lineTo(5.7, 10.3),
      _ => null,
    };
    canvas.drawCircle(
      size.center(.zero),
      path == null ? 4 : 8,
      Paint()..color = color,
    );
    if (path == null) return;
    canvas.drawPath(
      path,
      Paint()
        ..color = foreground
        ..style = .stroke
        ..strokeWidth = 1.6
        ..strokeCap = .round
        ..strokeJoin = .round,
    );
  }

  @override
  bool shouldRepaint(_StatusPainter oldDelegate) =>
      oldDelegate.status != status ||
      oldDelegate.color != color ||
      oldDelegate.foreground != foreground;
}

/// A collapsible summary written for the user by the app.
class CReasoning extends StatelessWidget {
  /// Creates a reasoning summary.
  const new({
    required this.child,
    this.label = 'Reasoning',
    this.leading,
    this.initiallyOpen = false,
    this.open,
    this.onChanged,
    this.style,
    super.key,
  });

  /// The summary content.
  final Widget child;

  /// Header text, for example "Thought for 6 seconds".
  final String label;

  /// Optional status icon before the label.
  final Widget? leading;

  /// Whether the summary starts expanded.
  final bool initiallyOpen;

  /// Whether the summary is shown. With it, store what [onChanged] reports.
  final bool? open;

  /// Called when the header is pressed to open or close it.
  final ValueChanged<bool>? onChanged;

  /// Overrides for the disclosure.
  final CAccordionStyle? style;

  @override
  Widget build(BuildContext context) => CAccordion(
    initiallyOpen: {if (initiallyOpen) 0},
    open: open == null ? null : {if (open!) 0},
    onChanged: (open) => onChanged?.call(open.isNotEmpty),
    style: CAccordionStyle(
      header: .new(
        padding: const .symmetric(vertical: 10, horizontal: 8),
        foreground: .muted,
        text: CTheme.of(context).text.sm.medium,
      ),
      content: const .fromSTEB(8, 0, 8, 10),
    ).merge(style ?? const CAccordionStyle()),
    items: [CAccordionItem(label, leading: leading, child: child)],
  );
}

/// A decision made in response to a [CApproval].
enum CApprovalDecision {
  /// Permit the proposed action.
  approved,

  /// Decline the proposed action.
  denied,
}

/// A controlled permission request. The app records and acts on the decision.
///
/// Keep [value] null while awaiting a decision. Set [onChanged] to null while
/// saving to disable both buttons. A non-null [value] replaces the buttons.
class CApproval extends StatefulWidget {
  /// Creates a permission request.
  const new(
    this.title, {
    required this.onChanged,
    this.value,
    this.description,
    this.child,
    this.approveLabel = 'Approve',
    this.denyLabel = 'Deny',
    this.approvedLabel = 'Approved',
    this.deniedLabel = 'Denied',
    this.style,
    super.key,
  });

  /// The question to ask.
  final String title;

  /// Information about the consequences of granting permission.
  final String? description;

  /// Additional details above the actions.
  final Widget? child;

  /// The saved decision, or null while pending.
  final CApprovalDecision? value;

  /// Reports a choice without changing [value] or executing an action.
  final ValueChanged<CApprovalDecision>? onChanged;

  /// Text for granting permission.
  final String approveLabel;

  /// Text for refusing permission.
  final String denyLabel;

  /// Confirmation after approval.
  final String approvedLabel;

  /// Confirmation after denial.
  final String deniedLabel;

  /// Overrides for the request card.
  final CCardStyle? style;

  @override
  State<CApproval> createState() => _CApprovalState();
}

class _CApprovalState extends State<CApproval> {
  final _focus = FocusNode(debugLabel: 'CApproval', skipTraversal: true);

  /// Stays on the chip while it leaves.
  late CApprovalDecision? _last = widget.value;

  /// How the buttons looked last, so they leave without changing.
  late bool _enabled = widget.onChanged != null;

  static bool _usable(CApproval request) =>
      request.value == null && request.onChanged != null;

  @override
  void didUpdateWidget(CApproval oldWidget) {
    super.didUpdateWidget(oldWidget);
    _last = widget.value ?? _last;
    if (widget.value == null) _enabled = widget.onChanged != null;
    // The focused button is about to go. Tab continues from here instead.
    if (_usable(oldWidget) && !_usable(widget) && _focus.hasFocus) {
      _focus.requestFocus();
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  // A press that began before the decision may still end after it.
  void _decide(CApprovalDecision decision) {
    if (widget.value == null) widget.onChanged?.call(decision);
  }

  Widget _buttons() {
    return Wrap(
      alignment: .end,
      spacing: 8,
      runSpacing: 8,
      children: [
        CButton(
          widget.denyLabel,
          size: .sm,
          variant: .soft,
          onPressed: _enabled ? () => _decide(.denied) : null,
        ),
        CButton(
          widget.approveLabel,
          size: .sm,
          onPressed: _enabled ? () => _decide(.approved) : null,
        ),
      ],
    );
  }

  Widget _chip(CApprovalDecision decision) {
    final approved = decision == .approved;
    return Semantics(
      container: true,
      liveRegion: true,
      child: CChip(
        approved ? widget.approvedLabel : widget.deniedLabel,
        size: .sm,
        color: approved ? .success : .danger,
      ),
    );
  }

  Widget _layer({
    required bool current,
    required double shown,
    required double small,
    required Widget child,
  }) => IgnorePointer(
    ignoring: !current,
    child: ExcludeFocus(
      excluding: !current,
      child: ExcludeSemantics(
        excluding: !current,
        child: Opacity(
          // One is almost gone before the other shows.
          opacity: ((shown - .4) / .6).clamp(0, 1),
          alwaysIncludeSemantics: true,
          child: Transform.scale(
            scale: small + (1 - small) * shown,
            alignment: AlignmentDirectional.centerEnd,
            child: child,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    return CCard(
      variant: .outlined,
      title: widget.title,
      description: widget.description,
      style: CCardStyle(
        padding: const .all(12),
        title: CTheme.of(context).text.base.medium,
      ).merge(widget.style ?? const CCardStyle()),
      actions: [
        Focus(
          focusNode: _focus,
          includeSemantics: false,
          child: CSpringBuilder(
            target: value == null ? 0 : 1,
            spring: .pop,
            builder: (context, at, _) => Stack(
              alignment: AlignmentDirectional.centerEnd,
              clipBehavior: .none,
              children: [
                // Until it settles, as a bouncing spring passes the end twice.
                if (value == null || at != 1)
                  // The chip is lower, so only the buttons give up height.
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    widthFactor: 1,
                    heightFactor: (1 - at).clamp(0, 1),
                    child: _layer(
                      current: value == null,
                      shown: 1 - at,
                      small: .9,
                      child: _buttons(),
                    ),
                  ),
                if (_last case final last? when value != null || at != 0)
                  _layer(
                    current: value != null,
                    shown: at,
                    small: .6,
                    child: _chip(last),
                  ),
              ],
            ),
          ),
        ),
      ],
      child: widget.child,
    );
  }
}
