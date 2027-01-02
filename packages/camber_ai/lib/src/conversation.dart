import 'package:camber/camber.dart';
import 'package:camber_ai/src/message.dart';
import 'package:flutter/widgets.dart';

/// A scrollable transcript that follows the latest message as it grows.
///
/// Give it a bounded height, for example with [Expanded] above a composer.
/// Scrolling away pauses following until the reader returns to the bottom
/// or presses the jump button. Use a different key when switching threads.
///
/// Messages added at the end spring in. Everything that was there from the
/// start is just there. Give the messages keys to load older ones above them.
class CConversation extends StatefulWidget {
  /// Creates a conversation from messages in reading order.
  const new({
    required this.children,
    this.empty,
    this.padding = const EdgeInsets.all(16),
    this.spacing = 24,
    this.maxWidth = 768,
    this.jumpLabel = 'Jump to latest',
    super.key,
  }) : assert(spacing >= 0, 'Spacing must be nonnegative.'),
       assert(maxWidth > 0, 'Width must be positive.');

  /// App-owned messages, oldest first. All children are laid out together.
  final List<Widget> children;

  /// Shown in the center when there are no messages.
  final Widget? empty;

  /// Space around the transcript.
  final EdgeInsetsGeometry padding;

  /// Vertical space between messages.
  final double spacing;

  /// Maximum line width of the transcript, excluding [padding].
  final double maxWidth;

  /// Accessible name of the button that resumes following.
  final String jumpLabel;

  @override
  State<CConversation> createState() => _CConversationState();
}

class _CConversationState extends State<CConversation> {
  final _scroll = ScrollController(keepScrollOffset: false);
  List<Key?>? _keys;
  bool _dragging = false;
  bool _following = true;
  bool _jumping = false;

