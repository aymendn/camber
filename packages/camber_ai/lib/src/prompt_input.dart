import 'dart:math' as math;

import 'package:camber/camber.dart';
import 'package:camber_ai/src/attachments.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

/// What the conversation around a [CPromptInput] is doing.
enum CPromptStatus {
  /// Waiting for a prompt.
  ready,

  /// A prompt was sent, and no reply has started yet.
  submitted,

  /// The reply is coming in.
  streaming,

  /// The last prompt failed. Another one can be sent.
  error;

  /// Whether a reply is on its way, so nothing can be sent.
  bool get isBusy => this == submitted || this == streaming;
}

/// The look of a [CPromptInput].
///
/// ```dart
/// CPromptInputStyle(box: .new(radius: .xl), send: .new(color: .violet))
/// ```
@immutable
class CPromptInputStyle extends CStyle<CPromptInputStyle> {
  /// Creates a partial style.
  const new({this.box, this.text, this.placeholder, this.send, this.gap});

  /// The box around everything. A border for `focused` replaces the focus ring.
  final CPartStyle? box;

  /// The font of the prompt.
  final TextStyle? text;

  /// The color of the placeholder.
  final CColor? placeholder;

  /// The button that sends and stops.
  final CButtonStyle? send;

  /// The space between the attachments, the text and the buttons.
  final double? gap;

  @override
  CPromptInputStyle merge(CPromptInputStyle closer) => CPromptInputStyle(
    box: CPartStyle.merge(box, closer.box),
    text: text?.merge(closer.text) ?? closer.text,
    placeholder: closer.placeholder ?? placeholder,
    send: switch (closer.send) {
      null => send,
      final style => send?.merge(style) ?? style,
    },
    gap: closer.gap ?? gap,
  );

  @override
  List<Object?> get props => [box, text, placeholder, send, gap];
}

/// Where the user writes to a model.
///
/// ```dart
/// CPromptInput(
///   status: chat.status,
///   onSubmitted: chat.send,
///   onStop: chat.stop,
/// )
/// ```
///
/// Your app sends the prompt and tells how it is going with [status]. This
/// takes care of the text, the focus and the keyboard:
///
/// * On a computer, Enter sends and Shift+Enter starts a new line.
///   On phones and tablets, Enter starts a new line. See [submitOnEnter].
/// * Ctrl+Enter and Cmd+Enter always send.
/// * Escape stops the reply.
///
/// The next prompt can be written during a reply, but not sent.
class CPromptInput extends StatefulWidget {
  /// Creates a prompt input.
  const new({
    required this.onSubmitted,
    this.status = CPromptStatus.ready,
    this.onStop,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.placeholder = 'Ask anything',
    this.error,
    this.attachments,
    this.leading = const [],
    this.trailing = const [],
    this.canSubmit,
    this.clearOnSubmit = true,
    this.submitOnEnter,
    this.enabled = true,
    this.autofocus = false,
    this.maxLines = 8,
    this.semanticLabel = 'Message',
    this.sendLabel = 'Send message',
    this.stopLabel = 'Stop response',
    this.style,
    super.key,
  }) : assert(maxLines > 0, 'Expected at least one line.');

  /// Called with the prompt, without spaces around it.
  ///
  /// The text is empty if [canSubmit] allowed that.
  final ValueChanged<String> onSubmitted;

  /// What the conversation is doing.
  final CPromptStatus status;

  /// Called to stop the reply. While there is one, this button takes the place
  /// of the send button.
  ///
  /// Without it, the send button shows a spinner instead.
  final VoidCallback? onStop;

  /// Holds the text. You only need one to change the text from outside, such
  /// as to put a prompt back that failed.
  final TextEditingController? controller;

  /// Controls the keyboard focus of the text.
  final FocusNode? focusNode;

  /// Called on every edit by the user.
  final ValueChanged<String>? onChanged;

  /// Shown while there is no text.
  final String placeholder;

  /// What went wrong, shown below. Also highlights the box, as does
  /// [CPromptStatus.error].
  final String? error;

  /// Shown above the text, usually `CAttachments`. Scrolls when there are many.
  /// Use null when there are none, so that no space is left for them.
  final Widget? attachments;

  /// Shown below the text at the start, such as a button to attach a file.
  final List<Widget> leading;

