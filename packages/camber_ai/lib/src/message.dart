import 'dart:async';

import 'package:camber/camber.dart';
import 'package:camber_ai/src/status_switcher.dart';
import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';

/// A turn in a chat. The app supplies the content and handles every action.
///
/// Use [CMessage.user] for a compact trailing bubble and
/// [CMessage.assistant] for a leading reply with room for rich content.
class CMessage extends StatelessWidget {
  /// Creates a user message.
  const new user({
    required this.child,
    this.avatar,
    this.header,
    this.attachments,
    this.actions,
    this.semanticLabel = 'You',
    super.key,
  }) : isUser = true;

  /// Creates an assistant message.
  const new assistant({
    required this.child,
    this.avatar,
    this.header,
    this.attachments,
    this.actions,
    this.semanticLabel = 'Assistant',
    super.key,
  }) : isUser = false;

  /// Whether this is [CMessage.user].
  @internal
  final bool isUser;

  /// The message body, such as text, a rich response or [CStreamingIndicator].
  final Widget child;

  /// A small picture beside the message, on the author's side.
  final Widget? avatar;

  /// Optional name, time or other details above the message.
  final Widget? header;

  /// Files or previews above the body, outside the bubble.
  final Widget? attachments;

  /// Controls below the body, usually [CMessageActions]. They fade in when
  /// they are added later, such as once a reply is complete.
  final Widget? actions;

  /// Author announced by screen readers. Use null if [header] identifies them.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final content = Column(
      mainAxisSize: .min,
      crossAxisAlignment: isUser ? .end : .start,
      spacing: 6,
      children: [
        if (header case final heading?)
          DefaultTextStyle(
            style: theme.text.sm.medium.copyWith(color: theme.colors.muted),
            child: heading,
          ),
        ?attachments,
        if (isUser)
          CSurface(
            style: const .new(
              background: .fill,
              foreground: .foreground,
              radius: .md,
              padding: .symmetric(horizontal: 16, vertical: 10),
            ),
            child: child,
          )
        else
          child,
      ],
    );
    final body = Column(
      mainAxisSize: .min,
      crossAxisAlignment: isUser ? .end : .start,
      children: [
        content,
        CReveal(
          visible: actions != null,
          transition: const CTransition(opacity: 0, offset: Offset(0, .2)),
          child: switch (actions) {
            null => null,
            final actions => Padding(
              padding: const .only(top: 6),
              child: actions,
            ),
          },
        ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: semanticLabel,
      child: DefaultTextStyle(
        style: theme.text.base.copyWith(color: theme.colors.foreground),
        child: LayoutBuilder(
          builder: (context, constraints) => Row(
            mainAxisAlignment: isUser ? .end : .start,
            crossAxisAlignment: .start,
            spacing: 10,
            children: [
              if (!isUser) ?avatar,
              Flexible(
                child: isUser
                    ? ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth:
                              constraints.maxWidth *
                              (constraints.maxWidth < 480 ? .9 : .8),
                        ),
                        child: body,
                      )
                    : body,
              ),
              if (isUser) ?avatar,
            ],
          ),
        ),
      ),
    );
  }
}

/// A group of message controls that wraps when space runs out.
class CMessageActions extends StatelessWidget {
  /// Creates a group of actions, typically small [CButton.icon] buttons.
  const new({required this.children, super.key});

  /// Controls in reading order.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 4, runSpacing: 4, children: children);
}

/// A suggested prompt or follow-up. Place several in a [Wrap].
class CSuggestion extends StatelessWidget {
  /// Creates a suggestion. A null [onPressed] disables it.
  const new(this.label, {required this.onPressed, this.leading, super.key});

  /// What the reader can ask.
  final String label;

  /// Optional icon before the prompt.
  final Widget? leading;

  /// Lets the app fill the composer or send the prompt. May be async.
  final FutureOr<void> Function()? onPressed;

  @override
  Widget build(BuildContext context) => CButton(
    label,
    onPressed: onPressed,
    leading: leading,
    size: .sm,
    variant: .outline,
    style: const .new(radius: .full),
  );
}

/// Three moving dots while an assistant prepares or streams a reply.
class CStreamingIndicator extends StatelessWidget {
  /// Creates an indicator with an optional visible status.
  const new({this.label, this.semanticLabel, super.key});

  /// Optional text beside the dots.
  final String? label;

  /// Accessible status. Defaults to [label] or “Generating response”.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CSpinnerStyle(gap: 8, text: theme.text.sm.medium),
      null,
      const [CSize.md],
    );
    final label = this.label;
    return Semantics(
      container: true,
      liveRegion: true,
      excludeSemantics: true,
      label: semanticLabel ?? label ?? 'Generating response',
      child: CReveal(
        visible: true,
        animateOnMount: true,
        keepSpace: true,
        transition: const CTransition(
          opacity: 0,
          scale: .9,
          alignment: AlignmentDirectional.centerStart,
          spring: .pop,
        ),
        // The label is apart from the dots, so they keep going when it changes.
        child: Row(
          mainAxisSize: .min,
          children: [
            const CSpinner(variant: .dots, color: .muted),
            Flexible(
              child: CReveal(
                visible: label != null,
                axis: .horizontal,
                child: label == null
                    ? null
                    : Padding(
                        padding: .directional(start: style.gap!),
                        child: StatusText(label, style: style.text),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