  @override
  void didUpdateWidget(CConversation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.children.isEmpty) {
      _dragging = false;
      _following = true;
      _jumping = false;
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Where the messages that were added since the last build start.
  int _countKnown() {
    final before = _keys;
    final keys = [for (final child in widget.children) child.key];
    // A copy, as the app may add to the same list.
    _keys = keys;
    if (before == null) return keys.length;
    final old = before.nonNulls.toSet();
    var known = keys.length;
    while (known > 0) {
      final key = keys[known - 1];
      if (key == null ? known <= before.length : old.contains(key)) break;
      known--;
    }
    // Another thread, or a history that took a while to load. An empty
    // conversation starts with a prompt, and maybe a reply to it.
    final replaced = before.isEmpty ? keys.length > 2 : known == 0;
    return replaced ? keys.length : known;
  }

  void _follow(bool value) {
    if (_following != value) setState(() => _following = value);
  }

  bool _onScroll(ScrollNotification event) {
    if (event.depth != 0 || widget.children.isEmpty) return false;
    if (event is ScrollStartNotification && event.dragDetails != null) {
      _dragging = true;
      _jumping = false;
    } else if (event is ScrollEndNotification && _dragging) {
      _dragging = false;
      _follow(event.metrics.extentAfter <= 1);
    } else if (event is UserScrollNotification) {
      _jumping = false;
    }
    if (!_jumping && event is ScrollUpdateNotification) {
      _follow(event.metrics.extentAfter <= 1);
    }
    return false;
  }

  // Metrics also change when a descendant streams text without rebuilding
  // the conversation, or when the keyboard changes the viewport height.
  bool _onResize(ScrollMetricsNotification event) {
    if (widget.children.isNotEmpty &&
        event.depth == 0 &&
        _scroll.hasClients &&
        !_jumping) {
      final position = _scroll.position;
      if (position.extentAfter <= 1) _follow(true);
      // Less than a pixel too, as an entrance ends with such small steps.
      if (_following && !_dragging && position.extentAfter > 0) {
        position.jumpTo(position.maxScrollExtent);
      }
    }
    return false;
  }

  Future<void> _jump() async {
    if (!_scroll.hasClients || _jumping) return;
    final ms = CSpring.move.resolve(CTheme.of(context).motion).ms;
    if (ms > 0 && !(MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _jumping = true;
      await _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: Duration(milliseconds: ms),
        curve: Curves.easeOutCubic,
      );
      if (!mounted || !_jumping || !_scroll.hasClients) return;
      _jumping = false;
    }
    _follow(true);
    _scroll.jumpTo(_scroll.position.maxScrollExtent);
  }

  @override
  Widget build(BuildContext context) {
    final empty = widget.children.isEmpty;
    final known = _countKnown();
    return Stack(
      fit: StackFit.expand,
      children: [
        NotificationListener<ScrollMetricsNotification>(
          onNotification: _onResize,
          child: NotificationListener<ScrollNotification>(
            onNotification: _onScroll,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                key: ValueKey(empty),
                controller: _scroll,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Padding(
                    padding: widget.padding,
                    child: Align(
                      alignment: empty ? Alignment.center : Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: widget.maxWidth),
                        child: empty
                            ? widget.empty
                            : Column(
                                crossAxisAlignment: .stretch,
                                children: [
                                  for (final (index, child)
                                      in widget.children.indexed)
                                    _Turn(
                                      key: child.key == null
                                          ? null
                                          : ValueKey(child.key),
                                      enter: index >= known,
                                      gap: index == 0 ? 0 : widget.spacing,
                                      child: child,
                                    ),
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 12,
          left: 0,
          right: 0,
          child: Center(
            child: CReveal(
              visible: !_following && !empty,
              keepSpace: true,
              transition: const CTransition(
                opacity: 0,
                scale: .88,
                offset: Offset(0, .3),
                spring: .pop,
              ),
              child: CButton.icon(
                const _DownArrow(),
                label: widget.jumpLabel,
                variant: .outline,
                style: const .new(
                  background: .overlay,
                  foreground: .foreground,
                  radius: .full,
                  shadow: .surface,
                ),
                loading: false,
                onPressed: _jump,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Decides once whether its message arrives, so that nothing replays while the
/// message streams or moves.
class _Turn extends StatefulWidget {
  const new({
    required this.enter,
    required this.gap,
    required this.child,
    super.key,
  });

  final bool enter;

  /// The space above, which opens together with the message.
  final double gap;
  final Widget child;

  @override
  State<_Turn> createState() => _TurnState();
}

class _TurnState extends State<_Turn> {
  late final bool _enter = widget.enter;

  // In pixels, because a fraction would throw a long reply across the screen.
  static Widget _rise(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  ) => CTransition.fade.build(
    context,
    animation,
    AnimatedBuilder(
      animation: animation,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, 16 * (1 - animation.value)),
        child: child,
      ),
      child: child,
    ),
  );

  static Widget _grow(
    BuildContext context,
    Animation<double> animation,
    Widget child,
  ) => _rise(
    context,
    animation,
    const CTransition(
      scale: .94,
      alignment: AlignmentDirectional.bottomEnd,
    ).build(context, animation, child),
  );

  @override
  Widget build(BuildContext context) {
    final message = widget.child;
    final child = Padding(
      padding: .only(top: widget.gap),
      child: message,
    );
    if (!_enter) return child;
    return CReveal(
      visible: true,
      animateOnMount: true,
      transition: message is CMessage && message.isUser
          ? const .custom(_grow, spring: .pop)
          : const .custom(_rise, spring: .pop),
      child: child,
    );
  }
}

class _DownArrow extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size.square(20),
    painter: _ArrowPainter(IconTheme.of(context).color!),
  );
}

class _ArrowPainter extends CustomPainter {
  const new(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      Path()
        ..moveTo(10, 3)
        ..lineTo(10, 17)
        ..moveTo(4, 11)
        ..lineTo(10, 17)
        ..lineTo(16, 11),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_ArrowPainter oldDelegate) => oldDelegate.color != color;
}