  /// Shown below the text before the send button, such as a [CModelSelector]
  /// or a [CVoiceButton]. Goes to the next line if there is no room.
  final List<Widget> trailing;

  /// Whether the prompt can be sent, apart from the [status]. By default, when
  /// there is text.
  ///
  /// Use true to allow a prompt with only attachments, and false while they
  /// are uploading.
  final bool? canSubmit;

  /// Whether to empty the text when it is sent, just before [onSubmitted].
  final bool clearOnSubmit;

  /// Whether Enter sends. By default it does, except on phones and tablets.
  final bool? submitOnEnter;

  /// Whether the input can be used. A reply can be stopped either way.
  final bool enabled;

  /// Whether to take focus when first shown.
  final bool autofocus;

  /// How many lines to show before scrolling. Fewer on a low screen, such as a
  /// phone on its side.
  final int maxLines;

  /// What the text is, for screen readers.
  final String semanticLabel;

  /// What the send button does, for screen readers.
  final String sendLabel;

  /// What the stop button does, for screen readers.
  final String stopLabel;

  /// Changes the look of this input only.
  final CPromptInputStyle? style;

  @override
  State<CPromptInput> createState() => _CPromptInputState();
}

class _CPromptInputState extends State<CPromptInput> {
  final _sendFocus = FocusNode(debugLabel: 'Send');
  final _attachmentsFocus = FocusNode(
    debugLabel: 'Attachments',
    canRequestFocus: false,
    skipTraversal: true,
  );

  /// The last attachments, while they fold away.
  Widget? _gone;
  TextEditingController? _ownController;
  FocusNode? _ownFocusNode;

  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());
  FocusNode get _focusNode =>
      widget.focusNode ?? (_ownFocusNode ??= FocusNode());

  bool get _touch => switch (defaultTargetPlatform) {
    TargetPlatform.android ||
    TargetPlatform.iOS ||
    TargetPlatform.fuchsia => true,
    _ => false,
  };
  bool get _submitOnEnter => widget.submitOnEnter ?? !_touch;

  bool get _canSubmit =>
      widget.enabled &&
      !widget.status.isBusy &&
      (widget.canSubmit ?? _controller.text.trim().isNotEmpty);

  @override
  void didUpdateWidget(CPromptInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    // The stop button is about to become a send button that may be disabled,
    // and would lose the focus to nowhere.
    if (oldWidget.status.isBusy &&
        !widget.status.isBusy &&
        _sendFocus.hasFocus) {
      _focusNode.requestFocus();
    }
    if (widget.attachments != null) {
      _gone = null;
    } else if (oldWidget.attachments case final gone?) {
      _gone = _hasGlobalKey(gone) ? const SizedBox.shrink() : gone;
      if (_attachmentsFocus.hasFocus) _focusNode.requestFocus();
    }
  }

  /// Whether [attachments] may move somewhere else, such as into the message.
  /// They can't be in two places at once.
  static bool _hasGlobalKey(Widget attachments) =>
      attachments.key is GlobalKey ||
      attachments is CAttachments &&
          attachments.children.any((child) => child.key is GlobalKey);

  @override
  void dispose() {
    _sendFocus.dispose();
    _attachmentsFocus.dispose();
    _ownController?.dispose();
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_canSubmit) return;
    final text = _controller.text.trim();
    if (_sendFocus.hasFocus) _focusNode.requestFocus();
    if (widget.clearOnSubmit) _controller.clear();
    widget.onSubmitted(text);
  }

  KeyEventResult _onEscape(FocusNode node, KeyEvent event) {
    final stop = widget.onStop;
    final composing = _controller.value.composing;
    if (event.logicalKey != LogicalKeyboardKey.escape ||
        !widget.status.isBusy ||
        stop == null ||
        (_focusNode.hasFocus && composing.isValid && !composing.isCollapsed)) {
      return KeyEventResult.ignored;
    }
    if (event is KeyDownEvent) stop();
    return KeyEventResult.handled;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final composing = _controller.value.composing;
    // These keys are for the input method, such as to pick a word.
    if (event is KeyUpEvent || composing.isValid && !composing.isCollapsed) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (key != LogicalKeyboardKey.enter &&
        key != LogicalKeyboardKey.numpadEnter) {
      return KeyEventResult.ignored;
    }
    final keyboard = HardwareKeyboard.instance;
    final always = keyboard.isControlPressed || keyboard.isMetaPressed;
    if (!always &&
        (!_submitOnEnter || keyboard.isShiftPressed || keyboard.isAltPressed)) {
      return KeyEventResult.ignored;
    }
    // Holding the key down doesn't send twice.
    if (event is KeyDownEvent) _submit();
    return KeyEventResult.handled;
  }

  /// Keeps the text from pushing everything else off a low screen.
  int _maxLines(BuildContext context, TextStyle text) {
    final room =
        MediaQuery.sizeOf(context).height -
        MediaQuery.viewInsetsOf(context).bottom;
    final size = MediaQuery.textScalerOf(context).scale(text.fontSize ?? 16);
    final line = size * (text.height ?? 1.5);
    return (room * .4 / line).floor().clamp(1, widget.maxLines);
  }

  @override
  Widget build(BuildContext context) {
    final theme = CTheme.of(context);
    final style = theme.style(
      CPromptInputStyle(
        box: const .new(
          background: .field,
          shadow: .field,
          radius: .lg,
          padding: .all(8),
        ),
        text: theme.text.base,
        placeholder: .muted,
        send: const .new(radius: .full),
        gap: 8,
      ),
      widget.style,
    );
    final wrong = widget.error != null || widget.status == CPromptStatus.error;
    const danger = CBorder(CColor.danger);
    final box = !wrong
        ? style.box!
        : CPartStyle.merge(
            style.box,
            const .new(
              border: danger,
              focused: .new(border: danger),
            ),
          )!;

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CReveal(
          key: const ValueKey('attachments'),
          visible: widget.attachments != null,
          transition: const .new(
            opacity: 0,
            scale: .94,
            alignment: Alignment.bottomCenter,
            spring: .pop,
          ),
          child: switch (widget.attachments ?? _gone) {
            null => null,
            final attachments => Padding(
              padding: EdgeInsets.only(bottom: style.gap!),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 148),
                child: SingleChildScrollView(
                  primary: false,
                  // Room for the focus ring.
                  padding: const EdgeInsets.all(4),
                  child: Focus(
                    focusNode: _attachmentsFocus,
                    includeSemantics: false,
                    child: attachments,
                  ),
                ),
              ),
            ),
          },
        ),
        Padding(
          key: const ValueKey('text'),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
          child: _Grow(child: _field(context, style)),
        ),
        SizedBox(key: const ValueKey('gap'), height: style.gap),
        Row(
          key: const ValueKey('actions'),
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 4,
          children: [
            Expanded(
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: 4,
                children: [_slot(widget.leading), _slot(widget.trailing)],
              ),
            ),
            ListenableBuilder(
              listenable: _controller,
              builder: (context, _) => _send(style.send!),
            ),
          ],
        ),
      ],
    );

    return CFieldFrame(
      error: widget.error,
      // A tap on a button inside keeps the keyboard open.
      child: TextFieldTapRegion(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: widget.enabled ? _focusNode.requestFocus : null,
          child: ListenableBuilder(
            listenable: _focusNode,
            builder: (context, content) => CSpringBuilder(
              target: _focusNode.hasFocus ? 1 : 0,
              builder: (context, focus, content) => CSurface(
                style: box,
                state: .new(focus: focus),
                ring: box.focused?.border == null,
                child: content,
              ),
              child: content,
            ),
            child: Focus(
              canRequestFocus: false,
              skipTraversal: true,
              onKeyEvent: _onEscape,
              child: content,
            ),
          ),
        ),
      ),
    );
  }

  Widget _slot(List<Widget> children) => Wrap(
    crossAxisAlignment: WrapCrossAlignment.center,
    spacing: 4,
    runSpacing: 4,
    children: children,
  );

  Widget _field(BuildContext context, CPromptInputStyle style) {
    final sends = _touch && _submitOnEnter;
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: MergeSemantics(
        child: Semantics(
          label: widget.semanticLabel,
          child: CTextField(
            controller: _controller,
            focusNode: _focusNode,
            placeholder: widget.placeholder,
            enabled: widget.enabled,
            autofocus: widget.autofocus,
            minLines: 1,
            maxLines: _maxLines(context, style.text!),
            textCapitalization: TextCapitalization.sentences,
            textInputAction: sends
                ? TextInputAction.send
                : TextInputAction.newline,
            onChanged: widget.onChanged,
            onSubmitted: (_) {
              if (!sends) return;
              // The send key of a phone closes the keyboard otherwise.
              _focusNode.requestFocus();
              _submit();
            },
            // The box around it is ours.
            style: .new(
              background: .transparent,
              placeholder: style.placeholder,
              border: .none,
              shadow: .none,
              radius: .none,
              height: 0,
              padding: EdgeInsets.zero,
              text: style.text,
              hovered: const .new(background: .transparent),
              focused: const .new(border: .none),
            ),
          ),
        ),
      ),
    );
  }

  Widget _send(CButtonStyle style) {
    final onStop = widget.onStop;
    final busy = widget.status.isBusy;
    final stops = busy && onStop != null;
    return CSpringBuilder(
      target: busy || _canSubmit ? 1 : 0,
      spring: CSpring.pop,
      builder: (context, ready, button) =>
          Transform.scale(scale: .9 + .1 * ready, child: button),
      child: CButton.icon(
        _GlyphSwitch(
          on: stops,
          from: const _PromptIcon(_PromptGlyph.send),
          to: const _PromptIcon(_PromptGlyph.stop),
        ),
        label: stops ? widget.stopLabel : widget.sendLabel,
        variant: .filled,
        size: .sm,
        focusNode: _sendFocus,
        loading: busy && !stops,
        style: style,
        onPressed: stops
            ? onStop
            : _canSubmit
            ? _submit
            : null,
      ),
    );
  }
}

/// Springs between two glyphs in the same place.
class _GlyphSwitch extends StatelessWidget {
  const new({required this.on, required this.from, required this.to});

  final bool on;
  final Widget from;
  final Widget to;

  static Widget _part(double amount, Widget child) => Opacity(
    opacity: amount.clamp(0.0, 1.0),
    child: Transform.scale(scale: .4 + .6 * amount, child: child),
  );

  @override
  Widget build(BuildContext context) => CSpringBuilder(
    target: on ? 1 : 0,
    spring: CSpring.pop,
    builder: (context, value, _) => Stack(
      alignment: Alignment.center,
      children: [
        if (value < 1) _part(1 - value, from),
        if (value > 0) _part(value, to),
      ],
    ),
  );
}

/// Springs to the height of its child whenever that changes, except when that
/// is because of a new width.
class _Grow extends StatefulWidget {
  const new({required this.child});

  final Widget child;

  @override
  State<_Grow> createState() => _GrowState();
}

class _GrowState extends State<_Grow> with SingleTickerProviderStateMixin {
  late final _height = AnimationController.unbounded(vsync: this);

  @override
  void dispose() {
    _height.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final spring = CSpring.press.resolve(CTheme.of(context).motion);
    return _GrowBox(
      height: _height,
      spring: still
          ? CSpring.none
          // Bouncing would show a gap below the text.
          : spring.bounce == 0
          ? spring
          : CSpring(ms: spring.ms),
      child: widget.child,
    );
  }
}

class _GrowBox extends SingleChildRenderObjectWidget {
  const new({required this.height, required this.spring, super.child});

  final AnimationController height;
  final CSpring spring;

  @override
  _RenderGrow createRenderObject(BuildContext context) =>
      _RenderGrow(height, spring);

  @override
  void updateRenderObject(BuildContext context, _RenderGrow renderObject) =>
      renderObject.update(spring);
}

class _RenderGrow extends RenderProxyBox {
  new(this._height, this._spring);

  final AnimationController _height;
  CSpring _spring;
  Size? _target;
  bool _inLayout = false;
  final _clip = LayerHandle<ClipRectLayer>();

  void update(CSpring value) {
    if (_spring == value) return;
    _spring = value;
    if (value.ms == 0) markNeedsLayout();
  }

  void _ticked() {
    if (!_inLayout) markNeedsLayout();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _height.addListener(_ticked);
  }

  @override
  void detach() {
    _height.removeListener(_ticked);
    super.detach();
  }

  @override
  void dispose() {
    _clip.layer = null;
    super.dispose();
  }

  @override
  void performLayout() {
    final child = this.child!..layout(constraints, parentUsesSize: true);
    final to = child.size;
    final before = _target;
    _target = to;
    _inLayout = true;
    if (before == null || before.width != to.width || _spring.ms == 0) {
      _height.value = to.height;
    } else if ((before.height - to.height).abs() > .01) {
      _height.animateWith(
        _spring.simulate(
          _height.value,
          to.height,
          velocity: _height.velocity,
          tolerance: const Tolerance(distance: .05, velocity: .5),
        ),
      );
    }
    _inLayout = false;
    size = constraints.constrain(Size(to.width, math.max(0, _height.value)));
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    if (!_height.isAnimating) {
      _clip.layer = null;
      super.paint(context, offset);
      return;
    }
    _clip.layer = context.pushClipRect(
      needsCompositing,
      offset,
      Offset.zero & size,
      super.paint,
      oldLayer: _clip.layer,
    );
  }
}

/// A small button to choose which model answers.
///
/// ```dart
/// CModelSelector(
///   value: model,
///   onChanged: (value) => setState(() => model = value),
///   models: const [
///     COption('Fast', value: 'fast', description: 'For everyday questions'),
///     COption('Smart', value: 'smart', description: 'Thinks for longer'),
///   ],
/// )
/// ```
///
/// Use it in `CPromptInput.trailing`, or anywhere else.
class CModelSelector<T extends Object> extends StatelessWidget {
  /// Creates a model selector. It is disabled while [onChanged] is null.
  const new({
    required this.models,
    required this.value,
    required this.onChanged,
    this.label = 'Model',
    this.side = CSide.top,
    this.align = CAlign.end,
    this.style,
    this.menuStyle,
    super.key,
  });

  /// What there is to choose from.
  final List<COption<T>> models;

  /// The chosen model. Shows [label] if null or not one of [models].
  final T? value;

  /// Called when another model is chosen.
  final ValueChanged<T>? onChanged;

  /// What is being chosen. Read by screen readers before the chosen model.
  final String label;

  /// Which side to open on, if there is room.
  final CSide side;

  /// How the menu lines up with the button.
  final CAlign align;

  /// Changes the look of this button only.
  final CButtonStyle? style;

  /// Changes the look of this menu only.
  final CMenuStyle? menuStyle;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final chosen = models.where((model) => model.value == value).firstOrNull;
    return CMenu(
      side: side,
      align: align,
      style: menuStyle,
      items: [
        for (final model in models)
          CMenuItem(
            model.label,
            description: model.description,
            leading: model.leading,
            selected: model == chosen,
            exclusive: true,
            onPressed: !model.enabled || onChanged == null
                ? null
                : () {
                    if (model.value != value) onChanged(model.value);
                  },
          ),
      ],
      builder: (context, menu) => MergeSemantics(
        child: ListenableBuilder(
          listenable: menu,
          builder: (context, _) => Semantics(
            expanded: menu.isOpen,
            child: CButton(
              chosen?.label ?? label,
              semanticLabel: chosen == null ? label : '$label, ${chosen.label}',
              variant: .ghost,
              size: .sm,
              leading: chosen?.leading,
              trailing: CSpringBuilder(
                target: menu.isOpen ? 1 : 0,
                spring: CSpring.pop,
                builder: (context, value, chevron) =>
                    Transform.rotate(angle: value * math.pi, child: chevron),
                child: const _PromptIcon(_PromptGlyph.chevron, size: 16),
              ),
              style: const CButtonStyle(
                radius: .full,
                padding: .symmetric(horizontal: 12),
              ).merge(style ?? const .new()),
              onPressed: onChanged == null ? null : menu.toggle,
            ),
          ),
        ),
      ),
    );
  }
}

/// A button that turns voice input on and off.
///
/// ```dart
/// CVoiceButton(
///   listening: recorder.isRunning,
///   level: recorder.level,
///   onChanged: (on) => on ? recorder.start() : recorder.stop(),
/// )
/// ```
///
/// Your app asks for the microphone, records, and turns speech into text.
class CVoiceButton extends StatelessWidget {
  /// Creates a voice button. It is disabled while [onChanged] is null.
  const new({
    required this.listening,
    required this.onChanged,
    this.level = 0,
    this.label = 'Voice input',
    this.size = CSize.sm,
    this.style,
    super.key,
  });

  /// Whether the app is listening.
  final bool listening;

  /// Called with whether to listen from now on.
  final ValueChanged<bool>? onChanged;

  /// How loud it is, from 0 to 1. Moves the rings around the button and the
  /// bars inside it while [listening].
  final double level;

  /// What the button does, for screen readers, which also say if it is on.
  final String label;

  /// 40, 48 or 56 high.
  final CSize size;

  /// Changes the look of this button only.
  final CButtonStyle? style;

  @override
  Widget build(BuildContext context) {
    final onChanged = this.onChanged;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final loud = still ? 0.0 : level.clamp(0.0, 1.0);
    final accent = context.colors.accent;
    Widget halo(double value, {required double grow, required double alpha}) =>
        Positioned.fill(
          child: Transform.scale(
            scale: 1 + grow * math.max(0, value),
            child: DecoratedBox(
              decoration: ShapeDecoration(
                shape: const CircleBorder(),
                color: accent.withValues(alpha: (alpha * value).clamp(0, 1)),
              ),
            ),
          ),
        );
    return MergeSemantics(
      child: Semantics(
        toggled: listening,
        child: CSpringBuilder(
          target: listening ? .3 + .7 * loud : 0,
          builder: (context, value, button) => Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (value > 0) ...[
                halo(value, grow: .45, alpha: .08),
                halo(value, grow: .25, alpha: .16),
              ],
              KeyedSubtree(key: const ValueKey('button'), child: button!),
            ],
          ),
          child: CButton.icon(
            _GlyphSwitch(
              on: listening,
              from: const _PromptIcon(_PromptGlyph.voice),
              to: CSpringBuilder(
                target: loud,
                builder: (context, level, _) =>
                    _PromptIcon(_PromptGlyph.wave, level: level),
              ),
            ),
            label: label,
            size: size,
            variant: listening ? .filled : .ghost,
            style: const CButtonStyle(radius: .full)
                .merge(style ?? const .new()),
            onPressed: onChanged == null ? null : () => onChanged(!listening),
          ),
        ),
      ),
    );
  }
}

enum _PromptGlyph { send, stop, voice, wave, chevron }

/// Draws a glyph in the color and size of the icons around it.
class _PromptIcon extends StatelessWidget {
  const new(this.glyph, {this.size, this.level = 0});

  final _PromptGlyph glyph;

  /// How high the bars of the wave are, from 0 to 1.
  final double level;
  final double? size;

  @override
  Widget build(BuildContext context) {
    final icon = IconTheme.of(context);
    final size = this.size ?? icon.size ?? 20;
    final chevron = CTheme.of(context).icons.chevron;
    if (glyph == _PromptGlyph.chevron && chevron != null) {
      return Icon(chevron, size: size);
    }
    return CustomPaint(
      size: Size.square(size),
      painter: _PromptPainter(
        glyph,
        icon.color ?? context.colors.foreground,
        level,
      ),
    );
  }
}

class _PromptPainter extends CustomPainter {
  const new(this.glyph, this.color, this.level);

  final _PromptGlyph glyph;
  final Color color;
  final double level;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final path = Path();
    switch (glyph) {
      case _PromptGlyph.send:
        path
          ..moveTo(12, 19)
          ..lineTo(12, 5)
          ..moveTo(6, 11)
          ..lineTo(12, 5)
          ..lineTo(18, 11);
      case _PromptGlyph.stop:
        canvas.drawRRect(
          RRect.fromLTRBR(6, 6, 18, 18, const Radius.circular(3)),
          Paint()..color = color,
        );
      case _PromptGlyph.voice:
        stroke.strokeWidth = 2;
        path
          ..addRRect(RRect.fromLTRBR(9, 3, 15, 14, const Radius.circular(3)))
          ..moveTo(5, 11)
          ..cubicTo(5, 20, 19, 20, 19, 11)
          ..moveTo(12, 18)
          ..lineTo(12, 21);
      case _PromptGlyph.wave:
        for (final (i, reach) in const [.5, .8, 1.0, .65].indexed) {
          final half = 2 + 6 * reach * level.clamp(0.0, 1.0);
          final x = 4.5 + 5 * i;
          path
            ..moveTo(x, 12 - half)
            ..lineTo(x, 12 + half);
        }
      case _PromptGlyph.chevron:
        path
          ..moveTo(6, 9)
          ..lineTo(12, 15)
          ..lineTo(18, 9);
    }
    canvas.drawPath(path, stroke);
  }

  @override
  bool shouldRepaint(_PromptPainter oldDelegate) =>
      oldDelegate.glyph != glyph ||
      oldDelegate.color != color ||
      oldDelegate.level != level;
}
